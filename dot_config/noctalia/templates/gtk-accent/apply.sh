#!/usr/bin/env bash
# Push the palette's primary colour into the accent libadwaita apps use.
#
# libadwaita ignores the accent defined in our gtk-4.0 CSS: it reads the
# settings portal, which maps org.gnome.desktop.interface accent-color to one of
# nine fixed colours (libadwaita 1.10 Adwaita stylesheet). The palette colour can
# therefore only be approximated by the nearest named accent. GTK3 and plain
# GTK4 apps are unaffected; Noctalia's builtin gtk3/gtk4 templates give them the
# exact palette.
set -euo pipefail

palette=${XDG_DATA_HOME:-$HOME/.local/share}/nlzos/gtk-accent

[[ -r $palette ]] || exit 0

hex=$(head -c 7 -- "$palette")
[[ $hex =~ ^#[0-9a-fA-F]{6}$ ]] || exit 0

command -v gsettings >/dev/null || exit 0
if ! gsettings list-schemas 2>/dev/null | grep -qx org.gnome.desktop.interface; then
    exit 0
fi
if ! gsettings list-keys org.gnome.desktop.interface 2>/dev/null | grep -qx accent-color; then
    exit 0
fi

r=$((16#${hex:1:2}))
g=$((16#${hex:3:2}))
b=$((16#${hex:5:2}))

max=$r; ((g > max)) && max=$g; ((b > max)) && max=$b
min=$r; ((g < min)) && min=$g; ((b < min)) && min=$b
delta=$((max - min))

# Named accents from libadwaita's stylesheet, as hues in hundredths of a degree.
names=(blue teal green yellow orange red pink purple)
hues=(21300 18900 13100 4100 2300 35300 33100 28500)

if [[ $max -eq 0 ]] || ((delta * 100 / max < 8)); then
    name=slate
else
    if [[ $max -eq $r ]]; then
        hue=$(( (g - b) * 6000 / delta ))
    elif [[ $max -eq $g ]]; then
        hue=$(( (b - r) * 6000 / delta + 12000 ))
    else
        hue=$(( (r - g) * 6000 / delta + 24000 ))
    fi
    ((hue < 0)) && hue=$((hue + 36000))
    ((hue >= 36000)) && hue=$((hue - 36000))

    name=${names[0]}
    best=36000
    for i in "${!names[@]}"; do
        d=$((hue - hues[i]))
        ((d < 0)) && d=$(( -d ))
        ((d > 18000)) && d=$((36000 - d))
        if ((d < best)); then
            best=$d
            name=${names[i]}
        fi
    done
fi

current=$(gsettings get org.gnome.desktop.interface accent-color 2>/dev/null || true)
current=${current//\'/}
[[ $current == "$name" ]] && exit 0

gsettings set org.gnome.desktop.interface accent-color "$name" \
    || { printf 'Warning: gtk-accent: cannot set accent-color %s\n' "$name" >&2; exit 1; }
printf 'gtk-accent: accent-color %s -> %s\n' "${current:-unset}" "$name" >&2