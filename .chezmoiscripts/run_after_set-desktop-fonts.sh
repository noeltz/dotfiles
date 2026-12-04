#!/bin/sh
set -eu

family='Nerdwand Mono'
config=${XDG_CONFIG_HOME:-$HOME/.config}
bus=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/bus
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
    if [ -S "$bus" ]; then
        export DBUS_SESSION_BUS_ADDRESS="unix:path=$bus"
    else
        exec dbus-run-session -- sh "$0"
    fi
fi

schema=org.gnome.desktop.interface
for key in font-name monospace-font-name document-font-name; do
    current=$(gsettings get "$schema" "$key")
    size=$(printf '%s\n' "$current" | sed -nE "s/.* ([0-9]+(\.[0-9]+)?)'$/\1/p")
    value="'$family ${size:-11}'"
    [ "$current" = "$value" ] || gsettings set "$schema" "$key" "$value"
    [ "$(gsettings get "$schema" "$key")" = "$value" ] || {
        echo "Could not persist GSettings key $key" >&2
        exit 1
    }
done

for toolkit in gtk-3.0 gtk-4.0; do
    file=$config/$toolkit/settings.ini
    mkdir -p -- "${file%/*}"
    [ -f "$file" ] || printf '[Settings]\n' > "$file"
    tmp=$(mktemp "${file}.XXXXXXXX")
    trap 'rm -f -- "$tmp"' EXIT
    awk -v family="$family" '
        function default_font() { print "gtk-font-name=" family " 11"; written=1 }
        /^[[:space:]]*\[/ {
            if (settings && !written) default_font()
            settings = ($0 ~ /^[[:space:]]*\[Settings\][[:space:]]*$/)
            if (settings) found=1
        }
        settings && /^[[:space:]]*gtk-font-name[[:space:]]*=/ {
            size = "11"
            if (match($0, /[[:space:]][0-9]+(\.[0-9]+)?[[:space:]]*$/)) {
                size = substr($0, RSTART, RLENGTH)
                gsub(/[[:space:]]/, "", size)
            }
            if (!written) print "gtk-font-name=" family " " size
            written=1
            next
        }
        { print }
        END {
            if (!found) print "[Settings]"
            if (!written) default_font()
        }
    ' "$file" > "$tmp"
    cat -- "$tmp" > "$file"
    rm -f -- "$tmp"
    trap - EXIT
done

file=$config/qtengine/config.json
mkdir -p -- "${file%/*}"
tmp=$(mktemp "${file}.XXXXXXXX")
trap 'rm -f -- "$tmp"' EXIT
if [ -f "$file" ]; then input=$file; else input=/dev/null; fi
jq -s --arg family "$family" '
    (.[0] // {}) | .theme.font.family = $family | .theme.fontFixed.family = $family
' "$input" > "$tmp"
cat -- "$tmp" > "$file"