return {
  {
    "mason-org/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUpdate" },
    build = ":MasonUpdate",
    keys = { { "<leader>cm", "<cmd>Mason<cr>", desc = "Mason (LSP/tool installer)" } },
    opts = {
      ui = { border = "rounded" },
      registries = { "github:mason-org/mason-registry" },
    },
  },

  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = {
        "lua_ls",
        "vtsls",       -- TypeScript / JavaScript
        "eslint",
        "basedpyright", -- Python types
        "ruff",         -- Python lint + format
        "jsonls",
        "yamlls",
        "html",
        "cssls",
        "taplo",
        "bashls",
        "marksman",
      },
      -- jdtls, metals and hls are driven by their own dedicated plugins.
      -- stylua/stylua3p_ls are formatter-shaped "servers" that conform already runs.
      automatic_enable = {
        exclude = { "jdtls", "metals", "hls", "stylua", "stylua3p_ls" },
      },
    },
    config = function(_, opts)
      -- Per-server overrides (Neovim 0.12 native vim.lsp.config API).
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            workspace = { checkThirdParty = false },
            codeLens = { enable = true },
            hint = { enable = true, arrayIndex = "Disable" },
            diagnostics = { globals = { "vim", "Snacks" } },
            format = { enable = false },
          },
        },
      })

      vim.lsp.config("vtsls", {
        settings = {
          typescript = {
            updateImportsOnFileMove = { enabled = "always" },
            suggest = { completeFunctionCalls = true },
            inlayHints = {
              parameterNames = { enabled = "literals" },
              parameterTypes = { enabled = true },
              variableTypes = { enabled = false },
              propertyDeclarationTypes = { enabled = true },
              functionLikeReturnTypes = { enabled = true },
            },
          },
          javascript = {
            updateImportsOnFileMove = { enabled = "always" },
            inlayHints = {
              parameterNames = { enabled = "literals" },
              parameterTypes = { enabled = true },
              functionLikeReturnTypes = { enabled = true },
            },
          },
          vtsls = { experimental = { completion = { enableServerSideFuzzyMatch = true } } },
        },
      })

      vim.lsp.config("basedpyright", {
        settings = {
          basedpyright = {
            analysis = {
              typeCheckingMode = "standard",
              autoSearchPaths = true,
              useLibraryCodeForTypes = true,
              diagnosticMode = "openFilesOnly",
              inlayHints = { variableTypes = true, callArgumentNames = true },
            },
          },
        },
      })

      -- Let ruff own lint/format, basedpyright own types.
      vim.lsp.config("ruff", {
        on_attach = function(client)
          client.server_capabilities.hoverProvider = false
        end,
      })

      vim.lsp.config("yamlls", {
        settings = { yaml = { keyOrdering = false } },
      })

      require("mason-lspconfig").setup(opts)
    end,
  },

  {
    "neovim/nvim-lspconfig",
    lazy = true,
    init = function()
      local grp = vim.api.nvim_create_augroup("jan_lsp_attach", { clear = true })
      vim.api.nvim_create_autocmd("LspAttach", {
        group = grp,
        callback = function(ev)
          local buf = ev.buf
          local client = vim.lsp.get_client_by_id(ev.data.client_id)
          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = "LSP: " .. desc })
          end

          map("n", "gd", function() Snacks.picker.lsp_definitions() end, "Goto definition")
          map("n", "gD", function() Snacks.picker.lsp_declarations() end, "Goto declaration")
          map("n", "gr", function() Snacks.picker.lsp_references() end, "References")
          map("n", "gI", function() Snacks.picker.lsp_implementations() end, "Goto implementation")
          map("n", "gy", function() Snacks.picker.lsp_type_definitions() end, "Goto type definition")
          map("n", "<leader>ss", function() Snacks.picker.lsp_symbols() end, "Document symbols")
          map("n", "<leader>sS", function() Snacks.picker.lsp_workspace_symbols() end, "Workspace symbols")
          map("n", "K", function() vim.lsp.buf.hover({ border = "rounded" }) end, "Hover docs")
          map("n", "gK", function() vim.lsp.buf.signature_help({ border = "rounded" }) end, "Signature help")
          map("i", "<C-k>", function() vim.lsp.buf.signature_help({ border = "rounded" }) end, "Signature help")
          map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
          map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("n", "<leader>cA", function()
            vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
          end, "Source action")

          if client and client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = buf })
          end
          if client and client:supports_method("textDocument/codeLens") then
            vim.lsp.codelens.enable(true, { bufnr = buf })
            map("n", "<leader>cl", vim.lsp.codelens.run, "Run code lens")
          end
        end,
      })
    end,
  },

  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim", words = { "Snacks" } },
      },
    },
  },
}
