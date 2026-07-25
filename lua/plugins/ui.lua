local icons = require("config.icons")

return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
      transparent_background = false,
      background = { dark = "mocha" },
      -- True black background with a desaturated pastel accent set.
      --
      -- base/mantle/crust are the editor bg, sidebar/statusline bg and float
      -- bg. Overriding all three avoids grey seams against the black.
      --
      -- Mocha's stock accents are vivid, and on #000000 the contrast makes
      -- them glow. These are pulled toward Material's muted tones: same hues,
      -- lower saturation. surface* stay dark so CursorLine/selection read as
      -- a subtle lift rather than a block of grey.
      color_overrides = {
        mocha = {
          base = "#000000",
          mantle = "#000000",
          crust = "#000000",

          surface0 = "#26282f",
          surface1 = "#383b45",
          surface2 = "#4b4f5c",
          overlay0 = "#5f6473",
          overlay1 = "#737887",
          overlay2 = "#878c9b",
          subtext0 = "#9ca2b0",
          subtext1 = "#b2b7c4",
          text = "#c8ccd8",

          rosewater = "#e0d2ce",
          flamingo = "#e2bfbf",
          pink = "#e2b4d2",
          mauve = "#bfa3dc",
          red = "#e9899a",
          maroon = "#dfa0a8",
          peach = "#e8a47c",
          yellow = "#e8d49b",
          green = "#b3d89c",
          teal = "#93c9ce",
          sky = "#92c7d8",
          sapphire = "#85b8ce",
          blue = "#96b4e0",
          lavender = "#b3badb",
        },
      },
      styles = {
        comments = { "italic" },
        conditionals = { "italic" },
      },
      integrations = {
        blink_cmp = true,
        dap = true,
        dap_ui = true,
        diffview = true,
        flash = true,
        gitsigns = true,
        lsp_trouble = true,
        mason = true,
        markdown = true,
        native_lsp = { enabled = true, underlines = {
          errors = { "undercurl" }, hints = { "undercurl" },
          warnings = { "undercurl" }, information = { "undercurl" },
        } },
        neotest = true,
        notify = true,
        octo = true,
        semantic_tokens = true,
        snacks = true,
        treesitter = true,
        treesitter_context = true,
        which_key = true,
      },
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = function()
      local icons = require("config.icons")
      return {
        options = {
          theme = "catppuccin-mocha",
          globalstatus = true,
          section_separators = { left = icons.sep.left, right = icons.sep.right },
          component_separators = { left = "", right = "" },
          disabled_filetypes = { statusline = { "dashboard", "snacks_dashboard" } },
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = { "branch" },
          lualine_c = {
            { "diagnostics", symbols = {
              error = icons.diagnostics.error, warn = icons.diagnostics.warn,
              info = icons.diagnostics.info, hint = icons.diagnostics.hint,
            } },
            { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
            { "filename", path = 1 },
          },
          lualine_x = {
            {
              function()
                local clients = vim.lsp.get_clients({ bufnr = 0 })
                if #clients == 0 then return "" end
                local names = vim.tbl_map(function(c) return c.name end, clients)
                return icons.lsp .. table.concat(names, ",")
              end,
            },
            { "diff", symbols = {
              added = icons.git.added, modified = icons.git.modified, removed = icons.git.removed,
            } },
          },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
        extensions = { "lazy", "mason", "trouble", "quickfix", "nvim-dap-ui" },
      }
    end,
  },

  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    keys = {
      { "<leader>bp", "<cmd>BufferLineTogglePin<cr>", desc = "Toggle pin" },
      { "<leader>bo", "<cmd>BufferLineCloseOthers<cr>", desc = "Close other buffers" },
    },
    opts = function()
      local icons = require("config.icons")
      return {
      options = {
        close_command = function(n) Snacks.bufdelete(n) end,
        right_mouse_command = function(n) Snacks.bufdelete(n) end,
        diagnostics = "nvim_lsp",
        always_show_bufferline = false,
        offsets = {
          { filetype = "snacks_layout_box", text = "Explorer", highlight = "Directory", text_align = "left" },
        },
        diagnostics_indicator = function(_, _, diag)
          local s = ""
          if diag.error then s = s .. " " .. icons.diagnostics.error .. diag.error end
          if diag.warning then s = s .. " " .. icons.diagnostics.warn .. diag.warning end
          return s
        end,
      },
      }
    end,
  },

  { "nvim-tree/nvim-web-devicons", lazy = true },

  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    opts = {
      bigfile = { enabled = true },
      quickfile = { enabled = true },
      indent = { enabled = true, animate = { enabled = false } },
      input = { enabled = true },
      notifier = { enabled = true, timeout = 3000 },
      scope = { enabled = true },
      statuscolumn = { enabled = true },
      words = { enabled = true },
      explorer = { enabled = true },
      picker = {
        enabled = true,
        sources = {
          explorer = { hidden = true, ignored = false },
          files = { hidden = true },
          grep = { hidden = true },
        },
      },
      dashboard = {
        enabled = true,
        preset = {
          keys = {
            { icon = icons.dashboard.files, key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
            { icon = icons.dashboard.new, key = "n", desc = "New File", action = ":ene | startinsert" },
            { icon = icons.dashboard.grep, key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
            { icon = icons.dashboard.recent, key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
            { icon = icons.dashboard.session, key = "s", desc = "Restore Session", section = "session" },
            { icon = icons.dashboard.lazy, key = "l", desc = "Lazy", action = ":Lazy" },
            { icon = icons.dashboard.mason, key = "m", desc = "Mason", action = ":Mason" },
            { icon = icons.dashboard.quit, key = "q", desc = "Quit", action = ":qa" },
          },
        },
        sections = {
          { section = "header" },
          { section = "keys", gap = 1, padding = 1 },
          { section = "startup" },
        },
      },
    },
    keys = {
      -- Find
      { "<leader><space>", function() Snacks.picker.smart() end, desc = "Smart find files" },
      { "<leader>ff", function() Snacks.picker.files() end, desc = "Find files" },
      { "<leader>fg", function() Snacks.picker.git_files() end, desc = "Find git files" },
      { "<leader>fr", function() Snacks.picker.recent() end, desc = "Recent files" },
      { "<leader>fb", function() Snacks.picker.buffers() end, desc = "Buffers" },
      { "<leader>fc", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Find config file" },
      { "<leader>fp", function() Snacks.picker.projects() end, desc = "Projects" },
      { "<leader>e", function() Snacks.explorer() end, desc = "File explorer" },

      -- Search
      { "<leader>sg", function() Snacks.picker.grep() end, desc = "Grep workspace" },
      { "<leader>sw", function() Snacks.picker.grep_word() end, desc = "Grep word/selection", mode = { "n", "x" } },
      { "<leader>sb", function() Snacks.picker.lines() end, desc = "Grep buffer lines" },
      { "<leader>sh", function() Snacks.picker.help() end, desc = "Help pages" },
      { "<leader>sk", function() Snacks.picker.keymaps() end, desc = "Keymaps" },
      { "<leader>sd", function() Snacks.picker.diagnostics() end, desc = "Diagnostics (workspace)" },
      { "<leader>sD", function() Snacks.picker.diagnostics_buffer() end, desc = "Diagnostics (buffer)" },
      { "<leader>sr", function() Snacks.picker.resume() end, desc = "Resume last picker" },
      { "<leader>su", function() Snacks.picker.undo() end, desc = "Undo history" },
      { "<leader>sc", function() Snacks.picker.commands() end, desc = "Commands" },
      { "<leader>s:", function() Snacks.picker.command_history() end, desc = "Command history" },
      { "<leader>sm", function() Snacks.picker.marks() end, desc = "Marks" },
      { "<leader>sj", function() Snacks.picker.jumps() end, desc = "Jumplist" },
      { "<leader>sq", function() Snacks.picker.qflist() end, desc = "Quickfix list" },
      { '<leader>s"', function() Snacks.picker.registers() end, desc = "Registers" },
      { "<leader>sT", function() Snacks.picker.colorschemes() end, desc = "Colorschemes" },

      -- Git
      { "<leader>gg", function() Snacks.lazygit() end, desc = "Lazygit" },
      { "<leader>gl", function() Snacks.picker.git_log() end, desc = "Git log" },
      { "<leader>gL", function() Snacks.picker.git_log_line() end, desc = "Git log (line)" },
      { "<leader>gf", function() Snacks.picker.git_log_file() end, desc = "Git log (file)" },
      { "<leader>gs", function() Snacks.picker.git_status() end, desc = "Git status" },
      { "<leader>gb", function() Snacks.picker.git_branches() end, desc = "Git branches" },
      { "<leader>gB", function() Snacks.gitbrowse() end, desc = "Open in browser", mode = { "n", "x" } },
      { "<leader>gY", function() Snacks.gitbrowse({ open = function(url) vim.fn.setreg("+", url) end, notify = true }) end, desc = "Copy permalink", mode = { "n", "x" } },

      -- Buffers / misc
      { "<leader>bd", function() Snacks.bufdelete() end, desc = "Delete buffer" },
      { "<leader>bD", function() Snacks.bufdelete.other() end, desc = "Delete other buffers" },
      { "<leader>cR", function() Snacks.rename.rename_file() end, desc = "Rename file" },
      { "<leader>un", function() Snacks.notifier.hide() end, desc = "Dismiss notifications" },
      { "<leader>nh", function() Snacks.notifier.show_history() end, desc = "Notification history" },
      { "<leader>z", function() Snacks.zen() end, desc = "Zen mode" },
      { "]]", function() Snacks.words.jump(vim.v.count1) end, desc = "Next reference", mode = { "n", "t" } },
      { "[[", function() Snacks.words.jump(-vim.v.count1) end, desc = "Prev reference", mode = { "n", "t" } },
    },
    init = function()
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        callback = function()
          _G.dd = function(...) Snacks.debug.inspect(...) end
          _G.bt = function() Snacks.debug.backtrace() end
          Snacks.toggle.option("spell", { name = "spelling" }):map("<leader>us")
          Snacks.toggle.option("wrap", { name = "wrap" }):map("<leader>uw")
          Snacks.toggle.option("relativenumber", { name = "relative number" }):map("<leader>uL")
          Snacks.toggle.diagnostics():map("<leader>ud")
          Snacks.toggle.line_number():map("<leader>ul")
          Snacks.toggle.treesitter():map("<leader>uT")
          Snacks.toggle.inlay_hints():map("<leader>uh")
          Snacks.toggle.indent():map("<leader>ug")
          Snacks.toggle.dim():map("<leader>uD")
        end,
      })
    end,
  },

  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      { "<leader>st", function() Snacks.picker.todo_comments() end, desc = "Todo comments" },
      { "]t", function() require("todo-comments").jump_next() end, desc = "Next todo" },
      { "[t", function() require("todo-comments").jump_prev() end, desc = "Prev todo" },
    },
  },
}
