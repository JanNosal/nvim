return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    keys = {
      {
        "<leader>cf",
        function() require("conform").format({ async = true, lsp_format = "fallback" }) end,
        mode = { "n", "v" },
        desc = "Format buffer",
      },
      {
        "<leader>uf",
        function()
          vim.g.disable_autoformat = not vim.g.disable_autoformat
          vim.notify("Autoformat on save: " .. (vim.g.disable_autoformat and "OFF" or "ON"))
        end,
        desc = "Toggle format on save",
      },
    },
    opts = {
      default_format_opts = { lsp_format = "fallback" },
      format_on_save = function(bufnr)
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then return end
        return { timeout_ms = 3000, lsp_format = "fallback" }
      end,
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "ruff_fix", "ruff_format" },
        javascript = { "prettierd", "prettier", stop_after_first = true },
        javascriptreact = { "prettierd", "prettier", stop_after_first = true },
        typescript = { "prettierd", "prettier", stop_after_first = true },
        typescriptreact = { "prettierd", "prettier", stop_after_first = true },
        json = { "prettierd", "prettier", stop_after_first = true },
        jsonc = { "prettierd", "prettier", stop_after_first = true },
        yaml = { "prettierd", "prettier", stop_after_first = true },
        html = { "prettierd", "prettier", stop_after_first = true },
        css = { "prettierd", "prettier", stop_after_first = true },
        scss = { "prettierd", "prettier", stop_after_first = true },
        markdown = { "prettierd", "prettier", stop_after_first = true },
        sh = { "shfmt" },
        bash = { "shfmt" },
        -- java (jdtls), scala (metals), haskell (ormolu via hls) format over LSP
      },
      formatters = {
        shfmt = { prepend_args = { "-i", "2", "-ci" } },
      },
    },
  },

  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile", "BufWritePost" },
    opts = {
      linters_by_ft = {
        markdown = { "markdownlint-cli2" },
        dockerfile = { "hadolint" },
        sh = { "shellcheck" },
        bash = { "shellcheck" },
      },
    },
    config = function(_, opts)
      local lint = require("lint")
      lint.linters_by_ft = opts.linters_by_ft

      -- nvim-lint pipes the buffer to markdownlint over stdin, so the linter never sees
      -- a path and cannot find a project config on its own. Locate it and pass it along.
      local md_config_names = {
        ".markdownlint.yaml", ".markdownlint.yml", ".markdownlint.json", ".markdownlint.jsonc",
        ".markdownlint-cli2.yaml", ".markdownlint-cli2.jsonc",
      }
      local function use_nearest_markdownlint_config()
        local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
        local found = dir and dir ~= "" and vim.fs.find(md_config_names, { upward = true, path = dir })[1]
        lint.linters["markdownlint-cli2"].args = found and { "--config", found, "-" } or { "-" }
      end

      local grp = vim.api.nvim_create_augroup("jan_lint", { clear = true })
      vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
        group = grp,
        callback = function()
          local names = lint.linters_by_ft[vim.bo.filetype] or {}
          local runnable = {}
          for _, name in ipairs(names) do
            local linter = lint.linters[name]
            local cmd = type(linter) == "table" and linter.cmd or name
            if vim.fn.executable(cmd) == 1 then table.insert(runnable, name) end
          end
          if vim.bo.filetype == "markdown" then use_nearest_markdownlint_config() end
          if #runnable > 0 then lint.try_lint(runnable) end
        end,
      })
    end,
  },

  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    event = "VeryLazy",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = {
        "stylua",
        "prettierd",
        "shfmt",
        "shellcheck",
        "markdownlint-cli2",
        "jdtls",
        "java-debug-adapter",
        "java-test",
        "debugpy",
        "js-debug-adapter",
      },
      run_on_start = true,
      auto_update = false,
    },
  },
}
