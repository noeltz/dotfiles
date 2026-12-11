#!/usr/bin/env bash
# Merge the rendered Noctalia NTP preferences into Brave Origin. Brave keeps
# preferences in memory, so write only while it is stopped.
set -euo pipefail

snippet=${XDG_DATA_HOME:-$HOME/.local/share}/nlzos/brave-ntp-prefs.json
prefs=${XDG_CONFIG_HOME:-$HOME/.config}/BraveSoftware/Brave-Origin/Default/Preferences
backup_dir=${XDG_DATA_HOME:-$HOME/.local/share}/noctalia/brave-ntp/backups

[[ -r $snippet ]] || exit 0
[[ -f $prefs && ! -L $prefs ]] || exit 0
command -v jq >/dev/null || exit 0
jq -e 'type == "object"' "$snippet" >/dev/null 2>&1 || exit 0

if pgrep -u "$(id -u)" -x brave-origin >/dev/null 2>&1; then
    echo 'brave-ntp: Brave Origin is running; quit it and re-apply the theme to update the new tab' >&2
    exit 0
fi

mkdir -p -- "$backup_dir"
[[ -e $backup_dir/Preferences.original ]] ||
    cp -a -- "$prefs" "$backup_dir/Preferences.original"

tmp=$(mktemp -- "$prefs.XXXXXXXX") || exit 0
trap 'rm -f -- "$tmp"' EXIT
if jq -s '.[0] * .[1]' "$prefs" "$snippet" >"$tmp"; then
    chmod --reference="$prefs" -- "$tmp"
    mv -fT -- "$tmp" "$prefs"
    trap - EXIT
    echo 'brave-ntp: updated new-tab background and widgets' >&2
else
    echo 'brave-ntp: could not merge preferences; leaving them unchanged' >&2
fi
