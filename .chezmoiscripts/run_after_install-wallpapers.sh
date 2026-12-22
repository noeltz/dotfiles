#!/bin/sh
# Keep ~/Pictures/Wallpapers in step with the curated wallpaper release set.
#
# This runs on every apply, because a new upstream release is external state
# that no managed file describes. The check itself is one HTTPS redirect; the
# archive is only downloaded when the release tag differs from the recorded
# one, or when the directory no longer holds a wallpaper. Files are added and
# overwritten by name, never deleted, so personal wallpapers survive, and a
# failed download leaves the current set alone instead of failing the apply.
set -eu

# Optional artwork must never stop the rest of chezmoi apply.
tmp=
marker=
finish() {
    status=$?
    trap - EXIT
    set +e
    [ -z "$tmp" ] || rm -rf -- "$tmp"
    [ -z "$marker" ] || rm -f -- "$marker"
    if [ "$status" -ne 0 ]; then
        echo 'wallpapers: refresh incomplete; will retry on the next apply' >&2
    fi
    exit 0
}
trap finish EXIT

[ "$(uname -s)" = Linux ] || exit 0
for tool in curl unzip find install mktemp; do
    command -v "$tool" >/dev/null || exit 0
done

release=https://github.com/noeltz/wallpapers/releases/latest
destination=${XDG_PICTURES_DIR:-$HOME/Pictures}/Wallpapers
state=${XDG_STATE_HOME:-$HOME/.local/state}/nlzos-wallpapers/release

curl_https() {
    curl --disable --proto '=https' --proto-redir '=https' -fsSL "$@"
}

has_wallpaper() {
    [ -d "$destination" ] || return 1
    find "$destination" -maxdepth 1 -type f \
        \( -name '*.jpg' -o -name '*.jpeg' -o -name '*.png' -o -name '*.webp' \) \
        -print -quit | grep -q .
}

tag=$(curl_https -o /dev/null -w '%{url_effective}' "$release" 2>/dev/null) || tag=
tag=${tag##*/}

case $tag in
    '' | *[!A-Za-z0-9._-]*)
        echo 'wallpapers: could not read the latest release; keeping the current set' >&2
        exit 0
        ;;
esac

recorded=
if [ -f "$state" ]; then
    read -r recorded <"$state" || true
fi

if [ "$tag" = "$recorded" ] && has_wallpaper; then
    echo "wallpapers: up to date ($tag)" >&2
    exit 0
fi

tmp=$(mktemp -d)

echo "wallpapers: fetching $tag" >&2
if ! curl_https -o "$tmp/wallpapers.zip" "$release/download/wallpapers.zip"; then
    echo 'wallpapers: download failed; keeping the current set' >&2
    exit 0
fi

mkdir -p "$tmp/extracted"
if ! unzip -q -o "$tmp/wallpapers.zip" -d "$tmp/extracted"; then
    echo 'wallpapers: could not extract the archive; keeping the current set' >&2
    exit 0
fi

# Images are taken flat: a release may nest them in a directory, and nothing
# else from the archive is trusted into the destination.
if [ -z "$(find "$tmp/extracted" -type f \( -name '*.jpg' -o -name '*.jpeg' \
    -o -name '*.png' -o -name '*.webp' \) -print -quit)" ]; then
    echo 'wallpapers: the archive contained no images; keeping the current set' >&2
    exit 0
fi

install -d -m 0755 -- "$destination"
find "$tmp/extracted" -type f \
    \( -name '*.jpg' -o -name '*.jpeg' -o -name '*.png' -o -name '*.webp' \) \
    -exec install -m 0644 -t "$destination" -- {} +

mkdir -p -- "${state%/*}"
marker=$(mktemp "$state.XXXXXXXX")
printf '%s\n' "$tag" >"$marker"
mv -fT -- "$marker" "$state"
marker=
echo "wallpapers: installed $tag into $destination" >&2
