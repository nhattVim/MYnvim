return {
    {
        "MagicDuck/grug-far.nvim",
        cmd = "GrugFar",
        opts = {},
    },

    {
        "Owen-Dechow/videre.nvim", -- JSON/YAML/TOML/XML Graph (Optional)
        dependencies = {
            "Owen-Dechow/graph_view_yaml_parser", -- YAML support (Optional)
            "Owen-Dechow/graph_view_toml_parser", -- TOML support (Optional)
            "a-usr/xml2lua.nvim", -- XML support (Optional)
        },
        ft = { "json", "yaml", "toml", "xml" },
        cmd = "Videre",
        opts = {
            editor_type = "floating",
            floating_editor_style = { border = "rounded" },
            keymaps = {
                link_forward = "L",
                link_backward = "H",
            },
        },
    },

    {
        "uga-rosa/translate.nvim",
        cmd = "Translate",
        opts = {
            default = { command = "translate_shell" },
            preset = {
                output = {
                    floating = {
                        border = "rounded",
                        filetype = "translate",
                        zindex = 500,
                    },
                },
            },
        },
    },

    {
        "nhattVim/projects.nvim",
        cmd = { "ProjectList", "ProjectAdd", "ProjectRemove" },
        opts = {},
    },
}
