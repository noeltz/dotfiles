#!/bin/sh
# Always run: the trigger is external state, Nerdwand Mono becoming available to
# fontconfig, which no managed file describes, and the body is a cheap no-op when
# nothing needs changing.
set -eu

[ "$(uname -s)" = Linux ] || exit 0
family='Nerdwand Mono'
config=${XDG_CONFIG_HOME:-$HOME/.config}
command -v fc-list >/dev/null || exit 0
faces=$(fc-list "$family" --format '%{family}') || exit 0
[ -n "$faces" ] ||
    { echo 'Desktop fonts: skipped (Nerdwand Mono not installed)' >&2; exit 0; }

gtk_ready() {
    for tool in gsettings gdbus awk sed mktemp; do
        command -v "$tool" >/dev/null || return 1
    done
    gsettings list-keys "$schema" >/dev/null 2>&1 || return 1
    if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
        bus=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/bus
        [ -S "$bus" ] || return 1
        export DBUS_SESSION_BUS_ADDRESS="unix:path=$bus"
    fi
    gdbus call --address "$DBUS_SESSION_BUS_ADDRESS" --timeout 2 \
        --dest org.freedesktop.DBus --object-path /org/freedesktop/DBus \
        --method org.freedesktop.DBus.GetId >/dev/null 2>&1
}

qtengine_available() {
    # QtEngine can be installed as a platform plugin without a CLI.
    for plugin in /usr/lib*/qt[56]/plugins/platformthemes/libqt[56]engine-plugin.so \
        /usr/lib/*/qt[56]/plugins/platformthemes/libqt[56]engine-plugin.so \
        /usr/local/lib*/qt[56]/plugins/platformthemes/libqt[56]engine-plugin.so; do
        [ ! -f "$plugin" ] || return 0
    done
    paths=${QT_PLUGIN_PATH:-}
    while [ -n "$paths" ]; do
        path=${paths%%:*}
        if [ -n "$path" ] && { [ -f "$path/platformthemes/libqt5engine-plugin.so" ] ||
            [ -f "$path/platformthemes/libqt6engine-plugin.so" ]; }; then
            return 0
        fi
        [ "$path" != "$paths" ] || break
        paths=${paths#*:}
    done
    return 1
}

set_gtk_fonts() {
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
}

applied=
schema=org.gnome.desktop.interface
if gtk_ready; then
    set_gtk_fonts
    applied=1
fi

if command -v jq >/dev/null && command -v mktemp >/dev/null && qtengine_available; then
    file=$config/qtengine/config.json
    mkdir -p -- "${file%/*}"
    tmp=$(mktemp "${file}.XXXXXXXX")
    trap 'rm -f -- "$tmp"' EXIT
    if [ -e "$file" ] || [ -L "$file" ]; then input=$file; else input=/dev/null; fi
    jq -es --arg family "$family" --arg input "$input" '
        (if $input == "/dev/null" then {}
         elif length == 1 and (.[0] | type == "object") then .[0]
         else error("expected one QtEngine configuration object") end)
        | .theme.font.family = $family | .theme.fontFixed.family = $family
    ' "$input" > "$tmp"
    cat -- "$tmp" > "$file"
    applied=1
fi

if [ -n "$applied" ]; then
    echo 'Desktop fonts: applied Nerdwand Mono settings' >&2
else
    echo 'Desktop fonts: nothing to do' >&2
fi
