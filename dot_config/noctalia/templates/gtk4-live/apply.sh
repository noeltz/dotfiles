#!/usr/bin/env bash
# GTK 4.22+ reparses the user CSS imports when a CSS media preference changes.
set -euo pipefail

schema=org.gnome.desktop.a11y.interface
key=reduced-motion
key_path=/org/gnome/desktop/a11y/interface/reduced-motion
portal=org.freedesktop.portal.Desktop
appearance=org.freedesktop.appearance
config=${XDG_CONFIG_HOME:-$HOME/.config}/gtk-4.0
import='@import url("noctalia.css");'

[[ -n ${XDG_RUNTIME_DIR:-} && -s $config/noctalia.css ]] || exit 0
grep -Fq "$import" "$config/gtk.css" 2>/dev/null || exit 0
for tool in flock sha256sum; do
    command -v "$tool" >/dev/null || exit 0
done

state=$XDG_RUNTIME_DIR/nlzos-gtk4-live
mkdir -p -- "$state"
exec 9>"$state/lock"
flock -w 2 9

warn() { printf 'gtk4-live: %s\n' "$*" >&2; }

mirror_css() {
    local destination=$1 tmp
    tmp=$(mktemp "$destination.XXXXXXXX") || return 1
    if ! cp -- "$2" "$tmp" || ! mv -fT -- "$tmp" "$destination"; then
        rm -f -- "$tmp"
        return 1
    fi
    rm -f -- "$state/applied"
}

mirror_flatpak() {
    local dir=$HOME/.var/app/$1/config/gtk-4.0 file name
    [[ ! -L $dir ]] || return 1
    for name in gtk.css noctalia.css noctalia-extensions.css; do
        file=$dir/$name
        [[ ! -L $file && ( ! -e $file || -f $file ) ]] || return 1
    done
    [[ ! -e $dir/gtk.css || $(<"$dir/gtk.css") == "$import" ]] || return 1
    mkdir -p -- "$dir" || return 1
    for name in noctalia-extensions.css noctalia.css; do
        cmp -s -- "$config/$name" "$dir/$name" || mirror_css "$dir/$name" "$config/$name" || return 1
    done
    if [[ ! -e $dir/gtk.css ]]; then
        mirror_css "$dir/gtk.css" <(printf '%s\n' "$import") || return 1
    fi
}

# Populate all eligible sandboxes before telling GTK to reparse the palette.
if command -v flatpak >/dev/null && [[ -r $config/noctalia-extensions.css ]]; then
    while IFS= read -r app; do
        [[ $app =~ ^[A-Za-z0-9_-]+(\.[A-Za-z0-9_-]+){2,}$ ]] || continue
        flatpak info -- "$app" >/dev/null 2>&1 || continue
        mirror_flatpak "$app" || warn "could not mirror GTK CSS for $app; check for existing custom CSS"
    done < "${BASH_SOURCE[0]%/*}/flatpaks"
fi

sum=$(sha256sum <"$config/noctalia.css")
if [[ -r $config/noctalia-extensions.css ]]; then
    sum+=$(sha256sum <"$config/noctalia-extensions.css")
fi
[[ ! -f $state/applied || $(<"$state/applied") != "$sum" ]] || exit 0

for tool in gsettings dconf busctl; do
    command -v "$tool" >/dev/null || exit 0
done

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

# The setting is borrowed, so the value in effect before the pulse is kept on
# disk: the hook can be killed outright between request and restore, and
# re-reading dconf next run would then adopt the borrowed value as the user's.
original_file=$state/original
if [[ -e $original_file ]]; then
    saved=$(<"$original_file")
    if [[ -z $saved || $saved == unset ]]; then
        gsettings reset "$schema" "$key"
    else
        gsettings set "$schema" "$key" "$saved"
    fi || { warn 'could not restore reduced-motion from an interrupted run'; exit 0; }
    rm -f -- "$original_file"
    warn 'a previous run was interrupted; restored the reduced-motion preference'
fi

current=$(gsettings get "$schema" "$key" 2>/dev/null) || exit 0
[[ $current == "'no-preference'" ]] || exit 0
wait_for_motion 0 || { warn 'Settings portal does not expose the expected reduced-motion value'; exit 0; }
original=$(dconf read "$key_path")
[[ -z $original || $original == "$current" ]] || exit 0

restore() {
    local current
    current=$(gsettings get "$schema" "$key") || return 1
    if [[ $current == "'reduce'" ]]; then
        if [[ -z $original ]]; then
            gsettings reset "$schema" "$key"
        else
            gsettings set "$schema" "$key" "$original"
        fi || return 1
    fi
    rm -f -- "$original_file"
}
trap 'restore || warn "could not restore reduced-motion preference"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP

# No dconf entry means "unset", which an empty line could not express.
printf '%s\n' "${original:-unset}" >"$state/original"
gsettings set "$schema" "$key" reduce
if ! wait_for_motion 1; then
    warn 'Settings portal did not acknowledge the reload pulse'
    exit 1
fi
restore
trap - EXIT
wait_for_motion 0 || { warn 'Settings portal did not acknowledge the restored preference'; exit 1; }
printf '%s\n' "$sum" >"$state/applied"
