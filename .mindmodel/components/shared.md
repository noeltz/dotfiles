# Shared theming and generated assets

## Rules

- Keep Matugen input, output, and post-hook responsibilities distinct. Keep generated Micro schemes and cached Starship palettes out of source control; only update the live setting the app needs.
- `.matugen` renderer expressions resolve colors, not chezmoi data. Keep generated palette data separate from prompt layout and editor settings.
- When changing a live config, preserve unrelated keys and validate the staged result first. Distinguish deliberate write-through to honor a symlink from replacement of a generated artifact; writing through is not an atomic replacement or a substitute for error handling.

## Examples

### Keep palette input separate from generated output

`dot_config/matugen/config.toml` declares a Starship template and a generated cache file separately from its post-hook. This example illustrates the separation, not a path convention to copy.

```toml
[templates.starship]
input_path = "~/.config/matugen/templates/starship/starship.matugen"
output_path = "~/.cache/matugen/starship-palette.toml"
```

### Use renderer color tokens in app-native output

`dot_config/matugen/templates/micro/micro.matugen` emits Micro color links.

```text
color-link default "{{ colors.on_surface.default.hex }}"
color-link comment "{{ colors.on_surface_variant.default.hex }}"
color-link identifier "{{ colors.on_surface.default.hex }}"
```

### Select a generated scheme without embedding the scheme

`dot_config/micro/settings.json` selects the named scheme. There is no checked-in `init.lua` watcher as described in the README; do not promise live reload or a Monokai fallback.

```json
{
  "colorscheme": "matugen"
}
```

## Anti-patterns

### Assuming a named palette recolors literal styles

`dot_config/starship.toml` uses literal styles, so inserting `[palettes.matugen]` does not itself recolor the shipped prompt. Desktop-only bootstrap includes the Matugen hook but not the main prompt; the fallback path may end up with a palette-only config.

```toml
[directory]
style = "bold #89dceb"
```

### Assuming apply and undo will choose the same live file

Starship apply checks explicit `STARSHIP_CONFIG`, then the user systemd environment, then the first readable match in Linux process environments, then the default path. Process-derived values may point at an unrelated config. Apply and undo discover paths differently; undo removes the Matugen selector but does not restore the previous selector. An unmatched opening marker may discard the rest of the file when filtering. Do not copy this discovery or editing behavior as a default pattern.

The apply hook resolves its input via XDG, but `dot_config/matugen/config.toml` hard-codes `~/.config` and `~/.cache`; the quoted tilde in the post-hook also needs runtime expansion that has not been verified. This is the hook's path, not necessarily the renderer's resolved output:

```bash
palette_file="${XDG_CACHE_HOME:-$HOME/.cache}/matugen/starship-palette.toml"
```
