#!/bin/sh
# Reapply Noctalia theme templates after a dotfiles apply so newly added templates
# and config changes render against the current palette (wallpaper, builtin, or custom).
set -eu

[ "$(uname -s)" = Linux ] || exit 0
command -v noctalia >/dev/null || exit 0

# `sudo -H -u` strips WAYLAND_DISPLAY/XDG_RUNTIME_DIR, which noctalia msg needs to
# reach the running instance; recover them from the process environment.
pid=$(pgrep -x noctalia 2>/dev/null | head -n1)
if [ -z "$pid" ]; then
    echo 'noctalia: not running, theme reapply skipped' >&2
    exit 0
fi
if [ -r "/proc/$pid/environ" ]; then
    dump=$(tr '\0' '\n' < "/proc/$pid/environ")
    XDG_RUNTIME_DIR=$(printf '%s\n' "$dump" | sed -n 's/^XDG_RUNTIME_DIR=//p' | head -n1)
    WAYLAND_DISPLAY=$(printf '%s\n' "$dump" | sed -n 's/^WAYLAND_DISPLAY=//p' | head -n1)
    export XDG_RUNTIME_DIR WAYLAND_DISPLAY
fi
if ! noctalia msg color-scheme-get >/dev/null 2>&1; then
    echo 'noctalia: cannot reach running instance, theme reapply skipped' >&2
    exit 0
fi
if ! noctalia msg config-reload >/dev/null 2>&1; then
    echo 'noctalia: config reload failed, theme reapply skipped' >&2
    exit 0
fi
if ! noctalia msg templates-apply >/dev/null 2>&1; then
    echo 'noctalia: theme templates could not be reapplied' >&2
    exit 0
fi
echo 'noctalia: theme templates reapplied' >&2
