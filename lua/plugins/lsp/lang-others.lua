local has_fvm = vim.fn.executable("fvm") == 1

return {
    {
        "nvim-flutter/flutter-tools.nvim",
        ft = { "dart" },
        opts = {
            fvm = has_fvm,
            flutter_path = has_fvm and (vim.fn.expand("$HOME") .. "/fvm/versions/stable/bin/flutter") or nil,
        },
    },

    {
        "MeanderingProgrammer/render-markdown.nvim",
        ft = { "markdown" },
        opts = {
            heading = {
                sign = true,
                icons = { "󰎤 ", "󰎧 ", "󰎪 ", "󰎭 ", "󰎱 ", "󰎳 " },
                backgrounds = {
                    "Headline1Bg",
                    "Headline2Bg",
                    "Headline3Bg",
                    "Headline4Bg",
                    "Headline5Bg",
                    "Headline6Bg",
                },
                foregrounds = {
                    "Headline1Fg",
                    "Headline2Fg",
                    "Headline3Fg",
                    "Headline4Fg",
                    "Headline5Fg",
                    "Headline6Fg",
                },
            },
            file_types = { "markdown" },
        },
        config = function(_, opts)
            local colors = { "#f265b5", "#37f499", "#04d1f9", "#a48cf2", "#f1fc79", "#f7c67f" }
            local fg = "#323449"
            for idx, bg in ipairs(colors) do
                vim.api.nvim_set_hl(0, "Headline" .. idx .. "Bg", { fg = fg, bg = bg })
                vim.api.nvim_set_hl(0, "Headline" .. idx .. "Fg", { fg = bg, bold = true })
            end
            require("render-markdown").setup(opts)
        end,
    },

    {
        "brianhuster/live-preview.nvim",
        cmd = "LivePreview",
        ft = { "markdown", "html", "asciidoc", "svg" },
        opts = {},
    },
}
