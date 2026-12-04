# Config composition and rendered paths

## Rules

- Represent composition as native includes or checked shell sources, not framework imports. Keep Niri `dms/` and `custom/` optional and Zsh local fragments readable before sourcing.
- Render machine-dependent paths with chezmoi in `.tmpl` files and quote the result for the destination format. Prefer XDG locations with an appropriate fallback when a tool resolves them that way.
- Treat DMS terminal themes as runtime outputs. The Alacritty import and Kitty glob includes point to files not shipped here. Do not claim these assets exist based solely on a successful target listing.

## Examples

### Render and quote an XDG-aware Alacritty import

`dot_config/alacritty/alacritty.toml.tmpl` falls back to `.config` under the target home.

```gotemplate
[general]
import = [{{ joinPath (env "XDG_CONFIG_HOME" | default (joinPath .chezmoi.homeDir ".config")) "alacritty/dank-theme.toml" | quote }}]
```

### Quote a chezmoi-provided home path

`dot_config/dsearch/config.toml.tmpl` renders the path instead of hard-coding a user's home directory.

```gotemplate
[[index_paths]]
path = {{ .chezmoi.homeDir | quote }}
max_depth = 0
exclude_hidden = true
extract_exif = false
```

### Reference generated themes without tracking them

`dot_config/kitty/kitty.conf` names the runtime files separately from the terminal's managed options.

```text
# DMS generates these files when terminal theming is enabled.
globinclude dank-tabs.conf
globinclude dank-theme.conf
```

## Anti-patterns

### Assuming a shortcut exists in every Zsh session

`dot_config/zsh/integrations.zsh` only sources the `fzf` bindings when the tool, terminal stdin, ZLE, and the distro file are available. The `z` shortcut is also conditional on `zoxide` being installed. Don't describe these shortcuts as unconditional defaults.

```zsh
if (( $+commands[fzf] )) && [[ -t 0 && -o zle && -r /usr/share/fzf/shell/key-bindings.zsh ]]; then
    source /usr/share/fzf/shell/key-bindings.zsh
```
