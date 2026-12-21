#!/bin/sh
# Ask running browsers to reload their managed policy after an apply. The
# policy content is written by the nlzOS installer and is root-owned; this
# hook never writes it.
set -eu

[ "$(uname -s)" = Linux ] || exit 0

for launcher in brave brave-origin; do
    command -v "$launcher" >/dev/null 2>&1 || continue
    timeout 5 "$launcher" --refresh-platform-policy --no-startup-window >/dev/null 2>&1 &
done
wait || true
