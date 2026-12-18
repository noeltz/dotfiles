#!/usr/bin/env bash
set +x
set -eu

host=github.com
pass_cli=$HOME/.local/bin/pass-cli
export GH_PROMPT_DISABLED=1
unset GH_DEBUG

note() { printf 'GitHub setup: %s\n' "$*" >&2; }

if ! command -v gh >/dev/null || ! command -v git >/dev/null; then
    note 'gh and git are required; skipping.'
    exit 0
fi
if [[ -n ${GH_TOKEN:-} || -n ${GITHUB_TOKEN:-} ]]; then
    note 'an environment token is already set; leaving it alone.'
    exit 0
fi

if ! gh auth status --hostname "$host" </dev/null >/dev/null 2>&1; then
    if [[ ! -x $pass_cli ]] || ! "$pass_cli" info </dev/null >/dev/null 2>&1; then
        note 'no usable Proton Pass session; skipping.'
        exit 0
    fi
    if ! token=$("$pass_cli" item view --vault-name personal --item-title github-pat \
        --field password </dev/null 2>/dev/null) || [[ ! $token || $token == *[[:space:]]* ]]; then
        note 'could not read the GitHub token from Proton Pass; skipping.'
        exit 0
    fi
    if ! (set -o pipefail; printf '%s\n' "$token" | gh auth login --hostname "$host" \
        --git-protocol https --with-token) >/dev/null 2>&1; then
        unset token
        note 'token login failed; continuing without changing Git identity.'
        exit 0
    fi
    unset token
    if ! gh auth status --hostname "$host" </dev/null >/dev/null 2>&1; then
        note 'could not verify the GitHub session; leaving Git identity unchanged.'
        exit 0
    fi
fi

if ! account=$(gh api --hostname "$host" user --jq \
    '[.id, .login, (if (.name // "") == "" then .login else .name end)] | @tsv' \
    </dev/null 2>/dev/null); then
    note 'could not read the GitHub account; leaving Git identity unchanged.'
    exit 0
fi
IFS=$'\t' read -r id login name <<< "$account"
if [[ ! $id =~ ^[0-9]+$ || ! $login =~ ^[[:alnum:]-]+$ || -z $name ]]; then
    note 'GitHub account did not contain a valid identity; leaving Git settings unchanged.'
    exit 0
fi

email=$id+$login@users.noreply.github.com
# Avoid rewriting the configuration on every apply when it already matches.
if [[ $(git config --global --get user.name || true) != "$name" ]] &&
    ! git config --global user.name "$name"; then
    note 'could not set global Git user.name; continuing.'
    exit 0
fi
if [[ $(git config --global --get user.email || true) != "$email" ]] &&
    ! git config --global user.email "$email"; then
    note 'could not set global Git user.email; continuing.'
    exit 0
fi
note 'GitHub authentication verified and global Git identity set.'
