# Names and native formatting

## Rules

- Use chezmoi's `dot_` and `executable_` attributes and the `.tmpl` suffix for chezmoi-rendered input; ignore rules use the mapped destination names. Prefer kebab-case for multiword filenames, `nlzOS` in prose, `nlzos` in paths, uppercase environment switches, and the `nlzosPersonal` data key.
- Use snake_case shell locals, four-space shell blocks, quoted path arguments, and XDG fallbacks where applicable. Keep Zsh-specific constructs in native Zsh files.
- Match the surrounding native format: DMS JSON uses two-space indentation and camelCase keys; Fastfetch is JSONC. Do not mix chezmoi Go-template data with `.matugen` renderer syntax.

## Examples

### Follow DMS's JSON format

`dot_config/dms/config.d/00-nlzos-fonts.json` uses DMS's existing key casing and indentation.

```json
{
  "fontFamily": "Nerdwand Mono",
  "monoFontFamily": "Nerdwand Mono",
  "displayFontFamily": "Nerdwand Mono"
}
```

### Use shell variable names and XDG fallbacks consistently

The opening of `dot_local/bin/executable_nlzos-zsh-setup` shows the shell and path conventions. The source name maps to `.local/bin/nlzos-zsh-setup`.

```sh
#!/bin/sh
# Explicit, network-enabled setup; never invoked by .zshrc or the installer.
set -eu
umask 077
config=${XDG_CONFIG_HOME:-$HOME/.config}/sheldon/plugins.toml
cache=${XDG_CACHE_HOME:-$HOME/.cache}/nlzos-zsh
```

### Keep comments in the app's native format

`dot_config/fastfetch/config.jsonc` includes a JSONC comment next to the setting it explains.

```jsonc
  // ANSI foreground slots: Kitty resolves them through the current DMS palette.
  "logo": {
    "type": "file",
    "source": "~/.config/fastfetch/nlzos.txt",
    "padding": { "right": 3 },
    "color": { "1": "36", "2": "96", "3": "35" }
  },
```

## Anti-patterns

### Matching source names in a destination ignore list

In `.chezmoiignore.tmpl`, these entries deliberately omit `dot_` and `executable_`. Do not replace them with paths copied verbatim from the source tree.

```text
.config/zsh/**
.local/bin/nlzos-zsh-setup
```
