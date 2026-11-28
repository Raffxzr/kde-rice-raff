# FASTFETCH
command -v fastfetch >/dev/null && fastfetch

# POWERLEVEL10K INSTANT PROMPT

# Suppress instant-prompt warning
typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# OH MY ZSH + POWERLEVEL10K
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(
    git
    z
    colored-man-pages
    zsh-autosuggestions
    zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"


# ENVIRONMENT
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

export EDITOR=nvim
export VISUAL=nvim
export TERMINAL=kitty

export PATH="$HOME/.local/bin:$PATH"


# HISTORY
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

setopt append_history
setopt share_history
setopt hist_ignore_dups
setopt hist_ignore_all_dups
setopt hist_reduce_blanks
setopt hist_verify
setopt auto_cd
setopt auto_pushd
setopt pushd_ignore_dups
setopt interactive_comments


# COMPLETION
autoload -Uz compinit
compinit

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list \
    'm:{a-z}={A-Za-z}' \
    'r:|=*' \
    'l:|=*'

# Wallpaper palette:
# Obsidian / Moonlight Silver / Crimson
zstyle ':completion:*' list-colors \
    'di=1;38;2;239;68;84' \
    'ln=38;2;143;166;194' \
    'fi=38;2;228;228;231' \
    'ex=38;2;200;30;48' \
    'pi=38;2;161;161;170' \
    'so=38;2;201;107;133'

# AUTOSUGGESTIONS
ZSH_AUTOSUGGEST_STRATEGY=(
    history
    completion
)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#52525b'

# SYNTAX HIGHLIGHTING
# Crimson Moon
typeset -A ZSH_HIGHLIGHT_STYLES

# Commands
ZSH_HIGHLIGHT_STYLES[command]='fg=#ef4454,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#f4f4f6,bold'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#f43f5e,bold'
ZSH_HIGHLIGHT_STYLES[function]='fg=#e4e4e7,bold'

# Precommands (sudo / doas / command / env)
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#c81e30,bold'

# Paths
ZSH_HIGHLIGHT_STYLES[path]='fg=#c4c4cc'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#f43f5e'

# Arguments
ZSH_HIGHLIGHT_STYLES[default]='fg=#e4e4e7'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#a1a1aa'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#a1a1aa'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument-unclosed]='fg=#ff2e4c,bold'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument-unclosed]='fg=#ff2e4c,bold'

# Operators / redirections
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#ef4454'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#71717a'
ZSH_HIGHLIGHT_STYLES[process-substitution]='fg=#c96b85'

# Comments
ZSH_HIGHLIGHT_STYLES[comment]='fg=#52525b'

# Errors
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#ff2e4c,bold'

# Reserved words & assignments
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#c81e30,bold'
ZSH_HIGHLIGHT_STYLES[assign]='fg=#c4c4cc'


# KEYBINDINGS
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward
bindkey '^H' backward-kill-word


# ALIASES
# eza
alias ls='eza --icons --group-directories-first'
alias ll='eza -lah --icons --group-directories-first'
alias la='eza -a --icons'
alias lt='eza --tree --icons --level=2'
# bat
alias cat='bat --theme=ansi'
# Fastfetch
alias ff='fastfetch'

# Shell
alias reload='exec zsh'

# Config
alias kittyconfig='$EDITOR ~/.config/kitty/kitty.conf'
alias zshconfig='$EDITOR ~/.zshrc'
alias p10kconfig='$EDITOR ~/.p10k.zsh'

# Install/Uninstall/Update
alias install='sudo pacman -S'
alias uninstall='sudo pacman -Rns'
alias update='sudo pacman -Syu;yay;paru'

# Minecraft
#sudo /mnt/Data/OS/Tweaking/mc_overclock.sh'

# POWERLEVEL10K CONFIGURATION
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh


# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
