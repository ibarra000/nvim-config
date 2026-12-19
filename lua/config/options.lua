-- Loaded before lazy.nvim starts. LazyVim defaults:
-- https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

local opt = vim.opt

opt.number = true
opt.relativenumber = false
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = false
opt.wrap = true
opt.breakindent = true
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = false
opt.winborder = "rounded"

-- Keep the system clipboard separate; use gy / gp for it (see keymaps.lua)
opt.clipboard = ""

-- Providers this config never uses (silences :checkhealth warnings)
vim.g.loaded_python3_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
