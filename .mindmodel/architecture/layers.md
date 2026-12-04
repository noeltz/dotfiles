# Ownership layers

## Rules

- Keep managed defaults and opt-in personal additions separate from generated assets, cache/state files, and user-owned overrides. Do not commit machine-specific defaults or secrets.
- Preserve Niri's composition order: managed `nlzos/`, optional generated `dms/`, then optional user `custom/`. Import only DMS colors, layout, and Alt-Tab, not generated binds, input, or outputs.
- Keep Zsh startup local and readable: editing, optional integrations, unmanaged `local.zsh`, then the readable cached plugin bundle. Never fetch plugins on shell startup.

## Examples

### Place generated and user layers after managed defaults

`dot_config/niri/config.kdl` shows the ownership boundary at the end of the managed includes.

```kdl
include "nlzos/binds/dms.kdl"

// DMS-generated theme and Alt-Tab only; not generated binds, input or outputs.
include optional=true "dms/colors.kdl"
include optional=true "dms/layout.kdl"
include optional=true "dms/alttab.kdl"

// User-owned settings, loaded last. The installer does not manage these.
include optional=true "custom/input.kdl"
```

### Read local overrides before loading the prebuilt bundle

`dot_zshrc` guards optional sources and loads highlighting after widgets have been set up.

```zsh
_nlz_zsh=${XDG_CONFIG_HOME:-$HOME/.config}/zsh
for _nlz_fragment in editing integrations local; do
    [[ ! -r $_nlz_zsh/$_nlz_fragment.zsh ]] || source "$_nlz_zsh/$_nlz_fragment.zsh"
done
unset _nlz_zsh _nlz_fragment

# Source the prebuilt bundle last so highlighting can wrap existing widgets.
_nlz_bundle=${XDG_CACHE_HOME:-$HOME/.cache}/nlzos-zsh/plugins.zsh
[[ ! -r $_nlz_bundle ]] || source "$_nlz_bundle"
```

## Anti-patterns

### Confusing a managed target with disposable runtime state

Micro's `settings.json` and the default Starship prompt can be written by both chezmoi and Matugen hooks. Reapply can restore managed defaults without removing generated assets. The alternate `dot_config/starship/starship.toml` is one LF but is still a managed file and can overwrite an existing alternate config.

For example, `dot_config/matugen/templates/micro/apply.sh` targets the same settings file that chezmoi owns with the default XDG location:

```bash
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
json_file="$config_home/micro/settings.json"
```
