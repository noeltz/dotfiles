bindkey -e
HISTFILE=${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history
HISTSIZE=50000
SAVEHIST=25000
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS INTERACTIVE_COMMENTS NO_BEEP
setopt SHARE_HISTORY EXTENDED_HISTORY HIST_IGNORE_ALL_DUPS HIST_FIND_NO_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS

if [[ ! -d ${HISTFILE:h} || ! -d $_nlz_cache ]]; then
    (umask 077; mkdir -p -- "${HISTFILE:h}" "$_nlz_cache")
fi
autoload -Uz compinit
# Reuse today's dump without the fpath scan; rebuild daily so the normal
# security and freshness checks still run.
_nlz_dump=$_nlz_cache/zcompdump-$ZSH_VERSION
_nlz_mtime=0
if [[ -s $_nlz_dump ]] && zmodload zsh/stat zsh/datetime 2>/dev/null &&
    _nlz_mtime=$(zstat +mtime -- "$_nlz_dump" 2>/dev/null) &&
    (( EPOCHSECONDS - _nlz_mtime <= 86400 )); then
    compinit -i -C -d "$_nlz_dump"
else
    compinit -i -d "$_nlz_dump" &&
        [[ -s $_nlz_dump && ( ! -s $_nlz_dump.zwc || $_nlz_dump -nt $_nlz_dump.zwc ) ]] && {
            # Publish only a complete dump, even when two shells start together.
            _nlz_compiled=$(mktemp "$_nlz_dump.XXXXXXXX.zwc") &&
                { zcompile "$_nlz_compiled" "$_nlz_dump" &&
                    command mv -f -- "$_nlz_compiled" "$_nlz_dump.zwc" ||
                    command rm -f -- "$_nlz_compiled" }
        }
fi
unset _nlz_dump _nlz_compiled _nlz_mtime
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$_nlz_cache/zcompcache"
zstyle ':completion:*' menu select
zstyle ':fzf-tab:complete:cd:*' fzf-flags --height=30% --layout=reverse --no-preview
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
