return {
  -- Java: jdtls needs a bespoke launcher, so it gets its own plugin.
  {
    "mfussenegger/nvim-jdtls",
    ft = { "java" },
    dependencies = { "mfussenegger/nvim-dap" },
    config = function()
      -- Discover installed JDKs instead of hardcoding paths, so the config
      -- moves between machines. Reads each candidate's `release` file.
      local function java_runtimes()
        local globs = {
          "/opt/homebrew/opt/openjdk*",
          "/usr/local/opt/openjdk*",
          "/Library/Java/JavaVirtualMachines/*",
          vim.fn.expand("~") .. "/Library/Java/JavaVirtualMachines/*",
        }
        local found = {}
        for _, glob in ipairs(globs) do
          for _, dir in ipairs(vim.fn.glob(glob, true, true)) do
            -- Plain home, .jdk bundle, or brew formula dir.
            for _, suffix in ipairs({ "", "/Contents/Home", "/libexec/openjdk.jdk/Contents/Home" }) do
              local home = dir .. suffix
              local fd = io.open(home .. "/release")
              if fd then
                local ver = fd:read("*a"):match('JAVA_VERSION="([%d._]+)"')
                fd:close()
                -- Java <= 8 reports "1.8.0_312"; 9+ reports "17.0.1".
                local legacy = ver and ver:match("^1%.(%d+)")
                local major = legacy or (ver and ver:match("^(%d+)"))
                if major then
                  local name = legacy and ("JavaSE-1." .. major) or ("JavaSE-" .. major)
                  found[name] = found[name] or home
                end
                break
              end
            end
          end
        end
        local out = {}
        for name, path in pairs(found) do
          table.insert(out, { name = name, path = path })
        end
        table.sort(out, function(a, b)
          return (tonumber(a.name:match("(%d+)$")) or 0) < (tonumber(b.name:match("(%d+)$")) or 0)
        end)
        return out
      end

      local function jdtls_config()
        local mason = vim.fn.stdpath("data") .. "/mason/packages/jdtls"
        local launcher = vim.fn.glob(mason .. "/plugins/org.eclipse.equinox.launcher_*.jar", true, true)[1]
        if not launcher then
          vim.notify("jdtls not installed — run :MasonInstall jdtls", vim.log.levels.WARN)
          return nil
        end

        local root = vim.fs.root(0, { "settings.gradle", "settings.gradle.kts", "build.gradle",
          "build.gradle.kts", "pom.xml", "mvnw", "gradlew", ".git" }) or vim.fn.getcwd()
        local workspace = vim.fn.stdpath("cache") .. "/jdtls/" .. vim.fn.fnamemodify(root, ":p:h:t")

        -- Debug + test bundles from mason, if present.
        local bundles = {}
        for _, pkg in ipairs({ "java-debug-adapter", "java-test" }) do
          local dir = vim.fn.stdpath("data") .. "/mason/packages/" .. pkg
          vim.list_extend(bundles, vim.fn.glob(dir .. "/extension/server/*.jar", true, true))
        end
        bundles = vim.tbl_filter(function(j) return not j:match("com%.microsoft%.java%.test%.runner%-jar%-with%-dependencies") end, bundles)

        return {
          cmd = {
            "java",
            "-Declipse.application=org.eclipse.jdt.ls.core.id1",
            "-Dosgi.bundles.defaultStartLevel=4",
            "-Declipse.product=org.eclipse.jdt.ls.core.product",
            "-Dlog.protocol=true",
            "-Dlog.level=ALL",
            "-Xmx2g",
            "--add-modules=ALL-SYSTEM",
            "--add-opens", "java.base/java.util=ALL-UNNAMED",
            "--add-opens", "java.base/java.lang=ALL-UNNAMED",
            "-jar", launcher,
            "-configuration", mason .. "/config_mac_arm",
            "-data", workspace,
          },
          root_dir = root,
          init_options = { bundles = bundles },
          settings = {
            java = {
              eclipse = { downloadSources = true },
              maven = { downloadSources = true },
              configuration = {
                updateBuildConfiguration = "interactive",
                runtimes = java_runtimes(),
              },
              implementationsCodeLens = { enabled = true },
              referencesCodeLens = { enabled = true },
              inlayHints = { parameterNames = { enabled = "all" } },
              format = { enabled = true },
              signatureHelp = { enabled = true },
              completion = {
                favoriteStaticMembers = {
                  "org.junit.jupiter.api.Assertions.*",
                  "org.junit.Assert.*",
                  "org.mockito.Mockito.*",
                  "org.assertj.core.api.Assertions.*",
                  "java.util.Objects.requireNonNull",
                },
                importOrder = { "java", "javax", "com", "org" },
              },
              sources = { organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 } },
              codeGeneration = {
                toString = { template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}" },
                useBlocks = true,
                hashCodeEquals = { useJava7Objects = true },
              },
            },
          },
        }
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("jan_jdtls", { clear = true }),
        pattern = "java",
        callback = function(ev)
          local cfg = jdtls_config()
          if not cfg then return end
          require("jdtls").start_or_attach(cfg)

          local function map(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
          end
          local jdtls = require("jdtls")
          map("<leader>coi", jdtls.organize_imports, "Organize imports")
          map("<leader>cov", jdtls.extract_variable, "Extract variable")
          map("<leader>coc", jdtls.extract_constant, "Extract constant")
          map("<leader>com", jdtls.extract_method, "Extract method")
          map("<leader>tt", function() jdtls.test_nearest_method() end, "Test nearest method")
          map("<leader>tT", function() jdtls.test_class() end, "Test class")
          vim.keymap.set("v", "<leader>com", function() jdtls.extract_method(true) end,
            { buffer = ev.buf, desc = "Extract method" })
        end,
      })
    end,
  },

  -- Scala: Metals drives build-server integration, so it is configured directly.
  {
    "scalameta/nvim-metals",
    ft = { "scala", "sbt" },
    dependencies = { "nvim-lua/plenary.nvim", "mfussenegger/nvim-dap" },
    config = function()
      local metals = require("metals")
      local cfg = metals.bare_config()

      cfg.settings = {
        -- Use the coursier-installed `metals` on PATH rather than a second
        -- copy managed by nvim-metals. Upgrade it with: cs update metals
        useGlobalExecutable = true,
        showImplicitArguments = true,
        showImplicitConversionsAndClasses = true,
        showInferredType = true,
        superMethodLensesEnabled = true,
        enableSemanticHighlighting = true,
        excludedPackages = { "akka.actor.typed.javadsl", "com.github.swagger.akka.javadsl" },
      }

      cfg.init_options.statusBarProvider = "off"
      cfg.capabilities = vim.lsp.protocol.make_client_capabilities()

      cfg.on_attach = function(_, bufnr)
        require("metals").setup_dap()
        local function map(lhs, rhs, desc)
          vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc })
        end
        map("<leader>cw", function() require("metals").hover_worksheet() end, "Hover worksheet")
        map("<leader>cM", function() require("metals").commands() end, "Metals commands")
        map("<leader>ci", function() require("metals").toggle_setting("showImplicitArguments") end, "Toggle implicits")
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("jan_metals", { clear = true }),
        pattern = { "scala", "sbt" },
        callback = function() metals.initialize_or_attach(cfg) end,
      })

      -- Lazy loads this plugin *during* the FileType event that triggered it, so
      -- the autocmd above misses the buffer that caused the load. Attach it here.
      if vim.tbl_contains({ "scala", "sbt" }, vim.bo.filetype) then
        metals.initialize_or_attach(cfg)
      end
    end,
  },
}
