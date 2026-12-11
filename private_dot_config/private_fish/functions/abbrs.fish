function abbrs --description 'Browse Fish abbreviations'
    abbr --show | fzf \
        --height=60% \
        --layout=reverse \
        --border \
        --prompt='Abbr> '
end
