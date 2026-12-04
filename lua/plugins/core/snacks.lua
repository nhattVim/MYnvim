return {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
        bigfile = {
            enabled = true,
            size = 2 * 1024 * 1024,
        },
        bufdelete = { enabled = true },
        input = { enabled = true },
        picker = {
            enabled = true,
            ui_select = true,
        },
        notifier = {
            enabled = true,
            timeout = 2000,
            style = "compact",
        },
    },
}
