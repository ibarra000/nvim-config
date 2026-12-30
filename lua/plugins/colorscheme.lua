local green = "#9cc4a0"
local khaki = "#d8d3a0"
local teal = "#7fb3a6"

return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        -- Night mode is remembered between sessions (see <leader>uR in keymaps.lua)
        vim.cmd.colorscheme(vim.uv.fs_stat(vim.fn.stdpath("state") .. "/night") and "night" or "sage")
      end,
    },
  },
  { "folke/tokyonight.nvim", enabled = false },
  { "catppuccin/nvim", name = "catppuccin", enabled = false },
  {
    "vimcolorschemes/sage.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      styles = {
        comments = { italic = false },
      },
      overrides = {
        -- "Neo-tree" title, folders in pickers and lists
        Directory = { fg = green },
        -- Popups, messages and info diagnostics
        DiagnosticInfo = { fg = green },
        DiagnosticVirtualTextInfo = { fg = green },
        WhichKeyGroup = { fg = green },
        -- Git change markers
        Changed = { fg = khaki },
        GitSignsChange = { fg = khaki },
        -- File tree
        NeoTreeDirectoryName = { fg = green },
        NeoTreeDirectoryIcon = { fg = green },
        NeoTreeGitUntracked = { fg = "#7cc788" },
        NeoTreeGitUnstaged = { fg = khaki },
        NeoTreeGitModified = { fg = khaki },
        NeoTreeGitConflict = { fg = "#e36b6b" },
        NeoTreeDotfile = { fg = "#86998f" },
        NeoTreeModified = { fg = khaki },
        -- Blue file icons
        MiniIconsAzure = { fg = teal },
        MiniIconsBlue = { fg = teal },
      },
    },
  },
}
