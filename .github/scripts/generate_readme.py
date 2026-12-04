#!/usr/bin/env python3
"""Generate and update the plugin table inside README.md without filename conventions."""

from __future__ import annotations

import argparse
import datetime
import json
import os
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]
PLUGINS_DIR = REPO_ROOT / "lua" / "plugins"
README_PATH = REPO_ROOT / "README.md"

PLUGINS_START = "<!-- PLUGINS:START -->"
PLUGINS_END = "<!-- PLUGINS:END -->"
UPDATED_START = "<!-- LAST_UPDATED:START -->"
UPDATED_END = "<!-- LAST_UPDATED:END -->"

FOLDER_TO_GROUP = {
    "core": "Core & Dependencies",
    "coding": "Coding & Snippets",
    "editor": "Editor & Navigation",
    "lsp": "LSP, Debugging & Languages",
    "tools": "Tools & Utilities",
    "ui": "UI & Appearance",
    "games": "Games & Fun",
}

GROUP_ORDER = [
    "Core & Dependencies",
    "Coding & Snippets",
    "Editor & Navigation",
    "LSP, Debugging & Languages",
    "Tools & Utilities",
    "UI & Appearance",
    "Games & Fun",
    "Other",
]

SKIP_PATH_PARTS = {"unused", "settings"}

NON_REPO_PREFIXES = (
    "textDocument/",
    "workspace/",
    "window/",
    "java.base/",
    "mason/",
    "vim/",
    "jdtls/",
    "blink.cmp/",
    "lua/",
    "plugins/",
    "core/",
    "others/",
)

REPO_RE = re.compile(r"""^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$""")
GROUP_TAG_RE = re.compile(r"""^\s*--\s*@(?:group|category)\s*:\s*(.+?)\s*$""", re.IGNORECASE)
NON_PLUGIN_TABLE_KEYS = {"opts", "keys", "cmd", "ft", "event", "settings", "build", "config", "init"}


def strip_block_comments(text: str) -> str:
    return re.sub(r"--\[(=*)\[.*?\]\1\]", "", text, flags=re.DOTALL)


def detect_group_from_path(path: Path, content: str) -> str | None:
    for line in content.splitlines()[:15]:
        match = GROUP_TAG_RE.match(line)
        if match:
            return match.group(1)

    rel = path.relative_to(PLUGINS_DIR)
    if len(rel.parts) > 1:
        folder = rel.parts[0]
        if folder in FOLDER_TO_GROUP:
            return FOLDER_TO_GROUP[folder]
        return folder.replace("-", " ").replace("_", " ").title()

    return None


def is_valid_repo_name(repo: str) -> bool:
    if not REPO_RE.match(repo):
        return False
    if repo.startswith((".", "$", "/")) or any(repo.startswith(p) for p in NON_REPO_PREFIXES):
        return False
    owner, name = repo.split("/", 1)
    if not owner or not name:
        return False
    # Ignore file globs or non-repo asset paths
    if name.endswith((".jar", ".json", ".png", ".md")) or owner in {"extension", "server", "plugins"}:
        return False
    return True


def _extract_lua_string(text: str, start: int) -> tuple[str, int]:
    quote = text[start]
    i = start + 1
    chars: list[str] = []
    n = len(text)
    while i < n:
        ch = text[i]
        if ch == "\\":
            if i + 1 < n:
                chars.append(text[i + 1])
                i += 2
                continue
        elif ch == quote:
            return "".join(chars), i + 1
        elif ch == "\n":
            return "".join(chars), i
        chars.append(ch)
        i += 1
    return "".join(chars), n


def _match_long_bracket(text: str, pos: int) -> int | None:
    if pos >= len(text) or text[pos] != "[":
        return None
    j = pos + 1
    while j < len(text) and text[j] == "=":
        j += 1
    if j < len(text) and text[j] == "[":
        return j - pos - 1
    return None


