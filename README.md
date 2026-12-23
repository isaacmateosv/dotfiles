# dotfiles

A minimal, fast zsh setup. It has Kali-style autosuggestions and syntax highlighting, plus fuzzy completion and a clean [Starship](https://starship.rs) prompt. Starship is the modern successor to powerlevel10k: it's written in Rust, it works in any shell, and one TOML file configures it.

```
~/code/app main ⇡1 !2 · 3s
❯ git che█ckout -b feature        ← grey text = suggestion from history
```

Startup takes about 0.25s. Plugins are plain git clones, with no framework or plugin manager.

## What you get

| Feature | How |
|---|---|
| Prompt | Starship: dir, git branch/status, language versions only inside projects, command duration, exit code. Plain Unicode only, so no Nerd Font is needed |
| Inline suggestions | [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions), from history first and then from completion |
| Syntax highlighting | [fast-syntax-highlighting](https://github.com/zdharma-continuum/fast-syntax-highlighting) (faster and richer than zsh-syntax-highlighting) |
| Fuzzy tab completion | [fzf-tab](https://github.com/Aloxaf/fzf-tab), with directory previews on `cd` and `z` |
| Extra completions | [zsh-completions](https://github.com/zsh-users/zsh-completions), plus case-insensitive and partial-word matching |
| History search | ↑/↓ match what you've typed ([history-substring-search](https://github.com/zsh-users/zsh-history-substring-search)); `Ctrl-R` for fuzzy search |
| Modern CLI | `eza` (ls), `bat` (cat/man), `fd` (find), `rg` (grep), `zoxide` (`z dir`), `fzf` |

Everything degrades gracefully. If a tool isn't installed, its part of the config is skipped.

## Install

```sh
git clone https://github.com/isaacmateosv/dotfiles ~/dotfiles
~/dotfiles/install.sh            # tools via brew / MacPorts / apt / pacman, plugins, symlinks
~/dotfiles/install.sh --no-pkgs  # skip the package manager (no sudo)
```

The installer backs up any existing `~/.zshrc` and `~/.config/starship.toml` to `*.bak.<timestamp>`, then symlinks the versions from this repo. Run it again any time to update the plugins.

Put machine-specific settings (secrets, work aliases) in `~/.zshrc.local`. That file isn't tracked.

## Keys

| Key | Action |
|---|---|
| `→` / `End` / `Ctrl-Space` | accept the whole suggestion |
| `Ctrl-→` / `Alt-→` | accept one word of the suggestion |
| `↑` / `↓` | search history for the current input |
| `Tab` | fuzzy completion menu (`<` `>` switch groups) |
| `Ctrl-R` | fuzzy history search |
| `Ctrl-T` | fuzzy-insert a file path |
| `Alt-C` | fuzzy `cd` |
| `Ctrl-X Ctrl-E` | edit the command in `$EDITOR` |

## Aliases

`ll`, `la`, `lt` (tree), `..`, `...`, `-` (previous dir), `d` (dir stack), `mkcd`, `reload`, `path`.

## Layout

```
install.sh
zsh/.zshrc               -> ~/.zshrc
starship/starship.toml   -> ~/.config/starship.toml
```
