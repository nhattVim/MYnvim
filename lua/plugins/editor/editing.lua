return {
    { "mg979/vim-visual-multi", event = "VeryLazy" },

    {
        "altermo/ultimate-autopair.nvim",
        event = { "InsertEnter", "CmdlineEnter" },
        opts = {},
    },

    {
        "kylechui/nvim-surround",
        event = "VeryLazy",
        version = "*",
        opts = {},
    },

    {
        "karb94/neoscroll.nvim",
        event = "WinScrolled",
        opts = {},
    },

    {
        "uga-rosa/ccc.nvim",
        cmd = "CccPick",
        opts = {},
    },

    {
        "okuuva/auto-save.nvim",
        cmd = "ASToggle",
        opts = {
            enabled = vim.g.autosave,
            debounce_delay = 500,
            trigger_events = {
                immediate_save = { "BufLeave", "FocusLost" },
                defer_save = { "InsertLeave", "TextChanged" },
                cancel_deferred_save = { "InsertEnter" },
            },
        },
    },

    {
        "max397574/better-escape.nvim",
        event = "InsertEnter",
        opts = {
            timeout = vim.o.timeoutlen,
            mappings = {
                i = { j = { k = "<Esc>", j = "<Esc>" } },
                c = { j = { k = "", j = "" } },
                t = { j = { k = "", j = "" } },
                v = { j = { k = "" } },
                s = { j = { k = "" } },
            },
        },
    },

    {
        "mcauley-penney/visual-whitespace.nvim",
        event = "ModeChanged *:[vV\22]",
        opts = {
            match_types = {
                space = true,
                tab = true,
                nbsp = false,
                lead = false,
                trail = false,
            },
            list_chars = {
                space = "·",
                tab = "→",
                nbsp = "␣",
                lead = "‹",
                trail = "›",
            },
            fileformat_chars = { unix = "", mac = "", dos = "" },
        },
    },

    {
        "folke/todo-comments.nvim", -- Highlight todo comments (Optional)
        event = "VeryLazy",
        keys = {
            { "]t", function() require("todo-comments").jump_next() end, desc = "Next todo comment" },
            { "[t", function() require("todo-comments").jump_prev() end, desc = "Previous todo comment" },
        },
        opts = {
            signs = false,
            keywords = {
                FIX = { icon = " ", color = "a", alt = { "FIXME", "BUG", "FIXIT", "ISSUE", "FIXX" } },
                PERF = { icon = " ", color = "e", alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
                TEST = { icon = " ", color = "f", alt = { "TESTING", "PASSED", "FAILED" } },
                WARN = { icon = " ", color = "b", alt = { "WARNING", "XXX" } },
                NOTE = { icon = " ", color = "d", alt = { "INFO" } },
                TODO = { icon = " ", color = "c" },
                HACK = { icon = " ", color = "b" },
            },
            colors = {
                a = { "#fc1a70" },
                b = { "#FBBF24" },
                c = { "#7aa2f7" },
                d = { "#15c782" },
                e = { "#9049ff" },
                f = { "#FF00FF" },
            },
        },
    },

    {
        "chentoast/marks.nvim",
        event = "BufReadPost",
        opts = {
            default_mappings = false,
            mappings = {
                set = "m",
                set_next = "m,",
                toggle = "m;",
                next = "m]",
                prev = "m[",
                preview = "m:",
                next_bookmark = "m}",
                prev_bookmark = "m{",
                delete = "dm",
                delete_line = "dm-",
                delete_bookmark = "dm=",
                delete_buf = "dm<space>",
                set_bookmark0 = "m0",
                delete_bookmark0 = "dm0",
                set_bookmark1 = "m1",
                delete_bookmark1 = "dm1",
                set_bookmark2 = "m2",
                delete_bookmark2 = "dm2",
                set_bookmark3 = "m3",
                delete_bookmark3 = "dm3",
                set_bookmark4 = "m4",
                delete_bookmark4 = "dm4",
                annotate = "m<space>",
            },
            bookmark_0 = { sign = "", virt_text = "TODO" },
            bookmark_1 = { sign = "", virt_text = "WARN" },
            bookmark_3 = { sign = "󰢷", virt_text = "FIX" },
            bookmark_4 = { sign = "", virt_text = "NOTE" },
        },
        config = function(_, opts)
            require("marks").setup(opts)
            vim.api.nvim_set_hl(0, "MarkSignHL", { fg = "#fc1a70", italic = true })
        end,
    },

    {
        "kevinhwang91/nvim-ufo",
        event = { "BufReadPost", "BufNewFile" },
        dependencies = { "kevinhwang91/promise-async" },
        keys = {
            { "zp", function() require("ufo").peekFoldedLinesUnderCursor() end, desc = "Peek Fold" },
        },
        opts = {
            preview = {
                win_config = {
                    border = { "", "─", "", "", "", "─", "", "" },
                    winhighlight = "Normal:Folded",
                    winblend = 0,
                },
                mappings = {
                    scrollU = "<C-u>",
                    scrollD = "<C-d>",
                    jumpTop = "[",
                    jumpBot = "]",
                },
            },
        },
    },

    {
        "andymass/vim-matchup",
        event = "VeryLazy",
        init = function()
            vim.g.matchup_matchparen_offscreen = { method = "none" }
        end,
        config = function()
            local augroup = vim.api.nvim_create_augroup("MatchupCmp", { clear = true })

            local function set_match_hl()
                vim.api.nvim_set_hl(0, "MatchParen", { fg = "#ff966c", italic = true })
            end
            set_match_hl()

            vim.api.nvim_create_autocmd("ColorScheme", {
                group = augroup,
                callback = set_match_hl,
            })

            vim.api.nvim_create_autocmd("User", {
                group = augroup,
                pattern = "BlinkCmpMenuOpen",
                callback = function()
                    vim.g.matchup_matchparen_enabled = false
                end,
            })

            vim.api.nvim_create_autocmd("User", {
                group = augroup,
                pattern = "BlinkCmpMenuClose",
                callback = function()
                    vim.g.matchup_matchparen_enabled = true
                end,
            })

            vim.api.nvim_create_autocmd("InsertLeave", {
                group = augroup,
                callback = function()
                    vim.g.matchup_matchparen_enabled = true
                end,
            })
        end,
    },
}
