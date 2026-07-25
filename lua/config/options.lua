vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local o = vim.opt

o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.termguicolors = true
o.background = "dark"

o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.smartindent = true
o.breakindent = true

o.ignorecase = true
o.smartcase = true
o.inccommand = "split"

o.splitright = true
o.splitbelow = true
o.scrolloff = 8
o.sidescrolloff = 8

o.undofile = true
o.swapfile = false
o.updatetime = 200
-- Must stay comfortably above which-key's `delay`, or a pending <leader>
-- sequence times out and replays as plain motions before the hint appears.
o.timeoutlen = 600

o.completeopt = "menu,menuone,noselect"
o.pumheight = 12
o.winborder = "rounded"

o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
local icons = require("config.icons")
o.fillchars = { eob = " ", fold = " ", foldopen = icons.fold.open, foldsep = " ", foldclose = icons.fold.close }

o.foldmethod = "expr"
o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
o.foldlevel = 99
o.foldtext = ""

o.confirm = true
o.mouse = "a"
o.clipboard = "unnamedplus"
o.laststatus = 3

vim.diagnostic.config({
  virtual_text = { spacing = 2, prefix = "●" },
  severity_sort = true,
  float = { border = "rounded", source = true },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = icons.diagnostics.error,
      [vim.diagnostic.severity.WARN] = icons.diagnostics.warn,
      [vim.diagnostic.severity.INFO] = icons.diagnostics.info,
      [vim.diagnostic.severity.HINT] = icons.diagnostics.hint,
    },
  },
})
