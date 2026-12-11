#!/bin/sh
# Show hidden files in KDE file dialogs (KWrite, Dolphin, XDG portal).
set -eu

[ "$(uname -s)" = Linux ] || exit 0
for tool in kwriteconfig6 kreadconfig6; do
    command -v "$tool" >/dev/null 2>&1 || exit 0
done

current=$(kreadconfig6 --file kdeglobals --group 'KFileDialog Settings' \
    --key 'Show hidden files' 2>/dev/null || true)
if [ "$current" = true ]; then
    exit 0
fi

kwriteconfig6 --file kdeglobals --group 'KFileDialog Settings' \
    --key 'Show hidden files' --type bool true
echo 'kde: file dialogs show hidden files' >&2
