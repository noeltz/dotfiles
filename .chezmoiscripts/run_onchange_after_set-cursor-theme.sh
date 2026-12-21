#!/bin/sh
# Put Breeze Dark everywhere the cursor theme is read at runtime: the
# gsettings key libadwaita and the settings portal use, the gtk-cursor-theme
# keys in the existing GTK settings files, and the flatpak sandbox, which sees
# neither /usr/share/icons nor the session environment.
#
# Not covered here, because each is fixed per session or lives in the source:
# the compositor cursor (niri conf.d/miscellaneous.kdl), the environment
# (environment.d/60-nlzos.conf) and ~/.icons/default/index.theme.
set -eu

theme=breeze_cursors
size=24

[ "$(uname -s)" = Linux ] || exit 0

if command -v gsettings >/dev/null 2>&1 &&
    gsettings list-schemas 2>/dev/null | grep -qx org.gnome.desktop.interface; then
    for key in cursor-theme cursor-size; do
        if ! gsettings list-keys org.gnome.desktop.interface 2>/dev/null | grep -qx "$key"; then
            continue
        fi
        case $key in
            cursor-theme) want=$theme ;;
            cursor-size) want=$size ;;
        esac
        current=$(gsettings get org.gnome.desktop.interface "$key" 2>/dev/null || true)
        if [ "$current" != "'$want'" ] && [ "$current" != "$want" ]; then
            gsettings set org.gnome.desktop.interface "$key" "'$want'" 2>/dev/null ||
                printf 'cursor: cannot set %s\n' "$key" >&2
        fi
    done
fi

# Only the two cursor keys are touched: the rest of these files carries the
# desktop's own choices, and no other file in this repo owns them.
set_ini() {
    file=$1 key=$2 value=$3
    [ -f "$file" ] || return 0
    if grep -qx "$key=$value" "$file"; then
        return 0
    fi
    if grep -q "^$key=" "$file"; then
        sed -i "s|^$key=.*|$key=$value|" "$file"
    else
        case $(tail -c 1 "$file" | od -An -c | tr -d ' ') in
            '\n') ;;
            *) printf '\n' >>"$file" ;;
        esac
        printf '%s=%s\n' "$key" "$value" >>"$file"
    fi
}

config=${XDG_CONFIG_HOME:-$HOME/.config}
for version in 3.0 4.0; do
    set_ini "$config/gtk-$version/settings.ini" gtk-cursor-theme-name "$theme"
    set_ini "$config/gtk-$version/settings.ini" gtk-cursor-theme-size "$size"
done

# The sandbox mounts neither /usr/share/icons nor the session environment, so a
# flatpak app would fall back to Adwaita without both of these.
if command -v flatpak >/dev/null 2>&1; then
    flatpak override --user \
        --env=XCURSOR_THEME="$theme" \
        --env=XCURSOR_SIZE="$size" \
        --filesystem=/usr/share/icons:ro
fi
