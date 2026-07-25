return {
  -- Evaluate the fenced code block under the cursor, insert the output inline
  -- as a RESULTS block. Captures stdout, so avoid it for interactive or
  -- long-running scripts -- those will block the editor.
  {
    "jubnzv/mdeval.nvim",
    ft = { "markdown" },
    cmd = { "MdEval", "MdEvalClean" },
    opts = {
      require_confirmation = false,
    },
    init = function()
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("mdeval_keys", { clear = true }),
        pattern = "markdown",
        callback = function(ev)
          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = ev.buf, desc = desc })
          end
          map("<leader>rb", "<cmd>MdEval<cr>", "Eval code block")
          map("<leader>rc", "<cmd>MdEvalClean<cr>", "Clear eval results")
        end,
      })
    end,
  },
}
