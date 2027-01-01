#!/usr/bin/env bash

dirs=()
for d in ~ ~/Code ~/Werk ~/Projects; do
    [[ -d "$d" ]] && dirs+=("$d")
done

(( ${#dirs[@]} > 0 )) || exit 0

selected=$(find "${dirs[@]}" -mindepth 1 -maxdepth 1 -type d | fzf --popup) || exit 0

selected_name=$(basename "$selected" | tr . _)

if ! tmux has-session -t="$selected_name" 2> /dev/null; then
    tmuxl -d "$selected" --session-name "$selected_name"
fi

tmux switch-client -t "$selected_name"
