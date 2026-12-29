return {
  "folke/snacks.nvim",
  opts = {
    scroll = { enabled = false },
    indent = { animate = { enabled = false } },
    -- Find the current code block after a pause, not on every keystroke
    scope = { debounce = 100, treesitter = { injections = false } },
  },
}
