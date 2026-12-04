# Validation before publication or activation

## Rules

- Parse shell without running it: use `sh -n`, `bash -n`, or `zsh -n` as appropriate, including the native Zsh fragments. The seven standalone scripts comprise three `sh` and four Bash scripts; all stage temporary output, but only six register `EXIT` cleanup. No tracked tests, CI, or lint configuration exist.
- Run `git diff --check` and inspect `chezmoi --source . managed` or `chezmoi --source . managed --include files,scripts` to validate selection. On Linux, cover public with personal off/on and all four bootstrap CLI/desktop combinations. A target listing verifies selection, not rendered app behavior.
- Before publishing a generated shell bundle, check that it is nonempty and syntactically valid. Before activating Dux Search, separately verify the installed version interprets `text_extensions = []` as filename-only indexing. The tracked config indexes the home tree, excludes hidden items, and disables HTTP and EXIF extraction.

## Examples

### Validate the generated bundle before replacing the cache

`dot_local/bin/executable_nlzos-zsh-setup` does both checks on staged output.

```sh
sheldon --config-file "$config" source > "$tmp"
test -s "$tmp"
zsh -n "$tmp"
mv -fT -- "$tmp" "$cache/plugins.zsh"
```

### Record an installed-version precondition at the config boundary

`dot_config/dsearch/config.toml.tmpl` does not assume an empty extension list means filename-only indexing in every version.

```toml
# The search service must only be enabled after the installed dsearch version
# has been checked to interpret an empty extension list as filename-only indexing.
http_enabled = false
index_all_files = true
text_extensions = []
```

## Anti-patterns

### Mistaking unit presence for activation or validated indexing

This line in `dot_config/systemd/user/dsearch.service.tmpl` declares what to run, not whether anything starts it or whether the installed binary has the expected indexing semantics. Verify those separately; do not activate the service as part of a static check.

```ini
ExecStart=/usr/bin/dsearch serve
```
