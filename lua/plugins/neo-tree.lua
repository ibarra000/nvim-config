return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    default_component_configs = {
      git_status = {
        symbols = {
          modified = "M",
          renamed = "R",
          untracked = "?",
          ignored = "",
          unstaged = "",
          staged = "+",
          conflict = "!",
        },
      },
    },
  },
}
