#!/usr/bin/env bash
set -eu

if [[ ${QT_QPA_PLATFORMTHEME:-} != qtengine && ${QT_QPA_PLATFORMTHEME_QT6:-} != qtengine ]]; then
    exit 0
fi

fail() {
    printf 'Warning: QtEngine theme: %s\n' "$*" >&2
    exit 1
}

scheme=${XDG_DATA_HOME:-$HOME/.local/share}/color-schemes/NoctaliaQtEngine.colors
dir=${XDG_CONFIG_HOME:-$HOME/.config}/qtengine
config=$dir/config.json
[[ -f $scheme && -s $scheme ]] || fail "render a nonempty scheme at $scheme before applying it"
command -v jq >/dev/null || fail 'install jq to update config.json'

check_config() {
    if [[ -L $config || ( -e $config && ! -f $config ) ]]; then
        fail "refusing to replace $config; use a regular file, not a symlink or special file"
    fi
}

check_config
mkdir -p -- "$dir" || fail "cannot create $dir"
tmp=$(mktemp -- "$dir/.config.json.XXXXXXXX") || fail "cannot create a temporary file in $dir"
trap 'rm -f -- "$tmp"' EXIT
trap 'exit 1' HUP INT TERM

merge() {
    jq -es --arg scheme "$scheme" '
        if length != 1 then error("expected one JSON document")
        elif (.[0] | type) != "object" then error("expected a JSON object")
        else .[0] |
            if has("theme") and (.theme | type != "object") then
                error("expected theme to be an object")
            else .theme.colorScheme = $scheme
            end
        end
    ' >"$tmp" 2>/dev/null || fail "cannot merge $config; check that it contains one JSON object with an optional theme object"
}

if [[ -f $config ]]; then
    merge <"$config"
    chmod --reference="$config" -- "$tmp" || fail "cannot preserve the mode of $config"
else
    merge <<<'{}'
fi

# Replace even when the pointer is unchanged so QtEngine sees a config update.
check_config
mv -fT -- "$tmp" "$config" || fail "cannot replace $config"
