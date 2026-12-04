return {
    {
        "folke/flash.nvim",
        event = "VeryLazy",
        opts = {
            modes = {
                char = { enabled = false },
            },
        },
        keys = {
            { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end, desc = "Flash" },
            { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end, desc = "Flash Treesitter" },
            { "r", mode = "o", function() require("flash").remote() end, desc = "Remote Flash" },
            { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
            { "<c-s>", mode = { "c" }, function() require("flash").toggle() end, desc = "Toggle Flash Search" },
        },
    },

    {
        "booperlv/nvim-gomove",
        keys = {
            { mode = "n", "<A-j>", "<Plug>GoNSMDown" },
            { mode = "n", "<A-k>", "<Plug>GoNSMUp" },
            { mode = "n", "<S-j>", "<Plug>GoNSDDown" },
            { mode = "x", "<A-h>", "<Plug>GoVSMLeft" },
            { mode = "x", "<A-l>", "<Plug>GoVSMRight" },
            { mode = "x", "<A-k>", "<Plug>GoVSMUp" },
            { mode = "x", "<A-j>", "<Plug>GoVSMDown" },
            { mode = "x", "<S-h>", "<Plug>GoVSDLeft" },
            { mode = "x", "<S-l>", "<Plug>GoVSDRight" },
            { mode = "x", "<S-k>", "<Plug>GoVSDUp" },
            { mode = "x", "<S-j>", "<Plug>GoVSDDown" },
        },
        opts = {
            map_defaults = false,
            reindent = true,
            undojoin = true,
            move_past_end_col = true,
        },
    },

    {
        "mrjones2014/smart-splits.nvim",
        keys = {
            { "<A-a>", "<cmd>SmartResizeLeft<cr>", desc = "Resize left" },
            { "<A-s>", "<cmd>SmartResizeDown<cr>", desc = "Resize down" },
            { "<A-w>", "<cmd>SmartResizeUp<cr>", desc = "Resize up" },
            { "<A-d>", "<cmd>SmartResizeRight<cr>", desc = "Resize right" },
            { "<C-k>", "<cmd>SmartCursorMoveUp<cr>", desc = "Navigate up" },
            { "<C-j>", "<cmd>SmartCursorMoveDown<cr>", desc = "Navigate down" },
            { "<C-h>", "<cmd>SmartCursorMoveLeft<cr>", desc = "Navigate left" },
            { "<C-l>", "<cmd>SmartCursorMoveRight<cr>", desc = "Navigate right" },
        },
    },

    {
        "sindrets/winshift.nvim",
        cmd = "WinShift",
        keys = {
            { "<C-W>h", "<cmd>WinShift left<cr>", desc = "Move left" },
            { "<C-W>j", "<cmd>WinShift down<cr>", desc = "Move down" },
            { "<C-W>l", "<cmd>WinShift right<cr>", desc = "Move right" },
            { "<C-W>k", "<cmd>WinShift up<cr>", desc = "Move up" },
            { "<C-W><leader>", "<cmd>WinShift<cr>", desc = "Move mode" },
        },
    },

    {
        "szw/vim-maximizer",
        cmd = "MaximizerToggle",
    },
}
