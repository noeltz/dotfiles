#!/bin/sh
# Set the default for GTK file choosers that honor this schema, including the GTK portal.
set -eu

command -v gsettings >/dev/null 2>&1 || exit 0
schema=org.gtk.Settings.FileChooser
current=$(gsettings get "$schema" show-hidden 2>/dev/null) || exit 0
if [ "$current" != true ]; then
    gsettings set "$schema" show-hidden true
    echo 'gtk: file choosers show hidden files' >&2
fi
