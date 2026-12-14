#!/usr/bin/env bash
# Write the rendered palette color into every Chromium-family policy file the
# installer prepared, then ask running browsers to reload their policy.
set -eu

json=${XDG_DATA_HOME:-$HOME/.local/share}/color-schemes/chromium.json
[[ -r $json ]] || exit 0
command -v jq >/dev/null || exit 0

color=$(jq -r '.BrowserThemeColor // empty' "$json" 2>/dev/null) || exit 0
[[ $color =~ ^#[0-9a-fA-F]{6}$ ]] || exit 0

for file in \
    /etc/chromium/policies/managed/color.json \
    /etc/opt/chrome/policies/managed/color.json \
    /etc/brave/policies/managed/color.json
do
    [[ -w $file ]] || continue
    printf '{"BrowserThemeColor": "%s"}\n' "$color" >"$file"
done

# Update the extension policy before requesting the same browser policy refresh.
ntp=/etc/brave/policies/managed/nlzos-newtab-color.json
surface=$(jq -r '.NewTabSurfaceColor // empty' "$json")
if [[ -w $ntp && $surface =~ ^#[0-9a-fA-F]{6}$ ]]; then
    if next=$(jq -ce --arg color "$surface" '
        .["3rdparty"].extensions |= (
            select(type == "object" and length == 1)
            | with_entries(select(.key | test("^[a-p]{32}$")) | .value.SurfaceColor = $color)
            | select(length == 1)
        )' "$ntp"); then
        [[ $(<"$ntp") == "$next" ]] || printf '%s\n' "$next" >"$ntp"
    else
        printf 'chromium-colors: invalid new-tab policy structure: %s\n' "$ntp" >&2
    fi
fi

for launcher in chromium google-chrome-stable brave brave-origin; do
    command -v "$launcher" >/dev/null 2>&1 || continue
    timeout 5 "$launcher" --refresh-platform-policy --no-startup-window >/dev/null 2>&1 &
done
wait || true