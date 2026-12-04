# Source organization

## Rules

- Keep app defaults under `dot_config/<app>/`. Put explicit setup commands under `dot_local/bin/`, apply hooks directly under `.chezmoiscripts/` with their phase-specific `run_before_` or `run_after_` names, and app-local Matugen hooks next to their renderer inputs under `dot_config/matugen/templates/<app>/`.
- Keep Niri window actions, app launchers, and DMS IPC binds in `nlzos/binds/window-management.kdl`, `apps.kdl`, and `dms.kdl`, respectively. Give user-facing launches readable overlay titles.
- Match exclusions against destination names, not source names. Exclude source-only metadata and documentation.

## Examples

### Keep window actions distinct from launchers

`dot_config/niri/nlzos/binds/window-management.kdl` groups Niri-native actions.

```kdl
binds {
    Mod+Q { close-window; }
    Mod+O { toggle-overview; }
    Mod+Left { focus-column-left; }
    Mod+Right { focus-column-right; }
```

### Label application shortcuts

`dot_config/niri/nlzos/binds/apps.kdl` describes launched programs in the overlay.

```kdl
binds {
    Mod+T hotkey-overlay-title="Alacritty terminal" { spawn "alacritty"; }
    Mod+E hotkey-overlay-title="Dolphin file manager" { spawn "dolphin"; }
    Mod+B hotkey-overlay-title="Firefox browser" { spawn "firefox"; }
    Mod+Shift+E hotkey-overlay-title="KWrite text editor" { spawn "kwrite"; }
}
```

### Keep IPC in the DMS fragment

`dot_config/niri/nlzos/binds/dms.kdl` sends a request to the desktop UI.

```kdl
    Mod+Shift+Space hotkey-overlay-title="File search" { spawn "dms" "ipc" "call" "spotlight" "openWith" "files"; }
```

## Anti-patterns

### Presenting a duplicate bind as a new shortcut

The README's `custom/binds.kdl` example repeats the shipped Firefox `Mod+B` binding. Describe it as an override example, not a way to add a distinct shortcut.

```kdl
binds {
    Mod+B { spawn "firefox"; }
}
```
