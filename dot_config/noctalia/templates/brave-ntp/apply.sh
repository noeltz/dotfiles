#!/usr/bin/env bash
# Merge the rendered Noctalia NTP preferences into Brave Origin. Brave keeps
# preferences in memory, so apply only while it is stopped; when it is running,
# defer the write until it exits.
set -euo pipefail

snippet=${XDG_DATA_HOME:-$HOME/.local/share}/nlzos/brave-ntp-prefs.json
brave_user_data=${XDG_CONFIG_HOME:-$HOME/.config}/BraveSoftware/Brave-Origin
prefs=$brave_user_data/Default/Preferences
backup_dir=${XDG_DATA_HOME:-$HOME/.local/share}/noctalia/brave-ntp/backups
state_dir=${XDG_STATE_HOME:-$HOME/.local/state}/noctalia/brave-ntp
log=$state_dir/apply.log

brave_is_running() {
    local lock=$brave_user_data/SingletonLock target pid cmdline
    if [[ -L $lock ]]; then
        target=$(readlink -- "$lock" 2>/dev/null) || target=
        pid=${target##*-}
        if [[ -n $pid ]] && kill -0 "$pid" 2>/dev/null; then
            cmdline=$(tr '\0' ' ' <"/proc/$pid/cmdline" 2>/dev/null || true)
            [[ $cmdline == *brave-origin* ]] && return 0
        fi
    fi
    pgrep -u "$(id -u)" -f '/brave-origin/brave(-origin)?( |$)' >/dev/null 2>&1
}

apply_prefs() {
    [[ -r $snippet ]] || return 0
    [[ -f $prefs && ! -L $prefs ]] || return 0
    command -v jq >/dev/null || return 0
    jq -e 'type == "object"' "$snippet" >/dev/null 2>&1 || return 0

    mkdir -p -- "$backup_dir"
    [[ -e $backup_dir/Preferences.original ]] ||
        cp -a -- "$prefs" "$backup_dir/Preferences.original"

    local tmp
    tmp=$(mktemp -- "$prefs.XXXXXXXX") || return 0
    if jq -s '.[0] * .[1]' "$prefs" "$snippet" >"$tmp"; then
        chmod --reference="$prefs" -- "$tmp"
        mv -fT -- "$tmp" "$prefs"
        rm -f -- "$tmp"
        echo 'brave-ntp: updated new-tab background and widgets' >&2
    else
        rm -f -- "$tmp"
        echo 'brave-ntp: could not merge preferences; leaving them unchanged' >&2
    fi
}

schedule_apply() {
    local runtime=${XDG_RUNTIME_DIR:-/tmp}
    local lock=$runtime/brave-ntp-apply.$UID.lock
    if ! command -v flock >/dev/null 2>&1; then
        echo 'brave-ntp: flock missing; quit Brave Origin and re-apply the theme' >&2
        return 0
    fi
    mkdir -p -- "$state_dir"
    (
        exec 9>"$lock"
        flock -n 9 || exit 0
        printf '%s waiting for Brave Origin to exit\n' "$(date '+%Y-%m-%dT%H:%M:%S%z')" >>"$log"
        while brave_is_running; do
            sleep 1
        done
        apply_prefs >>"$log" 2>&1
    ) >/dev/null 2>&1 &
}

if brave_is_running; then
    echo 'brave-ntp: Brave Origin is running; applying after it exits' >&2
    schedule_apply
    exit 0
fi

apply_prefs
