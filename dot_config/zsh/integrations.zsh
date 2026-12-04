if (( $+commands[fzf] )) && [[ -t 0 && -o zle && -r /usr/share/fzf/shell/key-bindings.zsh ]]; then
    source /usr/share/fzf/shell/key-bindings.zsh
    # Keep the optional fzf directory picker off; use zoxide instead.
    bindkey -M emacs -r '\ec'
fi
(( ! $+commands[zoxide] )) || eval "$(zoxide init zsh)"
(( ! $+commands[direnv] )) || eval "$(direnv hook zsh)"
if (( $+commands[starship] )); then
    eval "$(starship init zsh)"
else
    PROMPT='%~ %# '
fi

export EDITOR=${EDITOR:-micro}

if (( $+commands[eza] )); then
    alias ll='eza -lah --group-directories-first'
    alias lt='eza --tree --level=2'
fi
alias gs='git status --short --branch'
alias gl='git log --oneline --graph --decorate -20'
