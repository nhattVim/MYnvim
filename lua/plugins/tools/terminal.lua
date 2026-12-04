local temp = vim.fn.stdpath("cache") .. "/out"
vim.fn.mkdir(temp, "p")

return {
    {
        "akinsho/toggleterm.nvim",
        version = "*",
        cmd = { "ToggleTerm" },
        keys = function()
            local maps = {
                { mode = { "n", "t" }, "<A-`>", "<cmd>TermSelect<cr>", desc = "select terminal" },
                { mode = { "n", "t" }, "<C-t>", "<cmd>ToggleTermSetName<cr>", desc = "set terminal name" },
                { mode = { "n", "t" }, "<A-t>", "<cmd>ToggleTerm direction=float<cr>", desc = "float terminal" },
                { mode = { "n", "t" }, "<A-v>", "<cmd>ToggleTerm direction=vertical<cr>", desc = "vertical terminal" },
                { mode = { "n", "t" }, "<A-h>", "<cmd>ToggleTerm direction=horizontal<cr>", desc = "horizontal terminal" },
                { mode = { "n", "t" }, "<c-\\>", desc = "Toggle term" },
            }

            for i = 1, 9 do
                table.insert(maps, {
                    mode = { "n", "t" },
                    string.format("<A-%d>", i),
                    string.format("<cmd>%dToggleTerm<cr>", i),
                    desc = string.format("Terminal %d", i),
                })
            end

            return maps
        end,
        opts = {
            size = function(term)
                if term.direction == "horizontal" then
                    return 15
                elseif term.direction == "vertical" then
                    return vim.o.columns * 0.4
                end
            end,
            open_mapping = [[<c-\>]],
            direction = "float",
            shell = vim.fn.has("win32") == 1 and "pwsh -NoLogo" or vim.o.shell,
            float_opts = {
                border = "curved",
                winblend = 0,
            },
            highlights = {
                FloatBorder = { guifg = "#9d7cd8" },
            },
        },
    },

    {
        "CRAG666/code_runner.nvim",
        cmd = { "RunCode", "RunFile", "RunProject" },
        opts = {
            filetype = {
                cpp = string.format(
                    "cd $dir && g++ $fileName -o '%s/$fileNameWithoutExt' && '%s/$fileNameWithoutExt'",
                    temp,
                    temp
                ),
                c = string.format(
                    "cd $dir && gcc $fileName -o '%s/$fileNameWithoutExt' && '%s/$fileNameWithoutExt'",
                    temp,
                    temp
                ),
                rust = string.format(
                    "cd $dir && rustc $fileName -o '%s/$fileNameWithoutExt' && '%s/$fileNameWithoutExt'",
                    temp,
                    temp
                ),
                java = string.format(
                    "cd $dir && javac -d '%s' $fileName && cd '%s' && java $fileNameWithoutExt",
                    temp,
                    temp
                ),
                python = "python3 -u",
                typescript = "deno run",
                javascript = "node $dir/$fileName",
                dart = "dart $fileName",
                scss = "sass $dir/$fileName $dir/$fileNameWithoutExt.css",
                lua = "cd $dir && lua $fileName",
            },
            mode = "float",
            focus = true,
            startinsert = true,
            term = { position = "bot", size = 10 },
            float = {
                close_key = "<ESC>",
                border = "rounded",
                height = 0.8,
                width = 0.8,
                x = 0.5,
                y = 0.5,
                border_hl = "FloatBorder",
                float_hl = "Normal",
                blend = 0,
            },
        },
    },
}
