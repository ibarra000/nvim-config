# nvim-config

Personal Neovim setup on [LazyVim](https://www.lazyvim.org), for Windows. Includes the Tokyo Night theme and C/C++, Python, Rust and TypeScript language support.
Plugins, language servers and syntax parsers install themselves on first launch.

## Setup on a new machine

**1. Install the tools** (PowerShell):

```powershell
winget install -e --id Neovim.Neovim
winget install -e --id Git.Git
winget install -e --id BurntSushi.ripgrep.MSVC
winget install -e --id sharkdp.fd
winget install -e --id junegunn.fzf
winget install -e --id JesseDuffield.lazygit
winget install -e --id OpenJS.NodeJS.LTS      # Mason needs it for pyright and vtsls
winget install -e --id Python.Python.3.13     # Mason needs it for ruff
winget install -e --id Rustlang.Rustup        # then: rustup component add rust-analyzer
winget install -e --id MSYS2.MSYS2            # then in MSYS2: pacman -S mingw-w64-ucrt-x86_64-gcc, add C:\msys64\ucrt64\bin to PATH
cargo install tree-sitter-cli                 # nvim-treesitter needs it to build parsers
```

Install a [Nerd Font](https://www.nerdfonts.com) (e.g. JetBrainsMono Nerd Font) and select it in your terminal.

**2. Clone the config:**

```powershell
git clone https://github.com/ibarra000/nvim-config $env:LOCALAPPDATA\nvim
```

**3. Run `nvim`** and wait about a minute while everything installs. Restart once it finishes.

> Starting over: delete `$env:LOCALAPPDATA\nvim-data` and run `nvim` again.

## Layout

| File | Purpose |
|---|---|
| `lua/config/options.lua` | Editor settings: tabs (2 wide, not spaces), wrap, no relative numbers, separate system clipboard |
| `lua/config/keymaps.lua` | Custom keymaps (below) |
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
| `x` / `X` | Delete char / delete operator, without overwriting the yank |
| `<C-g>` | Toggle terminal |
| `<leader>L` | Lazy (plugin manager) |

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
