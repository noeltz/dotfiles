# Cache the shell integration, independently of Starship's prompt configuration.
_nlzos_init_starship() {
    local binary=$commands[starship]
    [[ -n $binary ]] || return 1
    export STARSHIP_CACHE=${STARSHIP_CACHE:-${XDG_CACHE_HOME:-$HOME/.cache}/starship}

    local cache="$_nlz_cache/starship-init-$ZSH_VERSION.zsh"
    local fingerprint header init temp
    local -A stat
    if zmodload zsh/stat && zstat -H stat -- "$binary"; then
        fingerprint="# ${(qqqq)binary} $stat[device] $stat[inode] $stat[size] $stat[mtime] $stat[ctime]"
        if [[ -r $cache ]] && IFS= read -r header < "$cache" && [[ $header == "$fingerprint" ]]; then
            source "$cache"
            return
        fi
    fi

    init=$("$binary" init zsh --print-full-init) && [[ -n $init ]] || return 1
    if [[ -n $fingerprint ]] && temp=$(mktemp "$cache.XXXXXXXX"); then
        if ! print -r -- "$fingerprint"$'\n'"$init" >| "$temp" || ! command mv -f -- "$temp" "$cache"; then
            command rm -f -- "$temp"
        fi
    fi
    eval "$init"
}
_nlzos_init_starship || PROMPT='%~ %# '
unfunction _nlzos_init_starship
