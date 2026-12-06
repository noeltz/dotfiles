#!/bin/sh
set -eu

[ "$(uname -s)" = Linux ] || exit 0
fonts=${XDG_DATA_HOME:-$HOME/.local/share}/fonts
destination=$fonts/nerdwand-mono
[ ! -f "$destination/NerdwandMono-Regular.ttf" ] || exit 0
if command -v fc-list >/dev/null && [ -n "$(fc-list 'Nerdwand Mono' --format '%{family}')" ]; then
    exit 0
fi
for tool in curl unzip install fc-cache mktemp; do
    command -v "$tool" >/dev/null || exit 0
done

mkdir -p -- "$fonts"
tmp=$(mktemp -d "$fonts/.nerdwand-mono.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
curl -fsSL -o "$tmp/font.zip" \
    https://github.com/tywr/Nordwand-Mono/releases/latest/download/NerdwandMono-TTF.zip
unzip -jq "$tmp/font.zip" 'NerdwandMono-*.ttf' -d "$tmp/faces"
mkdir -p -- "$destination"
install -m 0644 -- "$tmp"/faces/*.ttf "$destination/"
fc-cache -f "$destination"
