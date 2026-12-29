-- Stop LazyVim's "Goto Type Definition" from replacing gy (copy to clipboard) in files with a
-- language server. Type definition moves to gY.
return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      ["*"] = {
        keys = {
          { "gy", false },
          { "gY", vim.lsp.buf.type_definition, desc = "Goto Type Definition" },
        },
      },
    },
  },
}
