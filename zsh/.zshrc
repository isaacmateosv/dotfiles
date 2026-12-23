# ~/.zshrc — minimal, fast zsh. Kali-style suggestions, done better.
# https://github.com/isaacmateosv/dotfiles

# ── Paths ────────────────────────────────────────────────────────────────
ZPLUGDIR=${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins
ZCACHE=${XDG_CACHE_HOME:-$HOME/.cache}/zsh
[[ -d $ZCACHE ]] || mkdir -p $ZCACHE
_has() { (( $+commands[$1] )) }
_plug() { [[ -r $ZPLUGDIR/$1/$2 ]] && source $ZPLUGDIR/$1/$2 }

# ── Options ──────────────────────────────────────────────────────────────
setopt autocd auto_pushd pushd_ignore_dups pushd_silent
setopt extended_glob interactive_comments no_beep
setopt complete_in_word always_to_end

HISTFILE=$HOME/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt extended_history share_history hist_ignore_all_dups \
       hist_ignore_space hist_reduce_blanks hist_verify

# ── Completion ───────────────────────────────────────────────────────────
fpath=($ZPLUGDIR/zsh-completions/src /opt/local/share/zsh/site-functions
       /opt/homebrew/share/zsh/site-functions /usr/local/share/zsh/site-functions $fpath)
autoload -Uz compinit
# Full security check at most once a day; otherwise load from cache (fast startup).
if [[ -n $ZCACHE/zcompdump(#qN.mh+24) || ! -e $ZCACHE/zcompdump ]]; then
  compinit -d $ZCACHE/zcompdump
else
  compinit -C -d $ZCACHE/zcompdump
fi

zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path $ZCACHE/compcache
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*:git-checkout:*' sort false

if _has fzf && [[ -d $ZPLUGDIR/fzf-tab ]]; then
  zstyle ':completion:*' menu no
  zstyle ':fzf-tab:*' fzf-flags --height=40% --layout=reverse --border=none
  zstyle ':fzf-tab:*' switch-group '<' '>'
  if _has eza; then
    zstyle ':fzf-tab:complete:(cd|z|__zoxide_z):*' fzf-preview 'eza -1 --color=always --icons=never $realpath'
  else
    zstyle ':fzf-tab:complete:(cd|z|__zoxide_z):*' fzf-preview 'ls -1 $realpath'
  fi
  _plug fzf-tab fzf-tab.plugin.zsh       # must come after compinit
else
  zstyle ':completion:*' menu select     # fallback: arrow-key menu
fi

# ── Keybindings (emacs-style) ────────────────────────────────────────────
bindkey -e
WORDCHARS=${WORDCHARS//[\/.-]}               # ctrl-w / alt-b stop at / . -
bindkey '^[[1;5C' forward-word   '^[[1;5D' backward-word   # ctrl ←/→
bindkey '^[[1;3C' forward-word   '^[[1;3D' backward-word   # alt  ←/→
bindkey '^[f'     forward-word   '^[b'     backward-word   # iTerm "natural" alt
bindkey '^[[H' beginning-of-line '^[[F' end-of-line '^[[3~' delete-char
autoload -Uz edit-command-line; zle -N edit-command-line
bindkey '^X^E' edit-command-line                          # edit cmd in $EDITOR

# ── Tools ────────────────────────────────────────────────────────────────
export EDITOR=${EDITOR:-vim} PAGER=${PAGER:-less} LESS='-R -F -i'
export CLICOLOR=1

if _has fzf; then
  export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --border=none --info=inline'
  if _has fd; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
  fi
  source <(fzf --zsh 2>/dev/null)           # ctrl-r history, ctrl-t files, alt-c cd
fi
_has zoxide && eval "$(zoxide init zsh)"    # `z foo` jumps to frecent dirs

# ── Aliases ──────────────────────────────────────────────────────────────
if _has eza; then
  alias ls='eza --group-directories-first'
  alias ll='eza -l --git --group-directories-first --time-style=relative'
  alias la='ll -a'
  alias lt='eza --tree --level=2 --group-directories-first'
else
  alias ll='ls -lh' la='ls -lAh'
fi
_has bat    || { _has batcat && alias bat=batcat }   # Debian/Ubuntu name
_has fd     || { _has fdfind && alias fd=fdfind }
_has bat    && export MANPAGER="sh -c 'col -bx | bat -l man -p'" MANROFFOPT='-c'

alias grep='grep --color=auto'
alias ..='cd ..' ...='cd ../..' ....='cd ../../..'
alias -- -='cd -'
alias d='dirs -v | head -10'
alias reload='exec zsh'
alias path='print -l $path'
mkcd() { mkdir -p -- "$1" && cd -- "$1" }

# ── Suggestions + highlighting (order matters) ───────────────────────────
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=40
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
ZSH_AUTOSUGGEST_MANUAL_REBIND=1             # faster; widgets bound once
_plug zsh-autosuggestions zsh-autosuggestions.zsh
bindkey '^ ' autosuggest-accept   # ctrl-space accepts all; → too; ctrl/alt-→ accepts a word

_plug fast-syntax-highlighting fast-syntax-highlighting.plugin.zsh

_plug zsh-history-substring-search zsh-history-substring-search.zsh
if (( $+functions[history-substring-search-up] )); then
  HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND='bg=default,fg=magenta,bold'
  HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1
  bindkey '^[[A' history-substring-search-up   '^[OA' history-substring-search-up
  bindkey '^[[B' history-substring-search-down '^[OB' history-substring-search-down
fi

# ── Prompt ───────────────────────────────────────────────────────────────
if _has starship; then
  eval "$(starship init zsh)"
else
  PROMPT='%F{cyan}%~%f %(?.%F{green}.%F{red})❯%f '
fi

# Machine-local overrides (not tracked in git)
[[ -r $HOME/.zshrc.local ]] && source $HOME/.zshrc.local
unfunction _plug
