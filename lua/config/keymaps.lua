-- Loaded on VeryLazy. LazyVim defaults:
-- https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua

local map = vim.keymap.set

-- Line motions
map({ "n", "x", "o" }, "<leader>h", "^", { desc = "Go to first character" })
map({ "n", "x", "o" }, "<leader>l", "g_", { desc = "Go to last character" })
map("n", "<leader>L", "<cmd>Lazy<cr>", { desc = "Lazy (plugin manager)" })
map("n", "<leader>a", "<cmd>keepjumps normal! ggVG<cr>", { desc = "Select all text" })

-- System clipboard
map({ "n", "x" }, "gy", '"+y', { desc = "Copy to clipboard" })
map({ "n", "x" }, "gp", '"+p', { desc = "Paste from clipboard" })

-- Delete without overwriting the yank register
map({ "n", "x" }, "x", '"_x', { desc = "Delete character" })
map({ "n", "x" }, "X", '"_d', { desc = "Delete operator" })

-- Terminal
map({ "n", "t" }, "<C-g>", function()
  Snacks.terminal.focus()
end, { desc = "Toggle terminal" })

-- Night mode (colors/night.lua). A marker file remembers it between sessions
local night = vim.fn.stdpath("state") .. "/night"
Snacks.toggle({
  name = "Night Mode",
  get = function()
    return vim.g.colors_name == "night"
  end,
  set = function(on)
    if on then
      vim.fn.writefile({}, night)
    else
      vim.fn.delete(night)
    end
    vim.cmd.colorscheme(on and "night" or "sage")
  end,
}):map("<leader>uR")