def extract_plugins(file_path: Path) -> list[dict]:
    raw = file_path.read_text(encoding="utf-8")
    cleaned = strip_block_comments(raw)
    explicit_group = detect_group_from_path(file_path, cleaned)

    found: list[dict] = []
    # Each scope tracks a `{ ... }` table:
    # is_deps: inside `dependencies = { ... }` (or nested inside one)
    # in_non_plugin: inside `opts = { ... }`, `keys = { ... }`, etc.
    # items: plugins whose primary string was found directly in this scope
    # optional: whether `optional = true` was seen directly in this scope
    brace_stack: list[dict] = []
    recent_tokens: list[str] = []
    n = len(cleaned)
    i = 0

    while i < n:
        ch = cleaned[i]

        # Skip whitespace
        if ch.isspace():
            i += 1
            continue

        # Single-line comment: check for `optional` on the same line for any item added on this line
        if ch == "-" and i + 1 < n and cleaned[i + 1] == "-":
            line_end = cleaned.find("\n", i)
            if line_end == -1:
                line_end = n
            comment = cleaned[i + 2 : line_end]
            if re.search(r"\boptional\b", comment, re.IGNORECASE) and brace_stack:
                for entry in reversed(found):
                    if entry["_line_start"] <= i:
                        if entry["_line_end"] == line_end:
                            entry["optional"] = True
                        else:
                            break
            i = line_end
            continue

        # Long bracket string `[[...]]` / `[=[...]=]`
        eq_count = _match_long_bracket(cleaned, i)
        if eq_count is not None:
            close_pat = "]" + ("=" * eq_count) + "]"
            end_idx = cleaned.find(close_pat, i + eq_count + 2)
            i = (end_idx + len(close_pat)) if end_idx != -1 else n
            recent_tokens.append("<str>")
            continue

        # Quoted string
        if ch in ('"', "'"):
            val, next_i = _extract_lua_string(cleaned, i)
            assigned_key = (
                recent_tokens[-2]
                if len(recent_tokens) >= 2 and recent_tokens[-1] == "="
                else None
            )
            in_non_plugin = bool(brace_stack and brace_stack[-1]["in_non_plugin"])
            if not in_non_plugin and is_valid_repo_name(val):
                is_positional = assigned_key is None and bool(brace_stack)
                is_deps_assign = assigned_key == "dependencies"
                if is_positional or is_deps_assign:
                    parent_is_deps = bool(brace_stack and brace_stack[-1]["is_deps"])
                    in_deps = (is_deps_assign or parent_is_deps) and file_path.name != "deps.lua"
                    line_end = cleaned.find("\n", next_i)
                    if line_end == -1:
                        line_end = n
                    entry = {
                        "repo": val,
                        "group": explicit_group,
                        "optional": False,
                        "in_deps": in_deps,
                        "_line_start": i,
                        "_line_end": line_end,
                    }
                    found.append(entry)
                    if brace_stack and is_positional:
                        brace_stack[-1]["items"].append(entry)
            recent_tokens.append("<str>")
            i = next_i
            continue

        # Open brace `{`
        if ch == "{":
            assigned_key = (
                recent_tokens[-2]
                if len(recent_tokens) >= 2 and recent_tokens[-1] == "="
                else None
            )
            parent_is_deps = bool(brace_stack and brace_stack[-1]["is_deps"])
            parent_non_plugin = bool(brace_stack and brace_stack[-1]["in_non_plugin"])
            brace_stack.append(
                {
                    "is_deps": parent_is_deps or (assigned_key == "dependencies"),
                    "in_non_plugin": parent_non_plugin or (assigned_key in NON_PLUGIN_TABLE_KEYS),
                    "items": [],
                    "optional": False,
                }
            )
            recent_tokens.clear()
            i += 1
            continue

        # Close brace `}`
        if ch == "}":
            if brace_stack:
                scope = brace_stack.pop()
                if scope["optional"]:
                    for item in scope["items"]:
                        item["optional"] = True
            recent_tokens.clear()
            i += 1
            continue

        # Identifiers / keywords
        if ch.isalpha() or ch == "_":
            j = i + 1
            while j < n and (cleaned[j].isalnum() or cleaned[j] == "_"):
                j += 1
            ident = cleaned[i:j]
            if (
                ident == "true"
                and len(recent_tokens) >= 2
                and recent_tokens[-1] == "="
                and recent_tokens[-2] == "optional"
                and brace_stack
            ):
                brace_stack[-1]["optional"] = True
            recent_tokens.append(ident)
            if len(recent_tokens) > 4:
                recent_tokens = recent_tokens[-4:]
            i = j
            continue

        # Punctuation / operators
        if ch in ("=", ",", ";"):
            recent_tokens.append(ch)
            if len(recent_tokens) > 4:
                recent_tokens = recent_tokens[-4:]
        else:
            recent_tokens.clear()
        i += 1

    for entry in found:
        entry.pop("_line_start", None)
        entry.pop("_line_end", None)
    return found


