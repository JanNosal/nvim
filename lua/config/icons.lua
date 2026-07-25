-- Nerd Font glyphs are written as \u{...} escapes so the file stays pure ASCII
-- on disk and cannot be mangled by editors or tooling that strip private-use
-- characters. LuaJIT expands these to UTF-8 at load time.
return {
  diagnostics = {
    error = "\u{ea87} ",
    warn = "\u{ea6c} ",
    info = "\u{ea74} ",
    hint = "\u{ea61} ",
  },
  git = {
    added = "+",
    modified = "~",
    removed = "-",
  },
  lsp = "\u{f085} ",
  sep = { left = "\u{e0b0}", right = "\u{e0b2}" },
  fold = { open = "\u{25bc}", close = "\u{25b6}" },
  dap = { breakpoint = "\u{25cf}", stopped = "\u{25b6}" },
  dashboard = {
    files = "\u{f07c} ",
    new = "\u{f15b} ",
    grep = "\u{f002} ",
    recent = "\u{f1da} ",
    session = "\u{f0c7} ",
    lazy = "\u{f0e7} ",
    mason = "\u{f0ad} ",
    quit = "\u{f011} ",
  },
}
