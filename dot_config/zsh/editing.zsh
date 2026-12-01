bindkey -e
HISTFILE=${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history
HISTSIZE=50000
SAVEHIST=25000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

_nlz_cache=${XDG_CACHE_HOME:-$HOME/.cache}/nlzos-zsh
(umask 077; mkdir -p -- "${HISTFILE:h}" "$_nlz_cache")
autoload -Uz compinit
# Keep compinit's normal security checks enabled even when reusing its dump.
compinit -i -d "$_nlz_cache/zcompdump-$ZSH_VERSION"
unset _nlz_cache
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
