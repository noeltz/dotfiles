#!/bin/sh
# Restart niri_tilemod so tilemod_config.toml edits apply without re-login.
set -eu

script=${XDG_CONFIG_HOME:-$HOME/.config}/niri/scripts/niri_tilemod.py
[ -f "$script" ] || { echo "tilemod: missing $script" >&2; exit 1; }
[ -n "${NIRI_SOCKET:-}" ] || { echo "tilemod: NIRI_SOCKET unset; run inside niri" >&2; exit 1; }

# Stop any running instance (tilemod traps SIGTERM and exits cleanly).
# The anchored pattern matches only the python process, not shells or editors.
pat='^python3 .*niri_tilemod\.py'
if pgrep -f "$pat" >/dev/null 2>&1; then
    pkill -f "$pat" || true
    i=0
    while pgrep -f "$pat" >/dev/null 2>&1 && [ "$i" -lt 30 ]; do
        sleep 0.1
        i=$((i + 1))
    done
fi

# Start detached so it outlives this wrapper and the spawning keybind.
setsid -f python3 "$script" "$@" >/dev/null 2>&1 </dev/null
echo "tilemod: restarted"
