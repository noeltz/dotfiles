#!/usr/bin/env bash
set -euo pipefail

installer_url='https://proton.me/download/pass-cli/install.sh'
install_dir="${HOME}/.local/bin"

if [[ -x "$install_dir/pass-cli" ]]; then
    printf 'install-proton-pass-cli: already installed.\n'
    exit 0
fi

if ! command -v curl >/dev/null 2>&1; then
    printf 'install-proton-pass-cli: curl is required.\n' >&2
    exit 1
fi
if ! command -v jq >/dev/null 2>&1; then
    printf 'install-proton-pass-cli: jq is required by the official installer.\n' >&2
    exit 1
fi

tmp_installer="$(mktemp "${TMPDIR:-/tmp}/proton-pass-cli-installer.XXXXXX")"
trap 'rm -f -- "$tmp_installer"' EXIT
mkdir -p -- "$install_dir"
printf 'Downloading Proton Pass CLI official installer…\n'
curl --fail --silent --show-error --location --proto '=https' --tlsv1.2 \
    "$installer_url" --output "$tmp_installer"
printf 'Running Proton installer; destination: %s\n' "$install_dir"
PROTON_PASS_CLI_INSTALL_DIR="$install_dir" bash "$tmp_installer"

if [[ ! -x "$install_dir/pass-cli" ]]; then
    printf 'install-proton-pass-cli: Proton installer finished, but %s/pass-cli is missing.\n' "$install_dir" >&2
    exit 1
fi
"$install_dir/pass-cli" --version
