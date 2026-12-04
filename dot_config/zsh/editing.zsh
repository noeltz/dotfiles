bindkey -e
HISTFILE=${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history
HISTSIZE=50000
SAVEHIST=25000
setopt AUTO_CD INTERACTIVE_COMMENTS NO_BEEP
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_FIND_NO_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

if [[ ! -d ${HISTFILE:h} || ! -d $_nlz_cache ]]; then
    (umask 077; mkdir -p -- "${HISTFILE:h}" "$_nlz_cache")
fi
autoload -Uz compinit
# Keep compinit's normal security checks enabled even when reusing its dump.
_nlz_dump=$_nlz_cache/zcompdump-$ZSH_VERSION
if compinit -i -d "$_nlz_dump" && [[ -s $_nlz_dump && ( ! -s $_nlz_dump.zwc || $_nlz_dump -nt $_nlz_dump.zwc ) ]]; then
    # Publish only a complete dump, even when two shells start together.
    _nlz_compiled=$(mktemp "$_nlz_dump.XXXXXXXX.zwc") &&
        { zcompile "$_nlz_compiled" "$_nlz_dump" &&
            command mv -f -- "$_nlz_compiled" "$_nlz_dump.zwc" ||
            command rm -f -- "$_nlz_compiled" }
fi
unset _nlz_dump _nlz_compiled
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$_nlz_cache/zcompcache"
zstyle ':completion:*' menu select
zstyle ':fzf-tab:complete:cd:*' fzf-flags --height=30% --layout=reverse --no-preview
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
