#!/usr/bin/env bash
# GTK 4.22+ reparses the user CSS imports when a CSS media preference changes.
set -euo pipefail

schema=org.gnome.desktop.a11y.interface
key=reduced-motion
key_path=/org/gnome/desktop/a11y/interface/reduced-motion
portal=org.freedesktop.portal.Desktop
appearance=org.freedesktop.appearance
config=${XDG_CONFIG_HOME:-$HOME/.config}/gtk-4.0

[[ -n ${XDG_RUNTIME_DIR:-} && -s $config/noctalia.css ]] || exit 0
grep -Fq '@import url("noctalia.css");' "$config/gtk.css" 2>/dev/null || exit 0
for tool in gsettings dconf busctl flock sha256sum; do
    command -v "$tool" >/dev/null || exit 0
done

state=$XDG_RUNTIME_DIR/nlzos-gtk4-live
mkdir -p -- "$state"
exec 9>"$state/lock"
flock -w 2 9
sum=$(sha256sum <"$config/noctalia.css")
[[ ! -f $state/applied || $(<"$state/applied") != "$sum" ]] || exit 0

warn() { printf 'gtk4-live: %s\n' "$*" >&2; }
portal_motion() {
    busctl --user --timeout=250ms call "$portal" /org/freedesktop/portal/desktop \
        org.freedesktop.portal.Settings Read ss "$appearance" "$key"
}
wait_for_motion() {
    local expected=$1 attempt value
    for ((attempt=0; attempt<12; ++attempt)); do
        value=$(portal_motion 2>/dev/null) || return 1
        [[ $value == "v v u $expected" ]] && return 0
        sleep 0.05
    done
    return 1
}

current=$(gsettings get "$schema" "$key" 2>/dev/null) || exit 0
[[ $current == "'no-preference'" ]] || exit 0
wait_for_motion 0 || { warn 'Settings portal does not expose the expected reduced-motion value'; exit 0; }
original=$(dconf read "$key_path")
[[ -z $original || $original == "$current" ]] || exit 0

restore() {
    local current
    current=$(gsettings get "$schema" "$key") || return 1
    [[ $current == "'reduce'" ]] || return 0
    if [[ -z $original ]]; then
        gsettings reset "$schema" "$key"
    else
        gsettings set "$schema" "$key" "$original"
    fi
}
trap 'restore || warn "could not restore reduced-motion preference"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP

gsettings set "$schema" "$key" reduce
if ! wait_for_motion 1; then
    warn 'Settings portal did not acknowledge the reload pulse'
    exit 1
fi
restore
trap - EXIT
wait_for_motion 0 || { warn 'Settings portal did not acknowledge the restored preference'; exit 1; }
printf '%s\n' "$sum" >"$state/applied"
