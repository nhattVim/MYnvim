return {
    {
        "stevearc/conform.nvim",
        cmd = { "ConformInfo", "AutoFmtToggle" },
        keys = {
            {
                "<A-f>",
                mode = "n",
                desc = "Format Buffer",
                function()
                    require("conform").format({
                        async = true,
                        timeout_ms = 500,
                        lsp_format = "fallback",
                    })
                end,
            },
        },
        config = function()
            local function indent()
                return tostring(vim.bo.shiftwidth)
            end

            require("conform").setup({
                formatters_by_ft = {
                    javascript = { "prettier" },
                    typescript = { "prettier" },
                    javascriptreact = { "prettier" },
                    typescriptreact = { "prettier" },
                    svelte = { "prettier" },
                    css = { "prettier" },
                    html = { "prettier" },
                    json = { "prettier" },
                    jsonc = { "prettier" },
                    yaml = { "prettier" },
                    markdown = { "prettier" },
                    graphql = { "prettier" },
                    lua = { "stylua" },
                    python = { "isort", "black" },
                    c = { "clang-format" },
                    cpp = { "clang-format" },
                    sh = { "shfmt" },
                    zsh = { "beautysh" },
                },
                formatters = {
                    prettier = {
                        prepend_args = function(_, ctx)
                            local config_files = {
                                ".prettierrc",
                                ".prettierrc.json",
                                ".prettierrc.js",
                                ".prettierrc.cjs",
                                ".prettierrc.yaml",
                                ".prettierrc.yml",
                                "prettier.config.js",
                                "prettier.config.cjs",
                            }
                            local found = vim.fs.find(config_files, {
                                upward = true,
                                path = vim.fs.dirname(ctx.filename),
                            })
                            if #found > 0 then
                                return {}
                            end
                            return { "--tab-width", tostring(vim.bo.shiftwidth) }
                        end,
                    },
                    stylua = {
                        prepend_args = function()
                            return { "--indent-type", "Spaces", "--indent-width", indent() }
                        end,
                    },
                    ["clang-format"] = {
                        prepend_args = function()
                            return { string.format("-style={IndentWidth: %s}", indent()) }
                        end,
                    },
                    shfmt = {
                        prepend_args = function()
                            return { "-i", indent() }
                        end,
                    },
                },
                format_on_save = function()
                    if vim.g.autoformat then
                        return { timeout_ms = 500, lsp_format = "fallback" }
                    end
                end,
            })

            vim.api.nvim_create_user_command("AutoFmtToggle", function()
                vim.g.autoformat = not vim.g.autoformat
                vim.notify(("Autoformat: %s"):format(vim.g.autoformat and "ON" or "OFF"), vim.log.levels.INFO, {
                    title = "Conform",
                })
            end, { desc = "Toggle autoformat on save" })
        end,
    },

    {
        "mfussenegger/nvim-lint",
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            local lint = require("lint")

            lint.linters_by_ft = {
                javascript = { "eslint_d" },
                typescript = { "eslint_d" },
                javascriptreact = { "eslint_d" },
                typescriptreact = { "eslint_d" },
                svelte = { "eslint_d" },
            }

            local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })
            vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
                group = lint_augroup,
                callback = function()
                    lint.try_lint()
                end,
            })
        end,
    },
}
