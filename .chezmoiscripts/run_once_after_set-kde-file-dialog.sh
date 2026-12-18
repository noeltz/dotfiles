#!/bin/sh
# Show hidden files in KDE file dialogs (KWrite, Dolphin, XDG portal) and
# delegate QtEngine dialogs to the KDE platform theme, which reads this setting.
set -eu

[ "$(uname -s)" = Linux ] || exit 0
for tool in kwriteconfig6 kreadconfig6; do
    command -v "$tool" >/dev/null 2>&1 || exit 0
done

current=$(kreadconfig6 --file kdeglobals --group 'KFileDialog Settings' \
    --key 'Show hidden files' 2>/dev/null || true)
if [ "$current" != true ]; then
    kwriteconfig6 --file kdeglobals --group 'KFileDialog Settings' \
        --key 'Show hidden files' --type bool true
    echo 'kde: file dialogs show hidden files' >&2
fi

# QtEngine has no native file dialog, so Qt apps fall back to QFileDialog,
# which ignores kdeglobals. Loading the KDE platform theme for dialogs uses
# KFileWidget and therefore the setting above.
config=${QTENGINE_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/qtengine/config.json}
if [ -L "$config" ] || { [ -e "$config" ] && [ ! -f "$config" ]; }; then
    echo 'qtengine: refusing to replace non-regular config.json' >&2
    exit 0
fi
command -v jq >/dev/null 2>&1 ||
    { echo 'qtengine: jq missing; KDE file dialogs not enabled' >&2; exit 0; }

if [ ! -e "$config" ]; then
    mkdir -p -- "$(dirname -- "$config")"
    printf '%s\n' '{"misc":{"dialogTheme":"kde"}}' >"$config"
    echo 'qtengine: file dialogs use the KDE platform theme' >&2
    exit 0
fi

dialog_theme=$(jq -r '.misc.dialogTheme // empty' "$config" 2>/dev/null || true)
if [ "$dialog_theme" = kde ]; then
    exit 0
fi

tmp=$(mktemp -- "$config.XXXXXXXX") || exit 0
trap 'rm -f -- "$tmp"' EXIT
if jq '.misc = (.misc // {}) | .misc.dialogTheme = "kde"' "$config" >"$tmp"; then
    chmod --reference="$config" -- "$tmp"
    mv -fT -- "$tmp" "$config"
    trap - EXIT
    echo 'qtengine: file dialogs use the KDE platform theme' >&2
else
    echo 'qtengine: could not update config.json; leaving it unchanged' >&2
fi