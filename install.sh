#!/usr/bin/env bash
# Installs the terminal setup: CLI tools, zsh plugins, and symlinked configs.
#   ./install.sh            everything
#   ./install.sh --no-pkgs  skip package manager (no sudo); plugins + configs only
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGDIR="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins"
PKGS=(starship fzf eza bat fd ripgrep zoxide)
PLUGINS=(
  zsh-users/zsh-autosuggestions
  zsh-users/zsh-completions
  zsh-users/zsh-history-substring-search
  zdharma-continuum/fast-syntax-highlighting
  Aloxaf/fzf-tab
)

say()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m  %s\n' "$*"; }

install_pkgs() {
  if command -v brew >/dev/null; then
    say "Installing packages with Homebrew"; brew install "${PKGS[@]}"
  elif command -v port >/dev/null; then
    # -b: prebuilt binaries only (never compile rust & co. from source); -p: keep going on failures
    say "Installing packages with MacPorts (sudo)"; sudo port -N -b -p install "${PKGS[@]}" || true
  elif command -v pacman >/dev/null; then
    say "Installing packages with pacman (sudo)"; sudo pacman -S --needed --noconfirm "${PKGS[@]}" zsh
  elif command -v apt-get >/dev/null; then
    say "Installing packages with apt (sudo)"
    sudo apt-get update -qq
    sudo apt-get install -y zsh fzf bat fd-find ripgrep zoxide eza || \
      sudo apt-get install -y zsh fzf bat fd-find ripgrep zoxide
    command -v starship >/dev/null || curl -sS https://starship.rs/install.sh | sh -s -- -y
  else
    warn "No supported package manager found; install manually: ${PKGS[*]}"
  fi
  cargo_fallback
}

# Build whatever is still missing with cargo (e.g. eza has no MacPorts binary).
cargo_fallback() {
  local cargo; cargo="$(command -v cargo || echo "$HOME/.cargo/bin/cargo")"
  local p bin crate
  for p in "${PKGS[@]}"; do
    case $p in
      ripgrep) bin=rg; crate=ripgrep ;;
      fd)      bin=fd; crate=fd-find ;;
      fzf)     bin=fzf; crate="" ;;          # not a Rust tool
      *)       bin=$p; crate=$p ;;
    esac
    command -v "$bin" >/dev/null && continue
    if [[ -x $cargo && -n $crate ]]; then
      say "Building $p with cargo"; "$cargo" install --locked "$crate" || warn "cargo install $p failed"
    else
      warn "$p is still missing; install it manually"
    fi
  done
}

install_plugins() {
  mkdir -p "$PLUGDIR"
  for repo in "${PLUGINS[@]}"; do
    dir="$PLUGDIR/${repo#*/}"
    if [[ -d $dir/.git ]]; then
      say "Updating ${repo#*/}"; git -C "$dir" pull -q --ff-only
    else
      say "Cloning ${repo#*/}"; git clone -q --depth 1 "https://github.com/$repo" "$dir"
    fi
  done
}

link() {  # link <source in repo> <target>
  local src="$DOTFILES/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -L $dst ]]; then
    rm "$dst"
  elif [[ -e $dst ]]; then
    local bak="$dst.bak.$(date +%Y%m%d%H%M%S)"
    warn "Backing up existing $dst -> $bak"; mv "$dst" "$bak"
  fi
  ln -s "$src" "$dst"; say "Linked $dst"
}

[[ ${1:-} == --no-pkgs ]] || install_pkgs
install_plugins
link zsh/.zshrc            "$HOME/.zshrc"
link starship/starship.toml "${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml"

say "Done. Open a new terminal, or run: exec zsh"
