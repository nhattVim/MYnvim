return {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
        local function tokyonight_config()
            local is_transparent = vim.g.transparent and not vim.g.neovide
            require("tokyonight").setup({
                style = "night",
                light_style = "day",
                transparent = is_transparent,
                terminal_colors = true,
                styles = {
                    comments = { italic = true },
                    keywords = { italic = true },
                    functions = {},
                    variables = {},
                    sidebars = is_transparent and "transparent" or "dark",
                    floats = is_transparent and "transparent" or "dark",
                },
                sidebars = { "qf", "help" },
                day_brightness = 0.3,
                hide_inactive_statusline = false,
                dim_inactive = false,
                lualine_bold = false,
                on_colors = function(c)
                    c.c1 = "#9d7cd8"
                    c.c2 = "#7aa2f7"
                    c.c3 = "#fc1a70"
                    c.c4 = "#9049d8"
                end,
                on_highlights = function(hl, c)
                    hl.AlphaHeader = { fg = c.c2 }
                    hl.AlphaButtons = { fg = c.c1 }
                    hl.FloatBorder = { fg = c.c4 }
                    hl.FloatTitle = { fg = c.c4 }
                    hl.TelescopeBorder = { fg = c.c4 }

                    if is_transparent then
                        hl.TabLineFill = { bg = "NONE" }
                        hl.StatusLine = { bg = "NONE" }
                        hl.BufferLineSeparator = { fg = c.c1 }
                        hl.Pmenu = { fg = c.fg, bg = "NONE" }
                        hl.PmenuSbar = { bg = "NONE" }
                        hl.BlinkCmpMenu = { fg = c.fg, bg = "NONE" }
                        hl.BlinkCmpMenuBorder = { fg = c.c4, bg = "NONE" }
                        hl.BlinkCmpDoc = { fg = c.fg, bg = "NONE" }
                        hl.BlinkCmpDocBorder = { fg = c.c4, bg = "NONE" }
                        hl.BlinkCmpSource = { fg = c.comment, bg = "NONE" }
                        hl.BlinkCmpLabel = { fg = c.fg, bg = "NONE" }
                        hl.BlinkCmpLabelDescription = { fg = c.comment, bg = "NONE" }
                        hl.BlinkCmpLabelDetail = { fg = c.comment, bg = "NONE" }
                        hl.BlinkCmpLabelDeprecated = { fg = c.fg_gutter, bg = "NONE", strikethrough = true }
                    end
                end,
            })

            vim.cmd([[colorscheme tokyonight-night]])
        end

        tokyonight_config()

        vim.api.nvim_create_user_command("ToggleTrans", function()
            vim.g.transparent = not vim.g.transparent
            if vim.g.neovide then
                vim.g.neovide_opacity = vim.g.transparent and 0.8 or 1.0
                vim.g.neovide_normal_opacity = vim.g.transparent and 0.8 or 1.0
            end
            vim.notify("Transparent: " .. tostring(vim.g.transparent), vim.log.levels.INFO, { title = "Tokyonight" })
            tokyonight_config()
        end, { desc = "Toggle transparency for Tokyonight theme" })
    end,
}
