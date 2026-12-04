return {
    "nvimtools/hydra.nvim",
    keys = {
        { "<leader>o", desc = "Options" },
    },
    config = function()
        local M = require("hydra.hint.vim-options")

        local function checkbox(val)
            return val and "[x]" or "[ ]"
        end

        M.autosave = function()
            return checkbox(vim.g.autosave)
        end
        M.ats = M.autosave

        M.transparent = function()
            return checkbox(vim.g.transparent)
        end
        M.tpr = M.transparent

        M.foldenable = function()
            return checkbox(vim.o.foldenable)
        end
        M.fold = M.foldenable

        M.formatonsave = function()
            return checkbox(vim.g.autoformat)
        end
        M.fos = M.formatonsave

        require("hydra")({
            name = "Options",
            hint = [[
  ^ ^       Options
  ^
  _s_ %{spell} spell
  _w_ %{wrap} wrap
  _l_ %{cul} cursor line
  _c_ %{cuc} cursor column
  _n_ %{nu} number
  _r_ %{rnu} relative number
  _a_ %{ats} auto save
  _f_ %{fos} format on save
  _t_ %{tpr} transparent
  ^
       ^^^^          _o_ [Quit] ^
]],
            config = {
                invoke_on_body = true,
                color = "pink",
                hint = {
                    show_name = false,
                    position = "middle",
                    offset = 0,
                    float_opts = { border = "rounded" },
                },
            },
            body = "<leader>o",
            mode = { "n", "x" },
            heads = {
                {
                    "n",
                    function()
                        vim.o.number = not vim.o.number
                    end,
                    { desc = "number" },
                },
                {
                    "r",
                    function()
                        if vim.o.relativenumber then
                            vim.o.relativenumber = false
                        else
                            vim.o.number = true
                            vim.o.relativenumber = true
                        end
                    end,
                    { desc = "relativenumber" },
                },
                {
                    "s",
                    function()
                        vim.o.spell = not vim.o.spell
                    end,
                    { desc = "spell" },
                },
                {
                    "w",
                    function()
                        if not vim.o.wrap then
                            vim.o.wrap = true
                            vim.keymap.set("n", "k", function()
                                return vim.v.count > 0 and "k" or "gk"
                            end, { expr = true, desc = "k or gk" })
                            vim.keymap.set("n", "j", function()
                                return vim.v.count > 0 and "j" or "gj"
                            end, { expr = true, desc = "j or gj" })
                        else
                            vim.o.wrap = false
                            pcall(vim.keymap.del, "n", "k")
                            pcall(vim.keymap.del, "n", "j")
                        end
                    end,
                    { desc = "wrap" },
                },
                {
                    "l",
                    function()
                        vim.o.cursorline = not vim.o.cursorline
                    end,
                    { desc = "cursor line" },
                },
                {
                    "c",
                    function()
                        vim.o.cursorcolumn = not vim.o.cursorcolumn
                    end,
                    { desc = "cursor column" },
                },
                {
                    "t",
                    function()
                        vim.cmd("ToggleTrans")
                    end,
                    { desc = "toggle transparent" },
                },
                {
                    "f",
                    function()
                        vim.cmd("AutoFmtToggle")
                    end,
                    { desc = "auto format on save" },
                },
                {
                    "a",
                    function()
                        vim.g.autosave = not vim.g.autosave
                        vim.cmd("ASToggle")
                    end,
                    { desc = "auto save when changed" },
                },
                { "o", nil, { exit = true } },
                { "q", nil, { exit = true, desc = false } },
                { "<ESC>", nil, { exit = true, desc = false } },
            },
        })
    end,
}