def parse_existing_descriptions(readme_text: str) -> dict[str, str]:
    descriptions: dict[str, str] = {}
    row_re = re.compile(r"^\|\s*\[([^\]]+)\]\(https://github\.com/[^)]+\)\s*\|\s*(.*?)\s*\|\s*.*?\|\s*$")
    for line in readme_text.splitlines():
        m = row_re.match(line)
        if m:
            descriptions[m.group(1)] = m.group(2)
    return descriptions


def fetch_repo_info(repo: str, token: str | None, offline: bool, fallback_descs: dict[str, str]) -> dict | None:
    if offline:
        return {
            "description": fallback_descs.get(repo, ""),
            "topics": [],
        }

    url = f"https://api.github.com/repos/{repo}"
    headers = {
        "Accept": "application/vnd.github+json",
        "User-Agent": "MYnvim-readme-generator",
    }
    if token:
        headers["Authorization"] = f"Bearer {token}"

    req = urllib.request.Request(url, headers=headers)
    try:
        with urllib.request.urlopen(req, timeout=15) as resp:
            data = json.loads(resp.read().decode("utf-8"))
            desc = (data.get("description") or "").replace("|", "\\|").replace("\n", " ").strip()
            return {
                "description": desc,
                "topics": data.get("topics") or [],
            }
    except urllib.error.HTTPError as exc:
        if exc.code == 404:
            return None
        print(f"Warning: GitHub API error {exc.code} for {repo}: {exc.reason}", file=sys.stderr)
        return {"description": fallback_descs.get(repo, ""), "topics": []}
    except Exception as exc:
        print(f"Warning: Failed to fetch metadata for {repo}: {exc}", file=sys.stderr)
        return {"description": fallback_descs.get(repo, ""), "topics": []}


def classify_by_metadata(repo: str, info: dict) -> str:
    text = f"{repo} {info.get('description', '')} {' '.join(info.get('topics', []))}".lower()
    rules = [
        ("Games & Fun", ("game", "tetris", "sudoku", "snake", "minesweeper", "typing")),
        ("Coding & Snippets", ("completion", "snippet", "cmp", "copilot", "ai ", "luasnip")),
        ("LSP, Debugging & Languages", ("lsp", "dap", "debug", "lint", "format", "jdtls", "neotest", "flutter", "markdown")),
        ("UI & Appearance", ("theme", "colorscheme", "statusline", "bufferline", "dashboard", "notify", "ui", "indent")),
        ("Tools & Utilities", ("telescope", "fuzzy", "git", "terminal", "database", "sql", "explorer", "tree", "which-key", "search")),
        ("Editor & Navigation", ("treesitter", "surround", "autopair", "comment", "motion", "jump", "fold", "split", "window")),
    ]
    for group, keywords in rules:
        if any(k in text for k in keywords):
            return group
    return "Other"


