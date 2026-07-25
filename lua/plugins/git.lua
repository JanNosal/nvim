return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "\u{2581}" },
        topdelete = { text = "\u{2594}" },
        changedelete = { text = "▎" },
        untracked = { text = "▎" },
      },
      current_line_blame_opts = { delay = 300, virt_text_pos = "eol" },
      on_attach = function(buf)
        local gs = require("gitsigns")
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
        end
        map("n", "]h", function()
          if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else gs.nav_hunk("next") end
        end, "Next hunk")
        map("n", "[h", function()
          if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else gs.nav_hunk("prev") end
        end, "Prev hunk")
        map({ "n", "v" }, "<leader>ghs", ":Gitsigns stage_hunk<CR>", "Stage hunk")
        map({ "n", "v" }, "<leader>ghr", ":Gitsigns reset_hunk<CR>", "Reset hunk")
        map("n", "<leader>ghS", gs.stage_buffer, "Stage buffer")
        map("n", "<leader>ghR", gs.reset_buffer, "Reset buffer")
        map("n", "<leader>ghu", gs.undo_stage_hunk, "Undo stage hunk")
        map("n", "<leader>ghp", gs.preview_hunk_inline, "Preview hunk inline")
        map("n", "<leader>ghb", function() gs.blame_line({ full = true }) end, "Blame line")
        map("n", "<leader>ghB", gs.blame, "Blame buffer")
        map("n", "<leader>ghd", gs.diffthis, "Diff against index")
        map("n", "<leader>ghD", function() gs.diffthis("~") end, "Diff against last commit")
        map("n", "<leader>ub", gs.toggle_current_line_blame, "Toggle inline blame")
        map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "Inner hunk")
      end,
    },
  },

  -- Full-screen diff + file history: the core local code-review tool.
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewToggleFiles" },
    opts = {
      enhanced_diff_hl = true,
      view = {
        merge_tool = { layout = "diff3_mixed", disable_diagnostics = true },
      },
      keymaps = {
        view = { { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diffview" } } },
        file_panel = { { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diffview" } } },
      },
    },
    keys = {
      { "<leader>gdd", "<cmd>DiffviewOpen<cr>", desc = "Review working tree" },
      {
        "<leader>gdb",
        function()
          local base = vim.fn.system("git rev-parse --abbrev-ref origin/HEAD 2>/dev/null"):gsub("%s+$", "")
          if base == "" then base = "main" end
          vim.cmd("DiffviewOpen " .. base .. "...HEAD")
        end,
        desc = "Review branch vs base (PR-style)",
      },
      { "<leader>gdh", "<cmd>DiffviewFileHistory<cr>", desc = "History (repo)" },
      { "<leader>gdf", "<cmd>DiffviewFileHistory --follow %<cr>", desc = "History (this file)" },
      { "<leader>gdl", "<cmd>'<,'>DiffviewFileHistory --follow<cr>", mode = "v", desc = "History (selection)" },
      { "<leader>gdm", "<cmd>DiffviewOpen<cr>", desc = "Resolve merge conflicts" },
      { "<leader>gdq", "<cmd>DiffviewClose<cr>", desc = "Close diffview" },
    },
  },

  -- Review GitHub PRs without leaving the editor.
  {
    "pwntester/octo.nvim",
    cmd = "Octo",
    dependencies = { "nvim-lua/plenary.nvim", "folke/snacks.nvim", "nvim-tree/nvim-web-devicons" },
    opts = {
      picker = "snacks",
      enable_builtin = true,
      default_to_projects_v2 = false,
      suppress_missing_scope = { projects_v2 = true },
    },
    keys = {
      { "<leader>gpl", "<cmd>Octo pr list<cr>", desc = "List PRs" },
      { "<leader>gps", "<cmd>Octo pr search<cr>", desc = "Search PRs" },
      { "<leader>gpo", "<cmd>Octo pr create<cr>", desc = "Create PR" },
      { "<leader>gpc", "<cmd>Octo pr checkout<cr>", desc = "Checkout PR" },
      { "<leader>gpd", "<cmd>Octo pr diff<cr>", desc = "PR diff" },
      { "<leader>gpr", "<cmd>Octo review start<cr>", desc = "Start review" },
      { "<leader>gpR", "<cmd>Octo review resume<cr>", desc = "Resume review" },
      { "<leader>gpS", "<cmd>Octo review submit<cr>", desc = "Submit review" },
      { "<leader>gpx", "<cmd>Octo review close<cr>", desc = "Discard review" },
      { "<leader>gpC", "<cmd>Octo comment add<cr>", desc = "Add comment" },
      { "<leader>gpt", "<cmd>Octo thread resolve<cr>", desc = "Resolve thread" },
      { "<leader>gil", "<cmd>Octo issue list<cr>", desc = "List issues" },
      { "<leader>gic", "<cmd>Octo issue create<cr>", desc = "Create issue" },
      { "<leader>gis", "<cmd>Octo issue search<cr>", desc = "Search issues" },
    },
  },
}
