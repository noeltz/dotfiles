#!/bin/sh
# Install or update the upstream niri_tilemod plugin. The plugin itself is fetched at
# run time and its hash is recorded in state, so this file is the whole decision input
# and run_onchange_ keys on it.
set -eu

[ "$(uname -s)" = Linux ] || exit 0
for tool in niri python3 curl sha256sum mktemp install date; do
    command -v "$tool" >/dev/null || exit 0
done

url=https://raw.githubusercontent.com/heyoeyo/niri_tweaks/refs/heads/main/niri_tilemod.py
destination=${XDG_CONFIG_HOME:-$HOME/.config}/niri/scripts/niri_tilemod.py
state=${XDG_STATE_HOME:-$HOME/.local/state}/niri-tilemod/upstream.sha256

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

if ! curl --disable --proto '=https' --proto-redir '=https' -fsSL -o "$tmp/upstream.py" "$url"; then
    echo "niri_tilemod: could not fetch upstream, skipping update check" >&2
    exit 0
fi
upstream_hash=$(sha256sum "$tmp/upstream.py")
upstream_hash=${upstream_hash%% *}

recorded=
if [ -f "$state" ]; then
    read -r recorded < "$state" || true
fi

if [ -f "$destination" ]; then
    if [ "$upstream_hash" = "$recorded" ]; then
        echo "niri_tilemod: up to date" >&2
        exit 0
    fi
    local_hash=$(sha256sum "$destination")
    local_hash=${local_hash%% *}
    if [ "$upstream_hash" = "$local_hash" ]; then
        mkdir -p -- "${state%/*}"
        printf '%s\n' "$upstream_hash" > "$state"
        echo "niri_tilemod: up to date" >&2
        exit 0
    fi
    backup=$destination.$(date -u +%Y%m%d-%H%M%S).bak
    cp -p -- "$destination" "$backup"
    echo "niri_tilemod: backed up local copy to $backup" >&2
    action=updated
else
    action=installed
fi

install -d -m 0755 -- "${destination%/*}"
install -m 0755 -- "$tmp/upstream.py" "$destination"
mkdir -p -- "${state%/*}"
printf '%s\n' "$upstream_hash" > "$state"
echo "niri_tilemod: ${action} from upstream" >&2
