[[ -o zle && -t 0 ]] && (( $+commands[fzf] )) || return

_nlzos_pick_paths() {
    local kind=$1
    shift
    local finder=${commands[fd]:-${commands[fdfind]}}
    {
        if [[ -n $finder ]]; then
            "$finder" --type "$kind" --print0 ''
        else
            command find . -mindepth 1 -name '.*' -prune -o -type "$kind" -print0
        fi
    } | command fzf --read0 --print0 --height=40% --layout=reverse --no-preview "$@"
}

_nlzos_pick_files() {
    local entries entry
    if entries=$(_nlzos_pick_paths f --multi --prompt='Files> '); then
        for entry in "${(@0)entries}"; do
            [[ -n $entry ]] || continue
            entry="./${entry#./}"
            LBUFFER+="${(q)entry} "
        done
    fi
    zle reset-prompt
}

_nlzos_pick_directory() {
    local entry
    if entry=$(_nlzos_pick_paths d --no-multi --prompt='Folders> '); then
        builtin cd -- "${entry%$'\0'}"
    fi
    zle reset-prompt
}

zle -N _nlzos_pick_files
zle -N _nlzos_pick_directory
bindkey -M emacs '^T' _nlzos_pick_files
bindkey -M emacs '\ec' _nlzos_pick_directory
