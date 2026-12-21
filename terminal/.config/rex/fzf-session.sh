#!/usr/bin/env bash
set -Eeuo pipefail

# Keep errors visible in the floating terminal until the user dismisses them.
trap 'if [[ -t 0 ]]; then read -r -p "Press Enter to close. " || true; fi' ERR

roots=()
for dir in "$HOME" "$HOME/Code" "$HOME/Werk" "$HOME/Projects"; do
	if [[ -d "$dir" ]]; then roots+=("$dir"); fi
done

selected=$(find "${roots[@]}" -mindepth 1 -maxdepth 1 -type d -print0 |
	fzf --no-tmux --no-height --read0 --prompt='Project> ') || {
	status=$?
	case $status in
	1 | 130) exit 0 ;;
	*) exit "$status" ;;
	esac
}

name=${selected##*/}
name=${name//./_}
id=$(rex ls --json | jq -r --arg name "$name" '
    [.sessions[]? | select(.label == $name) | .session_id]
    | if length > 1 then error("Multiple Rex sessions named " + $name) else .[0] // empty end
')

if [[ -z "$id" ]]; then
	id=$(jq -n --arg name "$name" --arg cwd "$selected" '
        {label: $name, initial_windows: [range(1; 5) | {
            layout: {block: {flavor: "com.superlogical.terminal.shell", options: {cwd: $cwd}}}
        }]}
    ' | rex api call session.create - | jq -er '.session_id')
fi

# Open the link on this desktop instead of asking the server to switch clients.
link=$(rex whoami --json | jq -er --arg id "$id" '
    "rex://session?host=\(.endpoint | @uri)&session=\($id | @uri)"
')
rex-rune "$link"
