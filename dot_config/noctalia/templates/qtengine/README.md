# QtEngine

Noctalia v5.6 renders a KDE color scheme for QtEngine at
`${XDG_DATA_HOME:-$HOME/.local/share}/color-schemes/NoctaliaQtEngine.colors`.
The post-hook atomically sets only `theme.colorScheme` in
`${XDG_CONFIG_HOME:-$HOME/.config}/qtengine/config.json`, even when the path
hasn't changed, so QtEngine can refresh running apps. It does not configure
fonts or icons, set the Qt platform theme, or restart applications.

## Setup

Install QtEngine and `jq`. QtEngine must already be selected in the session
(`QT_QPA_PLATFORMTHEME=qtengine` or `QT_QPA_PLATFORMTHEME_QT6=qtengine`);
otherwise the hook leaves the config alone. Live updates require the normal
session D-Bus.

Back up any existing QtEngine `config.json` and note its current scheme
selection (which may be `DankMatugen.colors`). Chezmoi deploys the bundle
for every profile without an opt-in. It does not install or start Noctalia
or QtEngine.
The managed `nlz-templates.toml` registers it locally under
`[theme.templates.user.qtengine]`; no catalog download or built-in
KColorScheme toggle is needed. The nested manifest describes the standalone
bundle, not a second local registration.

Reapply the current theme in Noctalia and verify the generated scheme exists
before launching Qt apps. To verify live updates, leave Dolphin and KWrite
open and change the palette or light/dark mode twice. Both apps should repaint
without restarting.

## Roll back

For the chezmoi deployment, disable the user template in a later-loading
Noctalia config file such as `zz-local.toml`:

```toml
[theme.templates.user.qtengine]
enabled = false
```

If installed through Noctalia's community catalog instead, disable it there.
Restart Noctalia if needed to ensure it has reloaded its config. Restore just
the previous `theme.colorScheme` selection from the backup (or remove that
key if it did not exist). Do not delete the whole JSON or other generated
schemes. There is no automatic undo hook.

## Attribution

`qtengine.colors` is adapted from [Noctalia v5.6.0's KColorScheme input](https://github.com/noctalia-dev/noctalia/blob/v5.6.0/assets/templates/kde/kcolorscheme.colors).
The hook follows the behavior of [DMS's QtEngine sync](https://github.com/duxlabs-dev/dux-shell/blob/d17e46b755bc003e526cdab4483263a3fb02bb4b/core/internal/matugen/qtengine.go), without changing the icon theme.

```text
MIT License

Copyright (c) 2026 noctalia-dev

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
