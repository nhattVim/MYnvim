return {
    {
        "mason-org/mason.nvim",
        cmd = {
            "Mason",
            "MasonInstall",
            "MasonUninstall",
            "MasonUninstallAll",
            "MasonUpdate",
        },
        opts = {
            ui = {
                border = "rounded",
                icons = {
                    package_installed = "✓",
                    package_pending = "➜",
                    package_uninstalled = "✗",
                },
            },
        },
    },

    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        event = "VeryLazy",
        dependencies = { "mason-org/mason.nvim" },
        opts = {
            ensure_installed = {
                "stylua",
                "prettier",
                "isort",
                "black",
                "clang-format",
                "shfmt",
                "beautysh",
                "eslint_d",
            },
            run_on_start = true,
        },
    },

    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = {
            "mason-org/mason-lspconfig.nvim",
            "saghen/blink.cmp",
        },
        config = function()
            local mason_lspconfig = require("mason-lspconfig")
            local capabilities = require("blink.cmp").get_lsp_capabilities()

            local def_servers = {
                "lua_ls",
                "html",
                "cssls",
                "tailwindcss",
                "emmet_ls",
                "eslint",
                "ts_ls",
                "clangd",
                "jdtls",
                "lemminx",
            }

            vim.diagnostic.config({
                float = { border = "rounded" },
                signs = {
                    text = {
                        [vim.diagnostic.severity.ERROR] = "",
                        [vim.diagnostic.severity.WARN] = "",
                        [vim.diagnostic.severity.HINT] = "󰠠",
                        [vim.diagnostic.severity.INFO] = "",
                    },
                },
            })

            local seen = {}
            local servers = {}
            for _, s in ipairs(def_servers) do
                servers[#servers + 1] = s
                seen[s] = true
            end
            for _, s in ipairs(mason_lspconfig.get_installed_servers()) do
                if not seen[s] then
                    servers[#servers + 1] = s
                    seen[s] = true
                end
            end

            for _, lsp in ipairs(servers) do
                if lsp ~= "jdtls" then
                    local opts = { capabilities = capabilities }
                    local has_custom_opts, custom_opts = pcall(require, "plugins.lsp.settings." .. lsp)
                    if has_custom_opts then
                        opts = vim.tbl_deep_extend("force", opts, custom_opts)
                    end
                    vim.lsp.config(lsp, opts)
                end
            end

            mason_lspconfig.setup({
                ensure_installed = def_servers,
                automatic_enable = { exclude = { "jdtls" } },
            })

            -- Monkey-patch vim.lsp.codelens to use virt_text instead of virt_lines_above
            local ok_cap, cap = pcall(require, "vim.lsp._capability")
            ---@type any
            local provider = ok_cap and cap.all and cap.all.codelens
            if provider and provider.on_win then
                local orig_on_win = provider.on_win
                provider.on_win = function(self, toprow, botrow)
                    orig_on_win(self, toprow, botrow)
                    for _, state in pairs(self.client_state) do
                        local namespace = state.namespace
                        local extmarks = vim.api.nvim_buf_get_extmarks(
                            self.bufnr,
                            namespace,
                            { toprow, 0 },
                            { botrow, -1 },
                            { details = true }
                        )
                        for _, mark in ipairs(extmarks) do
                            local ext_id, row, _, details = mark[1], mark[2], mark[3], mark[4]
                            if details and details.virt_lines and details.virt_lines_above then
                                local virt_text = details.virt_lines[1]
                                if
                                    virt_text
                                    and #virt_text > 0
                                    and type(virt_text[1][1]) == "string"
                                    and virt_text[1][1]:match("^%s*$")
                                then
                                    table.remove(virt_text, 1)
                                end

                                table.insert(virt_text, 1, { " ", "LspCodeLensSeparator" })

                                vim.api.nvim_buf_del_extmark(self.bufnr, namespace, ext_id)
                                vim.api.nvim_buf_set_extmark(self.bufnr, namespace, row, 0, {
                                    id = ext_id,
                                    virt_text = virt_text,
                                    virt_text_pos = "eol",
                                    hl_mode = "combine",
                                })
                            end
                        end
                    end
                end
            end
        end,
    },

    {
        "folke/trouble.nvim",
        cmd = "Trouble",
        opts = {},
    },

    {
        "hedyhli/outline.nvim",
        cmd = { "Outline", "OutlineOpen" },
        opts = {},
    },

    {
        "smjonas/inc-rename.nvim",
        cmd = "IncRename",
        opts = {},
    },
}
