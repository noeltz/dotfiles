#!/bin/sh
# Restart niri_tilemod after a dotfiles apply so tilemod_config.toml edits take effect.
set -eu

[ "$(uname -s)" = Linux ] || exit 0
for tool in pgrep pkill setsid sleep python3; do
    command -v "$tool" >/dev/null || exit 0
done

# Only an already-running instance is restarted; never start one outside a niri session.
pat='^python3 .*niri_tilemod\.py'
pgrep -f "$pat" >/dev/null 2>&1 || exit 0
[ -n "${NIRI_SOCKET:-}" ] || exit 0

wrapper=${XDG_CONFIG_HOME:-$HOME/.config}/niri/scripts/restart_tilemod_niri.sh
[ -f "$wrapper" ] || exit 0
sh "$wrapper" >&2 || echo 'niri_tilemod: restart failed' >&2