def build_plugins_markdown(grouped: dict[str, list[dict]]) -> str:
    lines: list[str] = []
    ordered_groups = [g for g in GROUP_ORDER if g in grouped]
    extra_groups = sorted(g for g in grouped if g not in GROUP_ORDER)

    for group in ordered_groups + extra_groups:
        items = sorted(grouped[group], key=lambda item: item["repo"].lower())
        if not items:
            continue
        lines.append(f"## {group} Plugins")
        lines.append("")
        lines.append("| Name | Description | Optional? |")
        lines.append("| ---- | ----------- | --------- |")
        for item in items:
            repo = item["repo"]
            desc = item["description"]
            opt = "_Optional_" if item["optional"] else ""
            lines.append(f"| [{repo}](https://github.com/{repo}) | {desc} | {opt} |")
        lines.append("")

    return "\n".join(lines).rstrip()


def replace_marker_block(text: str, start_marker: str, end_marker: str, new_body: str, inline: bool = False) -> str:
    pattern = re.compile(rf"{re.escape(start_marker)}.*?{re.escape(end_marker)}", re.DOTALL)
    if not pattern.search(text):
        raise ValueError(f"Missing markers {start_marker} ... {end_marker} in {README_PATH}")
    if inline:
        replacement = f"{start_marker}{new_body}{end_marker}"
    else:
        replacement = f"{start_marker}\n{new_body}\n{end_marker}"
    return pattern.sub(lambda _: replacement, text, count=1)


def extract_marker_block(text: str, start_marker: str, end_marker: str) -> str:
    pattern = re.compile(rf"{re.escape(start_marker)}\s*(.*?)\s*{re.escape(end_marker)}", re.DOTALL)
    m = pattern.search(text)
    return m.group(1).strip() if m else ""


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--offline", action="store_true", help="Skip GitHub API requests")
    parser.add_argument("--force", action="store_true", help="Force update timestamp even if plugin list is unchanged")
    args = parser.parse_args()

    readme_text = README_PATH.read_text(encoding="utf-8")
    fallback_descs = parse_existing_descriptions(readme_text)
    token = os.environ.get("GITHUB_TOKEN") or None

    entries: dict[str, dict] = {}
    for path in sorted(PLUGINS_DIR.rglob("*.lua")):
        if any(part in SKIP_PATH_PARTS for part in path.parts) or path.name.startswith("_"):
            continue
        for item in extract_plugins(path):
            repo = item["repo"]
            existing = entries.get(repo)
            if not existing:
                entries[repo] = item
            else:
                # Prefer primary plugin spec file over secondary `dependencies` mention
                if existing["in_deps"] and not item["in_deps"] and item["group"]:
                    existing["group"] = item["group"]
                    existing["in_deps"] = False
                existing["optional"] = existing["optional"] or item["optional"]

    grouped: dict[str, list[dict]] = {}
    for repo, item in sorted(entries.items()):
        info = fetch_repo_info(repo, token, args.offline, fallback_descs)
        if info is None:
            continue
        group = item["group"] or classify_by_metadata(repo, info)
        grouped.setdefault(group, []).append(
            {
                "repo": repo,
                "description": info["description"],
                "optional": item["optional"],
            }
        )

    new_plugins_md = build_plugins_markdown(grouped)
    current_plugins_md = extract_marker_block(readme_text, PLUGINS_START, PLUGINS_END)

    changed = new_plugins_md != current_plugins_md or args.force
    if changed:
        tz = datetime.timezone(datetime.timedelta(hours=7))
        now_str = datetime.datetime.now(tz).strftime("%Y-%m-%d %H:%M UTC+7")
        updated = replace_marker_block(readme_text, PLUGINS_START, PLUGINS_END, new_plugins_md)
        updated = replace_marker_block(
            updated,
            UPDATED_START,
            UPDATED_END,
            f"<p align='right'><em>Last updated: {now_str}</em></p>",
            inline=True,
        )
        README_PATH.write_text(updated, encoding="utf-8")
        print("README.md updated.")
    else:
        print("No changes in plugin list.")

    github_output = os.environ.get("GITHUB_OUTPUT")
    if github_output:
        with open(github_output, "a", encoding="utf-8") as fh:
            fh.write(f"changed={'true' if changed else 'false'}\n")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
