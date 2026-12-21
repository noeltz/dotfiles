#!/usr/bin/env bash
# Runs on every apply: `gh` being authenticated and `git` having a usable
# credential helper are two different things, and either can be missing after a
# skipped run. Every step is a cheap no-op once it is satisfied, and nothing
# here prompts.
set +x
set -eu

host=github.com
pass_cli=$HOME/.local/bin/pass-cli
changed=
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
    changed=1
    if ! gh auth status --hostname "$host" </dev/null >/dev/null 2>&1; then
        note 'could not verify the GitHub session; leaving Git identity unchanged.'
        exit 0
    fi
fi

# Authenticating gh does not configure git. Without this, git falls back to its
# own prompt for a username and password, and GitHub rejects password auth for
# git operations. The absolute path of gh differs between systems, so the
# existing value is matched by suffix.
helpers=$(git config --get-all credential.https://github.com.helper 2>/dev/null || true)
case $helpers in
    *'gh auth git-credential'*) ;;
    *)
        if gh auth setup-git --hostname "$host" </dev/null >/dev/null 2>&1; then
            changed=1
        else
            note 'could not configure git to use gh as its credential helper; HTTPS pushes will prompt.'
        fi
        ;;
esac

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
if [[ $(git config --global --get user.name || true) != "$name" ]]; then
    if git config --global user.name "$name"; then
        changed=1
    else
        note 'could not set global Git user.name; continuing.'
        exit 0
    fi
fi
if [[ $(git config --global --get user.email || true) != "$email" ]]; then
    if git config --global user.email "$email"; then
        changed=1
    else
        note 'could not set global Git user.email; continuing.'
        exit 0
    fi
fi

# Quiet on a repeat apply: this hook runs every time.
if [[ -n $changed ]]; then
    note 'GitHub authentication verified; Git identity and credential helper in place.'
fi
