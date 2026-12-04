return {
    {
        "folke/lazydev.nvim",
        ft = "lua",
        opts = {
            library = {
                { path = "${3rd}/luv/library", words = { "vim%.uv" } },
                { path = "snacks.nvim", words = { "Snacks" } },
            },
        },
    },

    {
        "saghen/blink.cmp",
        version = "1.*",
        event = "InsertEnter",
        dependencies = {
            "L3MON4D3/LuaSnip",
            "rafamadriz/friendly-snippets",
        },
        opts = function()
            local icons = require("others.icons")
            return {
                cmdline = { enabled = false },
                snippets = { preset = "luasnip" },
                signature = { enabled = false },
                keymap = {
                    preset = "none",
                    ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
                    ["<CR>"] = { "accept", "fallback" },
                    ["<C-e>"] = { "hide", "fallback" },
                    ["<C-b>"] = { "scroll_documentation_up", "fallback" },
                    ["<C-f>"] = { "scroll_documentation_down", "fallback" },
                    ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
                    ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
                },
                sources = {
                    default = { "lazydev", "lsp", "path", "snippets", "buffer" },
                    per_filetype = {
                        sql = { "snippets", "dadbod", "buffer" },
                        mysql = { "snippets", "dadbod", "buffer" },
                        plsql = { "snippets", "dadbod", "buffer" },
                    },
                    providers = {
                        lazydev = {
                            name = "LazyDev",
                            module = "lazydev.integrations.blink",
                            score_offset = 100,
                        },
                        dadbod = {
                            name = "Dadbod",
                            module = "vim_dadbod_completion.blink",
                            score_offset = 100,
                        },
                    },
                },
                completion = {
                    list = {
                        selection = {
                            preselect = false,
                            auto_insert = true,
                        },
                    },
                    menu = {
                        border = "rounded",
                        scrollbar = false,
                        winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,CursorLine:BlinkCmpMenuSelection,Search:None",
                        draw = {
                            align_to = "none",
                            padding = 1,
                            gap = 1,
                            columns = {
                                { "kind_icon" },
                                { "label" },
                                { "source_name" },
                            },
                            components = {
                                kind_icon = {
                                    text = function(ctx)
                                        return icons.Kind[ctx.kind] or ctx.kind_icon
                                    end,
                                },
                                label = {
                                    width = { fill = false, max = 32 },
                                },
                                source_name = {
                                    text = function(ctx)
                                        return "[" .. ctx.source_name .. "]"
                                    end,
                                    highlight = "BlinkCmpSource",
                                },
                            },
                        },
                    },
                    documentation = {
                        auto_show = true,
                        window = {
                            border = "rounded",
                            scrollbar = false,
                            winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,CursorLine:BlinkCmpDocCursorLine,Search:None",
                        },
                    },
                },
            }
        end,
        opts_extend = { "sources.default" },
    },

    {
        "monkoose/neocodeium", -- AI completion (Optional)
        event = "InsertEnter",
        cmd = "NeoCodeium",
        config = function()
            local neocodeium = require("neocodeium")
            ---@diagnostic disable-next-line: missing-fields
            neocodeium.setup({ silent = true })

            vim.api.nvim_create_autocmd("User", {
                pattern = "BlinkCmpMenuOpen",
                callback = function()
                    neocodeium.clear()
                end,
            })

            vim.keymap.set("i", "<A-f>", neocodeium.accept)
            vim.keymap.set("i", "<A-w>", neocodeium.accept_word)
            vim.keymap.set("i", "<A-a>", neocodeium.accept_line)
            vim.keymap.set("i", "<A-e>", function()
                neocodeium.cycle_or_complete()
            end)
            vim.keymap.set("i", "<A-r>", function()
                neocodeium.cycle_or_complete(-1)
            end)
            vim.keymap.set("i", "<A-c>", neocodeium.clear)
        end,
    },
}
