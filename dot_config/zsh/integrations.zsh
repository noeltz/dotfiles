if (( $+commands[fzf] )) && [[ -t 0 && -o zle && -r /usr/share/fzf/shell/key-bindings.zsh ]]; then
    source /usr/share/fzf/shell/key-bindings.zsh
    # Keep the optional fzf directory picker off; use zoxide instead.
    bindkey -M emacs -r '\ec'
fi
(( ! $+commands[zoxide] )) || eval "$(zoxide init zsh)"
(( ! $+commands[direnv] )) || eval "$(direnv hook zsh)"
if (( $+commands[starship] )); then
    _nlz_theme=${XDG_CONFIG_HOME:-$HOME/.config}/nlzos/starship.toml
    if [[ -z ${STARSHIP_CONFIG:-} && -s $_nlz_theme ]]; then
        export STARSHIP_CONFIG=$_nlz_theme
    fi
    unset _nlz_theme
    eval "$(starship init zsh)"
else
    PROMPT='%~ %# '
fi

export EDITOR=${EDITOR:-micro}
if (( $+commands[micro] )); then
    micro() {
        local dir=${MICRO_CONFIG_HOME:-${XDG_CONFIG_HOME:-$HOME/.config}/micro}
        if [[ -s $dir/colorschemes/nlzos-dms.micro ]]; then
            command micro -colorscheme nlzos-dms "$@"
        else
            command micro "$@"
        fi
    }
fi

if (( $+commands[eza] )); then
    alias ll='eza -lah --group-directories-first'
    alias lt='eza --tree --level=2'
fi
alias gs='git status --short --branch'
alias gl='git log --oneline --graph --decorate -20'
