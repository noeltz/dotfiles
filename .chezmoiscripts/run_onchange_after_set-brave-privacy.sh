#!/bin/sh
# Write Brave's static privacy policies. The nlzOS installer prepares the file
# as the desktop user, so this hook needs no elevation. The policy text is the
# whole decision input and lives in this file, so run_onchange_ keys on it.
set -eu

[ "$(uname -s)" = Linux ] || exit 0
file=/etc/brave/policies/managed/brave-privacy.json
[ ! -L "$file" ] || exit 0
[ -f "$file" ] && [ -w "$file" ] || exit 0
command -v jq >/dev/null 2>&1 || exit 0

tmp=$(mktemp) || exit 0
trap 'rm -f -- "$tmp"' EXIT
if ! jq -n '{
    BraveRewardsDisabled: true,
    BraveWalletDisabled: true,
    BraveVPNDisabled: true,
    BraveAIChatEnabled: false,
    BraveNewsDisabled: true,
    BraveTalkDisabled: true,
    BraveP3AEnabled: false,
    BraveStatsPingEnabled: false,
    BraveWebDiscoveryEnabled: false
}' >"$tmp"; then
    echo 'brave: could not render privacy policies' >&2
    exit 0
fi

if cmp -s -- "$tmp" "$file"; then
    exit 0
fi
cat -- "$tmp" >"$file"
echo 'brave: privacy policies updated' >&2

for launcher in brave brave-origin; do
    command -v "$launcher" >/dev/null 2>&1 || continue
    timeout 5 "$launcher" --refresh-platform-policy --no-startup-window >/dev/null 2>&1 &
done
wait || true
