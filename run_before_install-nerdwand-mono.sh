#!/bin/sh
set -eu

fonts=${XDG_DATA_HOME:-$HOME/.local/share}/fonts
destination=$fonts/nerdwand-mono
[ ! -f "$destination/NerdwandMono-Regular.ttf" ] || exit 0

mkdir -p -- "$fonts"
tmp=$(mktemp -d "$fonts/.nerdwand-mono.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
curl -fsSL -o "$tmp/font.zip" \
    https://github.com/tywr/Nordwand-Mono/releases/latest/download/NerdwandMono-TTF.zip
unzip -jq "$tmp/font.zip" 'NerdwandMono-*.ttf' -d "$tmp/faces"
mkdir -p -- "$destination"
install -m 0644 -- "$tmp"/faces/*.ttf "$destination/"
fc-cache -f "$destination"