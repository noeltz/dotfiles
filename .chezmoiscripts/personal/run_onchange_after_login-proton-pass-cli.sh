#!/usr/bin/env bash
set -eu

cli=$HOME/.local/bin/pass-cli
[[ -x $cli ]] || exit 0

# Chezmoi may redirect script stdin. Use the controlling terminal for prompts,
# but never start a browser login from an unattended apply.
if ! { exec 3<>/dev/tty; } 2>/dev/null; then
    exit 0
fi
[[ -t 3 ]] || exit 0

if "$cli" info </dev/null >/dev/null 2>&1; then
    exit 0
fi

printf 'Proton Pass CLI: no usable session. Start browser login? [y/N] ' >&3
IFS= read -r answer <&3 || exit 0
case $answer in
    [yY]|[yY][eE][sS]) ;;
    *) exit 0 ;;
esac

# Use the interactive web flow even if this shell has automation credentials.
if (
    unset PROTON_PASS_PERSONAL_ACCESS_TOKEN PROTON_PASS_EXTRA_PASSWORD PROTON_PASS_EXTRA_PASSWORD_FILE
    "$cli" login
) <&3 >&3 2>&3; then
    if "$cli" info </dev/null >/dev/null 2>&1; then
        printf 'Proton Pass CLI: session verified.\n' >&3
        exit 0
    fi
fi

printf 'Proton Pass CLI: login or session verification did not complete; continuing. Retry with pass-cli login.\n' >&3
