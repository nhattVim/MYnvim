return {
    {
        "mfussenegger/nvim-jdtls",
        ft = { "java" },
        config = function()
            local ok, jdtls = pcall(require, "jdtls")
            if not ok then
                return
            end

            local install_path = vim.fn.stdpath("data") .. "/mason/packages/jdtls"
            if vim.fn.isdirectory(install_path) == 0 then
                return
            end

            local root_markers = { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" }
            local root_dir = require("jdtls.setup").find_root(root_markers)
            if not root_dir or root_dir == "" then
                root_dir = vim.fn.getcwd()
            end

            local libraries = {}
            if root_dir and root_dir ~= "" then
                table.insert(libraries, root_dir .. "/**/*.jar")
            end

            local workspace_dir = vim.fn.stdpath("data")
                .. "/site/java/jdtls-workspace/"
                .. vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")

            local os_name = "linux"
            if vim.fn.has("macunix") == 1 then
                os_name = "mac"
            elseif vim.fn.has("win32") == 1 then
                os_name = "win"
            end

            local extendedClientCapabilities = jdtls.extendedClientCapabilities
            extendedClientCapabilities.resolveAdditionalTextEditsSupport = true

            local bundles = vim.split(
                vim.fn.glob(
                    vim.fn.stdpath("data")
                        .. "/mason/packages/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar"
                ),
                "\n",
                { trimempty = true }
            )

            local java_test_jars = vim.split(
                vim.fn.glob(vim.fn.stdpath("data") .. "/mason/packages/java-test/extension/server/*.jar"),
                "\n",
                { trimempty = true }
            )
            for _, jar in ipairs(java_test_jars) do
                if vim.fn.fnamemodify(jar, ":t") ~= "jacocoagent.jar" then
                    table.insert(bundles, jar)
                end
            end

            local function get_java_major(java_bin)
                local out = vim.fn.system({ java_bin, "-version" })
                local major = out:match('version%s+"(%d+)')
                return tonumber(major)
            end

            local function find_jdtls_java()
                local candidates = {}
                for _, ver in ipairs({ 25, 24, 21, 26, 23, 22 }) do
                    table.insert(candidates, string.format("/usr/lib/jvm/java-%d-openjdk/bin/java", ver))
                end
                for _, pattern in ipairs({
                    vim.fn.expand("~/.sdkman/candidates/java/*/bin/java"),
                    vim.fn.expand("~/.jdks/*/bin/java"),
                }) do
                    for _, bin in ipairs(vim.fn.glob(pattern, false, true)) do
                        table.insert(candidates, bin)
                    end
                end
                if vim.env.JAVA_HOME then
                    table.insert(candidates, vim.env.JAVA_HOME .. "/bin/java")
                end
                table.insert(candidates, "java")

                local fallback_bin, fallback_ver
                for _, bin in ipairs(candidates) do
                    if vim.fn.executable(bin) == 1 then
                        local ver = get_java_major(bin)
                        if ver and ver >= 21 and ver <= 26 then
                            return bin, ver
                        elseif ver and not fallback_bin then
                            fallback_bin, fallback_ver = bin, ver
                        end
                    end
                end
                return fallback_bin or "java", fallback_ver
            end

            local java_bin, java_ver = find_jdtls_java()
            if java_ver and java_ver >= 27 then
                local asm_jar = vim.fn.glob(install_path .. "/plugins/org.objectweb.asm_*.jar")
                local asm_major, asm_minor = asm_jar:match("org%.objectweb%.asm_(%d+)%.(%d+)%.")
                if asm_major and tonumber(asm_major) == 9 and tonumber(asm_minor) <= 9 then
                    vim.notify(
                        string.format(
                            "jdtls does not support JDK %d yet (ASM %s.%s < class version %d). Install JDK 21/25 (e.g. `sudo pacman -S jdk21-openjdk`) or update jdtls via :MasonUpdate.",
                            java_ver,
                            asm_major,
                            asm_minor,
                            java_ver + 44
                        ),
                        vim.log.levels.WARN,
                        { title = "nvim-jdtls" }
                    )
                    return
                end
            end

            local launcher_jar = vim.fn.glob(install_path .. "/plugins/org.eclipse.equinox.launcher_*.jar")
            if launcher_jar == "" then
                launcher_jar = install_path .. "/plugins/org.eclipse.equinox.launcher.jar"
            end

            local cmd = {
                java_bin,
                "-Declipse.application=org.eclipse.jdt.ls.core.id1",
                "-Dosgi.bundles.defaultStartLevel=4",
                "-Declipse.product=org.eclipse.jdt.ls.core.product",
                "-Dlog.protocol=true",
                "-Dlog.level=ALL",
                "-Xmx1g",
                "--add-modules=ALL-SYSTEM",
                "--add-opens",
                "java.base/java.util=ALL-UNNAMED",
                "--add-opens",
                "java.base/java.lang=ALL-UNNAMED",
                "-javaagent:" .. install_path .. "/lombok.jar",
                "-jar",
                launcher_jar,
                "-configuration",
                install_path .. "/config_" .. os_name,
                "-data",
                workspace_dir,
            }

            if java_ver and java_ver >= 24 then
                table.insert(cmd, 2, "-Djdk.xml.maxGeneralEntitySizeLimit=0")
                table.insert(cmd, 3, "-Djdk.xml.totalEntitySizeLimit=0")
            end

            local config = {
                cmd = cmd,
                root_dir = root_dir,
                settings = {
                    java = {
                        signatureHelp = { enabled = true },
                        extendedClientCapabilities = extendedClientCapabilities,
                        maven = { downloadSources = true },
                        referencesCodeLens = { enabled = true },
                        references = { includeDecompiledSources = true },
                        inlayHints = { parameterNames = { enabled = "all" } },
                        format = { enabled = true },
                        project = { referencedLibraries = libraries },
                    },
                },
                init_options = { bundles = bundles },
                on_attach = function(_, bufnr)
                    require("core.utils").set_keys(bufnr, {
                        { "n", "<leader>J", "", "Java" },
                        { "n", "<leader>Jo", jdtls.organize_imports, "Organize imports" },
                        { "n", "<leader>Jt", jdtls.test_class, "Test class" },
                        { "n", "<leader>JT", jdtls.test_nearest_method, "Test nearest method" },
                        { "n", "<leader>Jv", jdtls.extract_variable, "Extract variable" },
                        { "n", "<leader>Jc", jdtls.extract_constant, "Extract constant" },
                    })
                    vim.lsp.codelens.enable(true, { bufnr = bufnr })
                end,
            }

            vim.api.nvim_create_autocmd("FileType", {
                group = "nhattVim",
                pattern = "java",
                callback = function()
                    jdtls.start_or_attach(config)
                end,
            })
        end,
    },

    {
        "nhattVim/java-project.nvim", -- Optional
        opts = {},
        cmd = {
            "NewMavenProject",
            "NewGradleProject",
            "NewSpringBootProject",
        },
    },

    {
        "nvim-neotest/neotest",
        cmd = { "Neotest" },
        dependencies = {
            "nvim-neotest/nvim-nio",
            { "rcasia/neotest-java", cmd = "NeotestJava" },
        },
        config = function()
            require("neotest").setup({
                adapters = { require("neotest-java")() },
                floating = { border = "rounded" },
            })
        end,
    },
}
