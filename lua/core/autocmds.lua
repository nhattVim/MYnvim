--------------------------------------------------------- Auto CMD  ---------------------------------------------------------

-- create augroup
local group = vim.api.nvim_create_augroup("nhattVim", { clear = true })

-- reload file when it changes
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
    group = group,
    callback = function()
        if vim.o.buftype ~= "nofile" then
            vim.cmd("checktime")
        end
    end,
})

-- resize splits if window got resized
vim.api.nvim_create_autocmd({ "VimResized" }, {
    group = group,
    callback = function()
        local current_tab = vim.fn.tabpagenr()
        vim.cmd("tabdo wincmd =")
        vim.cmd("tabnext " .. current_tab)
    end,
})

-- highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
    group = group,
    callback = function()
        vim.hl.on_yank()
    end,
})

-- go to last loc when opening a buffer
vim.api.nvim_create_autocmd("BufReadPost", {
    group = group,
    callback = function(event)
        local exclude = { "gitcommit" }
        local buf = event.buf
        if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].lazyvim_last_loc then
            return
        end
        vim.b[buf].lazyvim_last_loc = true
        local mark = vim.api.nvim_buf_get_mark(buf, '"')
        local lcount = vim.api.nvim_buf_line_count(buf)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- auto sync diagnostics to qflist
vim.api.nvim_create_autocmd("DiagnosticChanged", {
    group = group,
    callback = function()
        vim.diagnostic.setqflist({ open = false })
    end,
})

-- settings for quickfix
vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "qf",
    callback = function()
        vim.opt_local.number = false
        vim.opt_local.relativenumber = false
    end,
})

-- fix conceallevel for json files
vim.api.nvim_create_autocmd({ "FileType" }, {
    group = group,
    pattern = { "json", "jsonc", "json5" },
    callback = function()
        vim.opt_local.conceallevel = 0
    end,
})

-- close some filetypes with <q>
vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = {
        "PlenaryTestPopup",
        "checkhealth",
        "dbout",
        "gitsigns-blame",
        "grug-far",
        "help",
        "lspinfo",
        "neotest-output",
        "neotest-output-panel",
        "neotest-summary",
        "notify",
        "qf",
        "snacks_win",
        "spectre_panel",
        "startuptime",
        "tsplayground",
    },
    callback = function(event)
        vim.bo[event.buf].buflisted = false
        vim.schedule(function()
            vim.keymap.set("n", "q", function()
                vim.cmd("close")
                pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
            end, {
                buffer = event.buf,
                silent = true,
                desc = "Quit buffer",
            })
        end)
    end,
})

-- terminal configuration & keymaps
vim.api.nvim_create_autocmd("TermOpen", {
    group = group,
    pattern = "term://*",
    callback = function()
        -- Disable line numbers
        vim.opt_local.number = false
        vim.opt_local.relativenumber = false

        -- Default keymaps for terminal
        local opts = { buffer = 0 }
        vim.keymap.set("t", "<c-x>", [[<C-\><C-n>]], opts)
        vim.keymap.set("t", "<C-h>", [[<Cmd>wincmd h<CR>]], opts)
        vim.keymap.set("t", "<C-j>", [[<Cmd>wincmd j<CR>]], opts)
        vim.keymap.set("t", "<C-k>", [[<Cmd>wincmd k<CR>]], opts)
        vim.keymap.set("t", "<C-l>", [[<Cmd>wincmd l<CR>]], opts)
        vim.keymap.set("t", "<C-w>", [[<C-\><C-n><C-w>]], opts)
    end,
})

-- default keymap for lsp
vim.api.nvim_create_autocmd("LspAttach", {
    group = group,
    callback = function(event)
        require("core.utils").set_keys(event.buf, {
            { "n", "K", vim.lsp.buf.hover, "Hover" },
            { "n", "gi", vim.lsp.buf.implementation, "Go to implementation" },
            { "n", "gt", vim.lsp.buf.type_definition, "Go to type definition" },
            { "n", "gd", vim.lsp.buf.definition, "Go to definition" },
            { "n", "gD", vim.lsp.buf.declaration, "Go to declaration" },
            { "n", "gr", vim.lsp.buf.references, "Find references" },
            { "n", "gh", vim.diagnostic.open_float, "Show diagnostics" },
            { "n", "gR", vim.lsp.buf.rename, "Rename symbol" },
            { "n", "ga", vim.lsp.buf.code_action, "Code action" },
            { "n", "gK", vim.lsp.buf.signature_help, "Signature help" },
            { "n", "gf", vim.lsp.buf.format, "Format buffer" },
        })
    end,
})

-- Treesitter
vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "*",
    callback = function(args)
        -- Use pcall to avoid errors if filetype doesn't have a parser
        if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})

--------------------------------------------------------- User CMD  ---------------------------------------------------------

-- command to compile debug file for cpp
vim.api.nvim_create_user_command("CompileCppDebug", function()
    local input = vim.fn.expand("%:p")
    local output = vim.fn.expand("%:r") .. "_debug"
    local cmd = string.format("g++ --debug %s -o %s", vim.fn.shellescape(input), vim.fn.shellescape(output))

    local result = vim.fn.system(cmd)

    if vim.v.shell_error ~= 0 then
        vim.notify("Compilation failed:\n" .. result, vim.log.levels.ERROR)
    else
        vim.notify("Compilation successful: " .. output, vim.log.levels.INFO)
    end
end, {})
