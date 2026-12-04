#!/usr/bin/env python3
"""Generate and update the plugin table inside README.md without filename conventions."""

from __future__ import annotations

import argparse
import datetime
import json
import os
import re
import urllib.error
import urllib.request
from pathlib import Path

PLUGINS_DIR = Path("lua/plugins")
README_PATH = Path("README.md")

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

REPO_RE = re.compile(r"""["']([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)["']""")
GROUP_TAG_RE = re.compile(r"""^\s*--\s*@(?:group|category)\s*:\s*(.+?)\s*$""", re.IGNORECASE)


def strip_block_comments(text: str) -> str:
    return re.sub(r"--\[\[.*?\]\]", "", text, flags=re.DOTALL)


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


def is_valid_repo_candidate(repo: str, line: str) -> bool:
    if repo.startswith((".", "$", "/")) or any(repo.startswith(p) for p in NON_REPO_PREFIXES):
        return False
    if "://" in line and f"://{repo}" in line:
        return False
    if "/" not in repo:
        return False
    owner, name = repo.split("/", 1)
    if not owner or not name:
        return False
    # Ignore file globs or non-repo asset paths
    if name.endswith((".jar", ".json", ".png", ".md")) or owner in {"extension", "server", "plugins"}:
        return False
    # Must look like a plugin spec entry rather than an arbitrary key/module string
    stripped = line.split("--", 1)[0].strip()
    if stripped.startswith(f'"{repo}"') or stripped.startswith(f"'{repo}'"):
        return True
    if re.search(rf"""(?:^\{{|[,=]\s*\{{|\bdependencies\s*=\s*\{{?)\s*["']{re.escape(repo)}["']""", stripped):
        return True
    return False


def extract_plugins(file_path: Path) -> list[dict]:
    raw = file_path.read_text(encoding="utf-8")
    cleaned = strip_block_comments(raw)
    explicit_group = detect_group_from_path(file_path, cleaned)

    found = []
    lines = cleaned.splitlines()
    for idx, line in enumerate(lines):
        code_part, _, comment_part = line.partition("--")
        for match in REPO_RE.finditer(code_part):
            repo = match.group(1)
            if not is_valid_repo_candidate(repo, line):
                continue

            # Check nearby lines for `optional = true` or `-- ... (Optional)`
            window = "\n".join(lines[idx : min(idx + 4, len(lines))])
            is_optional = bool(
                re.search(r"\boptional\b", comment_part, re.IGNORECASE)
                or re.search(r"\boptional\s*=\s*true\b", window)
            )

            # Dependencies inside `dependencies = { ... }` are lower priority for group ownership
            context_before = "\n".join(lines[max(0, idx - 8) : idx + 1])
            in_deps_block = bool(re.search(r"\bdependencies\s*=\s*\{", context_before)) and file_path.name != "deps.lua"

            found.append(
                {
                    "repo": repo,
                    "group": explicit_group,
                    "optional": is_optional,
                    "in_deps": in_deps_block,
                }
            )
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
        return {"description": fallback_descs.get(repo, ""), "topics": []}
    except Exception:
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
