#!/bin/sh
# Reapply Noctalia theme templates after a dotfiles apply so newly added templates
# and config changes render against the current palette (wallpaper, builtin, or custom).
set -eu

[ "$(uname -s)" = Linux ] || exit 0
command -v noctalia >/dev/null || exit 0

# No-op unless a Noctalia instance is running.
noctalia msg color-scheme-get >/dev/null 2>&1 || exit 0
noctalia msg config-reload >/dev/null 2>&1 || exit 0
if ! noctalia msg templates-apply >/dev/null 2>&1; then
    echo 'noctalia: theme templates could not be reapplied' >&2
    exit 0
fi
echo 'noctalia: theme templates reapplied' >&2
