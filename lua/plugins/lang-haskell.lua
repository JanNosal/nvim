return {
  {
    "mrcjkb/haskell-tools.nvim",
    version = "^6",
    lazy = false, -- the plugin registers its own filetype handling
    init = function()
      vim.g.haskell_tools = {
        hls = {
          on_attach = function(_, bufnr)
            local ht = require("haskell-tools")
            local function map(lhs, rhs, desc)
              vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = desc })
            end
            map("<leader>cht", ht.hoogle.hoogle_signature, "Hoogle signature search")
            map("<leader>che", ht.lsp.buf_eval_all, "Evaluate all code snippets")
            map("<leader>chs", ht.repl.toggle, "Toggle GHCi repl (package)")
            map("<leader>chf", function() ht.repl.toggle(vim.api.nvim_buf_get_name(0)) end, "Toggle GHCi repl (file)")
            map("<leader>chq", ht.repl.quit, "Quit GHCi repl")
          end,
          default_settings = {
            haskell = {
              formattingProvider = "ormolu",
              cabalFormattingProvider = "cabalfmt",
              checkProject = true,
              maxCompletions = 40,
            },
          },
        },
        tools = {
          repl = { handler = "builtin" },
        },
      }
    end,
  },

  {
    "luc-tielen/telescope_hoogle",
    enabled = false, -- haskell-tools provides Hoogle search directly
  },
}
