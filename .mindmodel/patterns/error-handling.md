# Shell errors and cleanup

## Rules

- Match strict mode to the shebang: `/bin/sh` with `set -eu`, Bash with `set -euo pipefail`. A POSIX shell script can still depend on Linux utilities and options.
- Fail on missing prerequisites before publishing output. Report actionable diagnostics directly to stderr; there is no shared application logger. The Dux Search unit sends stdout and stderr to the journal under `dsearch`.
- Stage output in a temporary path and install an exit cleanup trap promptly. For generated assets, validate the staged result before replacing the destination. For intentional writes through a symlink, validate before touching live content; staged generation alone does not make the final write atomic.

## Examples

### Check the tool and input before staging

`dot_local/bin/executable_nlzos-zsh-setup` checks prerequisites and arranges cleanup before generation.

```sh
command -v sheldon >/dev/null || { echo 'Install the sheldon RPM first.' >&2; exit 1; }
test -r "$config" || { echo "Missing plugin list: $config" >&2; exit 1; }
mkdir -p -- "$cache"
tmp=$(mktemp "$cache/.plugins.XXXXXXXX")
trap 'rm -f -- "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
```

### Check persistence, not just command exit status

`.chezmoiscripts/run_after_set-desktop-fonts.sh` avoids redundant writes and identifies the key on failure.

```sh
    [ "$current" = "$value" ] || gsettings set "$schema" "$key" "$value"
    [ "$(gsettings get "$schema" "$key")" = "$value" ] || {
        echo "Could not persist GSettings key $key" >&2
        exit 1
    }
```

## Anti-patterns

### Replacing live settings when a transform fails

In `dot_config/matugen/templates/micro/apply.sh`, the `jq` failure branch also catches a missing `jq`. It backs up and replaces live settings with a one-key config. Leave the original intact on tool or parse errors.

```bash
else
    # Backup corrupt JSON and create fresh
    mv "$json_file" "$json_file.bak.$(date +%s)"
    echo '{"colorscheme": "matugen"}' > "$json_file"
fi
```

### Assuming a sentinel or strict mode makes a hook transactional

`.chezmoiscripts/run_before_install-nerdwand-mono.sh` downloads an unpinned `latest` release and uses only the Regular face as a sentinel. Its presence does not establish that all faces were copied or `fc-cache` ran successfully. The after-hook likewise updates GSettings, GTK, and QtEngine in sequence: a later failure can leave earlier changes in place.

```sh
[ ! -f "$destination/NerdwandMono-Regular.ttf" ] || exit 0
```
