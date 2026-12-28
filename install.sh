#!/bin/sh
# macOS / Linux setup: curl -fsSL https://raw.githubusercontent.com/ibarra000/nvim-config/main/install.sh | sh
# Safe to re-run: updates this config, and backs up any other existing Neovim config.
set -eu

REPO=https://github.com/ibarra000/nvim-config
CONF="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
BIN="$HOME/.local/bin"

say() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }
root() { if [ "$(id -u)" = 0 ]; then "$@"; else sudo "$@"; fi }

nvim_ok() {
  have nvim && nvim --headless --clean +'lua if vim.fn.has("nvim-0.12") == 0 then vim.cmd("cq") end' +qa >/dev/null 2>&1
}

linux_packages() {
  # Skip Node if it is already here: NodeSource/nvm installs conflict with distro packages
  node="nodejs npm"
  if have npm; then node=; fi
  if have apt-get; then
    root apt-get update
    root apt-get install -y git curl tar unzip gcc ripgrep fd-find fzf $node python3 python3-venv
    have fd || ln -sf "$(command -v fdfind)" "$BIN/fd"
  elif have dnf; then
    root dnf install -y git curl tar unzip gcc ripgrep fd-find fzf $node python3
  elif have pacman; then
    root pacman -Syu --needed --noconfirm git curl tar unzip gcc ripgrep fd fzf $node python lazygit
  else
    die "unsupported distro (needs apt, dnf or pacman)"
  fi
}

# Distro packages are often too old (or missing), so use the official builds
linux_nvim() {
  case "$(uname -m)" in
    x86_64) arch=x86_64 ;;
    aarch64 | arm64) arch=arm64 ;;
    *) die "unsupported CPU: $(uname -m)" ;;
  esac
  if ! nvim_ok; then
    say "Installing Neovim"
    rm -rf "$HOME/.local/opt/nvim"
    mkdir -p "$HOME/.local/opt/nvim"
    curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$arch.tar.gz" -o "$TMP/nvim.tgz"
    tar xzf "$TMP/nvim.tgz" -C "$HOME/.local/opt/nvim" --strip-components=1
    ln -sf "$HOME/.local/opt/nvim/bin/nvim" "$BIN/nvim"
  fi
  if ! have lazygit; then
    say "Installing lazygit"
    tag=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/jesseduffield/lazygit/releases/latest)
    tag=${tag##*/v}
    curl -fsSL "https://github.com/jesseduffield/lazygit/releases/download/v$tag/lazygit_${tag}_linux_$arch.tar.gz" -o "$TMP/lazygit.tgz"
    tar xzf "$TMP/lazygit.tgz" -C "$BIN" lazygit
  fi
}

main() {
  TMP=$(mktemp -d)
  trap 'rm -rf "$TMP"' EXIT
  mkdir -p "$BIN"
  OLDPATH=$PATH
  PATH="$BIN:$HOME/.cargo/bin:$PATH"
  export PATH

  say "Installing tools"
  case "$(uname -s)" in
    Darwin)
      have brew || die "install Homebrew first: https://brew.sh"
      xcode-select -p >/dev/null 2>&1 || die "run 'xcode-select --install' first, then try again"
      brew install neovim git ripgrep fd fzf lazygit node python
      ;;
    Linux)
      linux_packages
      linux_nvim
      ;;
    *) die "unsupported OS: $(uname -s)" ;;
  esac
  nvim_ok || die "Neovim 0.12 or newer is needed, found: $(nvim --version 2>/dev/null | head -n 1)"

  if ! have rustup; then
    say "Installing Rust"
    curl -fsSL https://sh.rustup.rs -o "$TMP/rustup.sh"
    sh "$TMP/rustup.sh" -y
  fi
  rustup component add rust-analyzer

  if [ -d "$CONF/.git" ] && git -C "$CONF" remote get-url origin 2>/dev/null | grep -q 'ibarra000/nvim-config'; then
    say "Updating config"
    git -C "$CONF" pull --ff-only
  else
    if [ -e "$CONF" ]; then
      backup="$CONF.bak.$(date +%Y%m%d%H%M%S)"
      say "Backing up existing config to $backup"
      mv "$CONF" "$backup"
    fi
    say "Cloning config"
    git clone "$REPO" "$CONF"
    say "Downloading plugins"
    nvim --headless +qa
    # The first launch rewrites the lockfile with the latest versions: go back to the pinned ones
    git -C "$CONF" checkout -q -- lazy-lock.json
  fi

  say "Installing pinned plugin versions"
  nvim --headless '+Lazy! restore' +qa

  printf '\n'
  say "Done. Run 'nvim' and leave it open until language servers and parsers finish installing."
  case ":$OLDPATH:" in
    *":$BIN:"*) ;;
    *) say "Add $BIN to your PATH first (or log out and in again)." ;;
  esac
}

# stdin is this script when piped, so keep the tools from reading it
main </dev/null
