return {
    settings = {
        Lua = {
            format = {
                enable = true,
            },
            diagnostics = {
                globals = { "vim", "Snacks", "require" },
                disable = { "missing-fields" },
            },
            runtime = {
                version = "LuaJIT",
            },
            workspace = {
                checkThirdParty = false,
                ignoreDir = {
                    "unused",
                    "ascii",
                },
            },
            hint = {
                enable = false,
                arrayIndex = "Disable",
                await = true,
                paramName = "Disable",
                paramType = true,
                semicolon = "All",
                setType = false,
            },
            telemetry = {
                enable = false,
            },
        },
    },
}
