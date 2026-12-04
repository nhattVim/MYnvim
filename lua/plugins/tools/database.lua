return {
    "kristijanhusak/vim-dadbod-ui",
    cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection", "DBUIFindBuffer" },
    dependencies = {
        "tpope/vim-dadbod",
        {
            "kristijanhusak/vim-dadbod-completion",
            ft = { "sql", "mysql", "plsql" },
        },
    },
    init = function()
        vim.g.db_ui_use_nerd_fonts = 1
        vim.g.db_ui_show_database_icon = 1
        vim.g.db_ui_show_help = 0
        vim.g.dbs = {
            root = "mysql://root:root@localhost",
            albedo = "mysql://albedo:albedo@localhost",
            aiven = os.getenv("DB_AIVEN_URL"),
        }
    end,
    config = function()
        vim.api.nvim_create_autocmd("FileType", {
            pattern = { "sql", "mysql", "plsql" },
            callback = function()
                vim.bo.omnifunc = "vim_dadbod_completion#omni"
            end,
        })

        vim.api.nvim_create_autocmd("FileType", {
            pattern = "dbui",
            callback = function()
                local opts = { noremap = true, silent = true, buffer = true }
                vim.keymap.set("n", "s", "<Plug>(DBUI_SelectLineVsplit)", opts)
                vim.keymap.set("n", "v", "<Plug>(DBUI_SaveQuery)", opts)
            end,
        })
    end,
}
