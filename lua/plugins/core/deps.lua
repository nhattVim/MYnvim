return {
    { "nvim-lua/plenary.nvim" },
    { "MunifTanjim/nui.nvim" },
    { "kevinhwang91/promise-async" },
    { "nvzone/volt" },
    {
        "nvim-tree/nvim-web-devicons",
        opts = {
            override_by_filename = {
                [".gitignore"] = {
                    icon = "",
                    color = "#f1502f",
                    name = "Gitignore",
                },
                ["exe"] = {
                    icon = "",
                    color = "#7aa2f7",
                    name = "Exe",
                },
                ["readme"] = {
                    icon = "",
                    color = "#ededed",
                    cterm_color = "255",
                    name = "Readme",
                },
                ["readme.md"] = {
                    icon = "",
                    color = "#ededed",
                    cterm_color = "255",
                    name = "Readme",
                },
            },
        },
    },
}
