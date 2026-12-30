# nvim-config

Personal Neovim setup on [LazyVim](https://www.lazyvim.org) for Windows, macOS and Linux. Includes the Sage theme and C/C++, Python, Rust and TypeScript language support.
Plugins, language servers and syntax parsers install themselves on first launch.

## Setup

**Windows** (PowerShell):

```powershell
irm https://raw.githubusercontent.com/ibarra000/nvim-config/main/install.ps1 | iex
```

**macOS** (needs [Homebrew](https://brew.sh)) **and Linux** (apt, dnf or pacman):

```sh
curl -fsSL https://raw.githubusercontent.com/ibarra000/nvim-config/main/install.sh | sh
```

This installs Neovim, every tool the config needs and a [Nerd Font](https://www.nerdfonts.com/font-downloads) you pick from a list (for icons), then the config and its plugins. An existing Neovim config is backed up first. Run it again any time to update.

Then set your terminal font to the one you picked, e.g. `CaskaydiaMono NF` (Windows Terminal: `Ctrl+,` > your profile > Appearance) and run `nvim`. Leave it open for a minute the first time while language servers and parsers install.

> Starting over: delete `$env:LOCALAPPDATA\nvim-data` (Windows) or `~/.local/share/nvim` (macOS/Linux) and run `nvim` again.

> The font menu is skipped if you already have a Nerd Font. To add another, set `NERD_FONT` first: `$env:NERD_FONT = 'Hack'` (Windows) or `export NERD_FONT=Hack` (macOS/Linux).

## Layout

| File | Purpose |
|---|---|
| `lua/config/options.lua` | Editor settings: tabs (2 wide, not spaces), wrap, no relative numbers, separate system clipboard |
| `lua/config/keymaps.lua` | Custom keymaps (below) |
| `colors/night.lua` | Night mode: Sage converted to warm reds, almost no blue |
| `lua/plugins/hardtime.lua` | Hints for better motions (`:Hardtime report`) |
| `lua/plugins/*.lua` | Plugin overrides and additions (each file returns a lazy.nvim spec) |
| `lazyvim.json` | Enabled LazyVim extras (`lang.clangd`, `lang.python`, `lang.rust`, `lang.typescript`); manage with `:LazyExtras` |
| `lazy-lock.json` | Pinned plugin versions |

## Keymaps (`<leader>` = Space)

Press `<leader>` and wait: which-key lists everything. `<leader>sk` searches all keymaps.

**Custom**

| Key | Action |
|---|---|
| `<leader>h` / `<leader>l` | First / last non-blank character |
| `<leader>a` | Select all |
| `gy` / `gp` | Copy to / paste from system clipboard |
| `gY` | Go to type definition (LazyVim uses `gy`) |
| `x` / `X` | Delete char / delete operator, without overwriting the yank |
| `<C-g>` | Focus terminal, or hide it if you are in it |
| `<leader>L` | Lazy (plugin manager) |
| `<leader>uR` | Night mode on / off (remembered between sessions) |

**LazyVim defaults worth knowing**

| Key | Action |
|---|---|
| `<leader><space>` / `<leader>ff` | Find files |
| `<leader>/` | Grep project |
| `<leader>,` | Open buffers |
| `<leader>fr` | Recent files |
| `<leader>e` | File explorer |
| `<leader>bd` | Close buffer |
| `<leader>gg` | Lazygit |
| `<leader>sd` | Diagnostics |
| `gd` / `K` | Go to definition / hover docs |
| `<leader>ca` / `<leader>cr` / `<leader>cf` | Code action / rename / format |
| `<leader>cm` | Mason (language servers & tools) |
| `<C-s>` | Save |
| `<leader>qq` | Quit all |

## Maintenance

| Task | How |
|---|---|
| Update plugins | `:Lazy sync` (also checks automatically) |
| Add a language (Go, Java, ...) | `:LazyExtras`, put the cursor on `lang.<name>`, press `x` |
| Remove a language | Same as above, press `x` again, then `:Lazy clean` and `:MasonUninstall <package>` |
| Language servers / formatters | `:Mason` |
| Diagnose problems | `:checkhealth`, `:LspInfo`, `:Lazy log` |

## Troubleshooting

- **Explorer or picker errors**: `fd` or `fzf` isn't on PATH. Install them and restart the terminal.
- **Mason install fails for pyright, vtsls or ruff**: Node.js or Python isn't on PATH. Install them and restart the terminal. Check `:MasonLog` for the exact error.
- **Mason "wget/unzip not found" errors**: harmless on Windows. Mason falls back to PowerShell for downloads.
- **Treesitter "lock file appears stale"**: delete `$env:LOCALAPPDATA\tree-sitter\lock\*.lock`.
- **clangd can't find headers in a C/C++ project**: it needs a `compile_commands.json` in the project root (CMake: `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON`). Check with `:LspInfo`.
- **`:checkhealth snacks` image errors**: harmless. Image preview needs a kitty, WezTerm or Ghostty terminal.
