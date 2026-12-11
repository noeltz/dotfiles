#!/bin/sh
set -eu

[ "${NLZOS_DOTFILES_PROFILE:-}" != bootstrap ] ||
    { echo 'Nerdwand Mono: skipped during bootstrap' >&2; exit 0; }
[ "$(uname -s)" = Linux ] || exit 0
for tool in curl unzip install fc-cache fc-list mktemp; do
    command -v "$tool" >/dev/null || exit 0
done

destination=${XDG_DATA_HOME:-$HOME/.local/share}/fonts/nerdwand-mono
[ ! -f "$destination/NerdwandMono-Regular.ttf" ] ||
    { echo 'Nerdwand Mono: already installed' >&2; exit 0; }
if fc-list 'Nerdwand Mono' --format '%{family}\n' | grep -Eq '(^|,)Nerdwand Mono(,|$)'; then
    echo 'Nerdwand Mono: already installed' >&2
    exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

curl --disable --proto '=https' --proto-redir '=https' -fsSL -o "$tmp/font.zip" \
    https://github.com/tywr/Nordwand-Mono/releases/latest/download/NerdwandMono-TTF.zip
unzip -jq "$tmp/font.zip" 'NerdwandMono-*.ttf' -d "$tmp/faces"
install -d -m 0755 -- "$destination"
install -m 0644 -- "$tmp"/faces/*.ttf "$destination/"
fc-cache -f "$destination"
echo 'Nerdwand Mono: installed' >&2
