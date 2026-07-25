; Overrides nvim-treesitter's markdown injections query.
;
; Its version captures the fence language as @_lang and resolves it with the
; custom (#set-lang-from-info-string!) directive, which is incompatible with
; Neovim 0.12's treesitter internals and crashes on every markdown buffer:
;   treesitter.lua:197: attempt to call method 'range' (a nil value)
;
; This is Neovim's own runtime query, which captures @injection.language
; directly and needs no custom directive. ~/.config/nvim comes first on the
; runtimepath, so this file wins as the base query.
;
; Remove this file if nvim-treesitter is migrated to its `main` branch.

(fenced_code_block
  (info_string
    (language) @injection.language)
  (code_fence_content) @injection.content)

((html_block) @injection.content
  (#set! injection.language "html")
  (#set! injection.combined)
  (#set! injection.include-children))

((minus_metadata) @injection.content
  (#set! injection.language "yaml")
  (#offset! @injection.content 1 0 -1 0)
  (#set! injection.include-children))

((plus_metadata) @injection.content
  (#set! injection.language "toml")
  (#offset! @injection.content 1 0 -1 0)
  (#set! injection.include-children))

([
  (inline)
  (pipe_table_cell)
] @injection.content
  (#set! injection.language "markdown_inline"))
