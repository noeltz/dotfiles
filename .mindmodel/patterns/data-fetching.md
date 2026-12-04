# Provisioning downloads and offline startup

## Rules

- Keep network access in the explicit setup or apply-time provisioning phase that owns it. Do not fetch plugins while starting an interactive shell. The opt-in Proton Pass wrapper remains manual; managing the wrapper is not permission to run it.
- Pin plugin sources by revision and build the bundle explicitly with Sheldon. During shell startup, use the cache only when it is readable; the shell must work without the bundle.

## Examples

### Pin remote plugin inputs

`dot_config/sheldon/plugins.toml` names the Git source, selects a revision, and specifies the file to include.

```toml
[plugins.autosuggestions]
github = "zsh-users/zsh-autosuggestions"
rev = "e52ee8ca55bcc56a17c828767a3f98f22a68d4eb"
use = ["zsh-autosuggestions.zsh"]
```

### Consume only the prepared bundle during startup

`dot_zshrc` falls through when there is no readable local bundle instead of invoking Sheldon.

```zsh
# Source the prebuilt bundle last so highlighting can wrap existing widgets.
_nlz_bundle=${XDG_CACHE_HOME:-$HOME/.cache}/nlzos-zsh/plugins.zsh
[[ ! -r $_nlz_bundle ]] || source "$_nlz_bundle"
unset _nlz_bundle
```

## Anti-patterns

### Treating an unpinned release as a reproducible input

`.chezmoiscripts/run_before_install-nerdwand-mono.sh` uses a mutable `latest` endpoint. Do not present this path as guaranteeing the same output across hosts or first installs.

```sh
curl -fsSL -o "$tmp/font.zip" \
    https://github.com/tywr/Nordwand-Mono/releases/latest/download/NerdwandMono-TTF.zip
```
