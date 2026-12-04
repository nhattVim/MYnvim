local indent_colors = {
    { fg = "#FF8A94" },
    { fg = "#FFE19E" },
    { fg = "#8AD5FF" },
    { fg = "#FFC28B" },
    { fg = "#B9F2A6" },
    { fg = "#EFA6FF" },
    { fg = "#82F0FF" },
}

return {
    {
        "shellRaining/hlchunk.nvim",
        event = "BufReadPost",
        dependencies = {
            "HiPhish/rainbow-delimiters.nvim",
        },
        opts = {
            chunk = {
                enable = true,
                style = "#ffffff",
                chars = {
                    horizontal_line = "─",
                    vertical_line = "│",
                    left_top = "╭",
                    left_bottom = "╰",
                    right_arrow = ">",
                },
                duration = 200,
                delay = 100,
            },
            indent = {
                enable = true,
                ahead_lines = 100,
                exclude_filetypes = {
                    hydra_hint = true,
                    TelescopeResults = true,
                },
                style = indent_colors,
                chars = { "│" },
            },
            blank = {
                enable = false,
                ahead_lines = 100,
                style = indent_colors,
                chars = { "····" },
            },
        },
    },

    {
        "NMAC427/guess-indent.nvim", -- Automatic indentation detection (Optional)
        event = "BufReadPre",
        opts = {},
    },

    { "OXY2DEV/helpview.nvim", ft = "help" },

    {
        "brenoprata10/nvim-highlight-colors", -- Colorizer (Optional)
        event = "BufReadPost",
        opts = {
            render = "virtual",
            virtual_symbol = "󱓻",
            enable_tailwind = true,
            exclude_filetypes = { "NvimTree" },
        },
    },

    {
        "jinh0/eyeliner.nvim", -- Move faster with unique f/F indicators (Optional)
        keys = { { "f" }, { "F" } },
        opts = {
            highlight_on_key = true,
            dim = true,
            max_length = 9999,
            default_keymaps = true,
        },
    },

    {
        "dstein64/nvim-scrollview", -- Scrollbar (Optional)
        event = "BufReadPost",
        opts = {
            excluded_filetypes = { "NvimTree" },
            on_startup = false,
            current_only = true,
        },
    },

    {
        "hat0uma/csvview.nvim",
        cmd = { "CsvViewEnable", "CsvViewDisable", "CsvViewToggle" },
        ft = { "csv", "tsv" },
        init = function()
            vim.api.nvim_create_autocmd("FileType", {
                pattern = { "csv", "tsv" },
                callback = function()
                    vim.schedule(function()
                        require("csvview").enable()
                    end)
                end,
            })
        end,
        opts = {
            parser = { comments = { "#", "//" } },
            view = { display_mode = "border" },
        },
    },

    {
        "nvzone/showkeys",
        dependencies = "nvzone/volt",
        cmd = "ShowkeysToggle",
        opts = {
            timeout = 1,
            maxkeys = 5,
            show_count = true,
            position = "top-center",
            keyformat = {
                ["<BS>"] = "󰁮 ",
                ["<CR>"] = "󰘌",
                ["<Space>"] = "󱁐",
                ["<Up>"] = "󰁝",
                ["<Down>"] = "󰁅",
                ["<Left>"] = "󰁍",
                ["<Right>"] = "󰁔",
                ["<PageUp>"] = "Page 󰁝",
                ["<PageDown>"] = "Page 󰁅",
                ["<M>"] = "Alt",
                ["<C>"] = "Ctrl",
            },
        },
    },
}
