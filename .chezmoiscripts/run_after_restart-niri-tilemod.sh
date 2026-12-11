#!/bin/sh
# Restart niri_tilemod after a dotfiles apply so tilemod_config.toml edits take effect.
set -eu

[ "$(uname -s)" = Linux ] || exit 0
for tool in pgrep pkill setsid sleep python3; do
    command -v "$tool" >/dev/null || exit 0
done

# Only an already-running instance is restarted; never start one outside a niri session.
# `sudo -H -u` strips NIRI_SOCKET, so recover it from the running instance's environment.
pat='^python3 .*niri_tilemod\.py'
pid=$(pgrep -f "$pat" 2>/dev/null | head -n1)
if [ -z "$pid" ]; then
    echo 'niri_tilemod: not running, restart skipped' >&2
    exit 0
fi
if [ -r "/proc/$pid/environ" ]; then
    NIRI_SOCKET=$(tr '\0' '\n' < "/proc/$pid/environ" | sed -n 's/^NIRI_SOCKET=//p' | head -n1)
    [ -z "$NIRI_SOCKET" ] || export NIRI_SOCKET
fi
if [ -z "${NIRI_SOCKET:-}" ]; then
    echo 'niri_tilemod: no NIRI_SOCKET, restart skipped' >&2
    exit 0
fi

wrapper=${XDG_CONFIG_HOME:-$HOME/.config}/niri/scripts/restart_tilemod_niri.sh
if [ ! -f "$wrapper" ]; then
    echo 'niri_tilemod: restart wrapper missing, skipped' >&2
    exit 0
fi
sh "$wrapper" >&2 || echo 'niri_tilemod: restart failed' >&2
