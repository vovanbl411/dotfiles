if status is-interactive
    set -gx FZF_CTRL_T_OPTS "--preview-window=right,60% --preview 'fzf-preview {}'"
    set -gx FZF_ALT_C_OPTS "--preview-window=right,60% --preview 'lsd --tree --depth 2 --color always -- {}'"

    fzf --fish | source
end
