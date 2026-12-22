# dotfiles

Reusable, chezmoi-managed user settings for nlzOS and other Linux systems.

**Goal:** the user-level half of that desktop, deployed under the sudo
caller's home: one wallpaper-derived palette applied across every application
that can consume it, plus Noctalia and whichever Wayland compositor is in use.

Use them on nlzOS or another distribution without running the nlzOS
installer. Install the tools you want through your own distribution; these
dotfiles do not install system packages or enable services on their own.

Related repositories: [nlzOS](https://github.com/noeltz/nlzOS),
[nlzOS-packages](https://github.com/noeltz/nlzOS-packages), and
[nlzOS-cc](https://github.com/noeltz/nlzOS-cc).

## Quick start

If you don't already have a source checkout, run:

```bash
chezmoi init https://github.com/noeltz/dotfiles.git
```

This connects the source without applying it. While creating the chezmoi
configuration, `chezmoi init` asks whether to enable personal workflows and
defaults to no. The answer is stored in the `[data]` table; an existing
configuration is not changed.

> [!WARNING]
> Review `chezmoi diff` and back up any local edits before the first apply.
> Start with individual files, for example
> `chezmoi apply ~/.config/starship.toml`. If you already manage dotfiles
> from another repo, keep that source intact and review this repo
> separately.

A connected checkout works without the nlzOS installer. Shared configuration
is available without opt-in. On other Linux distributions, install the apps
and session services you intend to use separately. Hooks check their local
prerequisites; integrations such as managed browser policies still need
system files that a standalone chezmoi apply does not provision.

Personal workflows are public source files that deploy only in ordinary
chezmoi use with explicit opt-in. `chezmoi init` asks once when it creates
the configuration. To change the choice later, run `chezmoi edit-config`
and add this setting to the existing `[data]` table (or create it if
absent):

```toml
[data]
personal = true
```

Review `chezmoi diff`, then run `chezmoi apply`. Put personal hooks under
`.chezmoiscripts/personal/`; one ignore rule covers the group. For files
that need specific destinations, such as the Kilo config, list their target
paths in `.chezmoiignore.tmpl`. Opting out does not remove anything already
applied. Do not commit secrets.

## Daily usage

Apply changes with `chezmoi apply`; re-running only touches managed files.
Keep personal edits out of managed files and shared config files so they
survive an explicit dotfiles reapply.

- Shell: aliases and keybindings belong in unmanaged
  `~/.config/zsh/local.zsh`.
- Niri: `conf.d/` is fully managed and has no unmanaged override include;
  change personal shortcuts or displays in the source fragments.
- Noctalia: overrides belong in unmanaged
  `~/.config/noctalia/zz-local.toml`.

To update shell plugins, run `~/.local/bin/nlzos-zsh-setup` again.

## Hooks

Hooks are chezmoi scripts in `.chezmoiscripts/` (`run_*` prefixes); personal
hooks live under `.chezmoiscripts/personal/`. They run on change rather than
on every apply.

| Class | When it runs | Hooks and reason |
|---|---|---|
| `run_once_` | Once, keyed on the script's own content; editing the script runs it again | GTK and KDE file-chooser defaults, Nerdwand Mono install: one-time preference and install actions |
| `run_onchange_` | When the rendered script changes, so for a `.tmpl` script when a file it hashes changes | Running-browser policy refresh, cursor theme, Noctalia theme reapply, niri_tilemod install and restart: re-running adds nothing until their decision input changes |
| `run_after_` (always) | Every apply | Desktop fonts, wallpapers and the personal GitHub setup: their trigger is external state no managed file describes (the font becoming available, a new wallpaper release, a `gh` login or git credential helper left missing by a skipped run), and the body is a cheap no-op when nothing needs changing |

The Noctalia and tilemod hooks hash the managed files that decide their
result: `nlz-noctalia.toml`, `nlz-templates.toml`, every registered template
input and its post hook, and `tilemod_config.toml`. Each hook checks its own
prerequisites and skips when one is missing, so a missing tool never fails
the apply.

## What's included

| Area | What you get |
|---|---|
| Shell and prompt | Zsh with a Starship prompt, optional Sheldon plugin bundles, Micro as `EDITOR` when unset |
| Terminals | Alacritty and Kitty configuration, Fastfetch |
| Desktop | Niri defaults in managed `conf.d/` fragments, Noctalia left bar and theme templates |
| Fonts | Nerdwand Mono user install, Fontconfig preference, desktop font hook |
| Desktop integration | Managed `mimeapps.list`, Niri portal preferences, Vivaldi Wayland launcher, live Vivaldi palette mod |
| Personal tools | Opt-in Proton Pass CLI installer |

## Noctalia desktop defaults

Noctalia is the only public desktop setup. Deploying the configuration does
not install or activate desktop apps.

The bundled wallpaper at `~/Pictures/Wallpapers/default-bg.jpg` remains a
public asset. Chezmoi creates it if absent but does not select it as
wallpaper.

The login greeter is separate from the Noctalia shell. nlzOS configures
tuigreet through system-owned greetd settings and launches the packaged
`niri-session`. These dotfiles start Noctalia only after Niri starts; they
do not configure `/etc/greetd`.

Noctalia merges every `*.toml` in `~/.config/noctalia/` in filename order,
with later names taking precedence, then overlays
`~/.local/state/noctalia/settings.toml`. The managed `nlz-noctalia.toml`
sets a compact left bar with square-ish capsules and Nerdwand Mono for the
shell and bar; `nlz-templates.toml` registers the theme templates. An
unmanaged `zz-local.toml` in the same directory loads after both and can
override them. GUI overrides in `~/.local/state/noctalia/settings.toml`
load last and are not managed by chezmoi.

If you already have a handwritten `bar.toml`, compare it with the managed
defaults before adopting them: it sorts before `nlz-noctalia.toml`, so
managed keys win where they overlap. Back it up outside the Noctalia config
directory and move intentional differences to `zz-local.toml`. Chezmoi does
not remove the old file.

While Noctalia is running, an apply that changes the template inputs or the
Noctalia configuration reapplies the theme templates from the current palette
(`config-reload`, then `templates-apply`), so those edits take effect without
a manual reapply. The hook is keyed on those files, so an unrelated apply
leaves the running shell alone. If Noctalia is not running during the apply,
reapply the palette in Noctalia.

### Live QtEngine colors

Chezmoi deploys the bundled Noctalia template regardless of profile,
without a catalog download. No opt-in is needed. Deployment does not install
or start Noctalia or QtEngine. At runtime, the hook requires QtEngine
selected in the session and `jq`. Back up any existing
`~/.config/qtengine/config.json` before applying. While Noctalia is running,
an apply that changes the template inputs or the Noctalia configuration
reapplies the templates, so no manual reapply is needed; if Noctalia was not
running during the apply, reapply the palette in Noctalia.
Verify `NoctaliaQtEngine.colors` exists in the XDG data `color-schemes`
directory before opening Qt apps. The template updates only
QtEngine's scheme selection and refreshes its config after rendering so
running Qt apps can reload the palette.

To opt out, add this to an unmanaged `~/.config/noctalia/zz-local.toml`:

```toml
[theme.templates.user.qtengine]
enabled = false
```

Then restore the previous `theme.colorScheme` without discarding unrelated
QtEngine settings.

### GTK accent

GTK3 and non-libadwaita GTK4 applications follow the palette through
Noctalia's builtin `gtk3` and `gtk4` templates, which write
`~/.config/gtk-3.0/noctalia.css` and `~/.config/gtk-4.0/noctalia.css` and make
`gtk.css` import them. GTK reads those files when an application starts, so a
running GTK application keeps its colors until it restarts, unless the
`gtk4-live` template's hook can pulse it: that hook briefly borrows the
reduced-motion preference so GTK 4.22+ reparses the imports, and persisting
the previous value lets the next run repair a pulse that was killed halfway.

libadwaita applications take their accent from the settings portal instead,
which exposes `org.gnome.desktop.interface accent-color` as one of nine fixed
colors. The `gtk-accent` template renders the palette primary and its hook
writes the closest named accent with `gsettings`; neutral colors map to
`slate`. The accent therefore approximates the palette rather than matching
it exactly. The hook leaves the key alone when `gsettings` or the schema is
missing, and it does not set `color-scheme`, which Noctalia owns through
`[theme].sync_color_scheme`.

### File dialogs

QtEngine's platform theme provides no native file dialog, so Qt apps fall
back to `QFileDialog`, which ignores `kdeglobals`. The dotfiles hook sets
`misc.dialogTheme = "kde"` in `~/.config/qtengine/config.json`; Qt apps then
use the KDE platform theme's `KFileWidget`, which reads
`[KFileDialog Settings] Show hidden files=true` from `~/.config/kdeglobals`.
Kate, KWrite, and other Qt apps show hidden files by default.

To change it manually, toggle **Show Hidden Files** in the dialog's Options
menu (the gear button), or edit both `misc.dialogTheme` and
`[KFileDialog Settings] Show hidden files`. Restart running Qt apps after
changing the dialog theme.

The dotfiles also set GTK's `org.gtk.Settings.FileChooser show-hidden` to
`true` for choosers that honor that schema. Niri routes portal file requests
through KDE first, with GTK as a fallback.

KDE's portal in Plasma 6.8.4 creates a `QFileDialog` for ordinary
folder-only requests, such as Vivaldi's CSS UI Mods folder picker. QtEngine
intentionally does not delegate native dialogs from portal processes, so
this picker falls back to Qt's dialog and the KDE hidden-files setting does
not reach it. [KDE changed the portal to use `KFileWidget` directly for folder requests](https://github.com/KDE/xdg-desktop-portal-kde/commit/ffcb51a916571c0c47bcf4ddf7a80bfcff7d7ebd).
Verify the picker after the distro ships that change. Folder-only pickers
still exclude regular files, and apps with custom pickers may ignore both
desktop defaults.

### KWrite editor colors

Noctalia generates a separate `Noctalia` theme for KWrite's text area and
syntax highlighting. The theme reapply regenerates it from the current palette
while Noctalia is running; if Noctalia was not running during the apply,
reapply the palette in Noctalia. In **Settings > Configure KWrite > Color
Themes**, choose **Noctalia** as the default theme instead of Automatic
Selection. Reopen KWrite after palette changes to pick up the regenerated
theme.

To opt out, switch KWrite back to **Automatic Selection** first, then set
`enabled = false` under `[theme.templates.user.kwrite]` in your unmanaged
`~/.config/noctalia/zz-local.toml`. You can then remove `noctalia.theme`
from `org.kde.syntax-highlighting/themes/` in your XDG data directory.

### Browser colors

Noctalia renders the palette's secondary color into
`color-schemes/chromium.json`. The `chromium-colors` hook then writes that
color into the `color.json` policy file of each installed Chromium-family
browser and asks running browsers to reload their policy. `02_browser_theme.sh`
in the nlzOS installer creates those policy files and hands them to the
desktop user, so palette changes need no elevation; a browser the installer
did not prepare is skipped.

Chromium, Chrome, and Brave apply the color. Vivaldi does not support
`BrowserThemeColor` at all; its palette sync is the `vivaldi-live`
template and UI mod described under "Vivaldi".

### Brave Origin

Brave Origin uses `BrowserThemeColor` for its browser UI. The installer
also force-installs the nlzOS extension that replaces Brave's stock new-tab
page and widgets with a minimal search page. The `chromium-colors` hook publishes
Noctalia's exact surface color to `nlzos-newtab-color.json` before the
browser policy refresh. The extension listens for managed storage changes,
so open new tabs update without navigation or a browser restart. Nothing
writes Brave's profile preferences.

Static privacy policies disable Rewards, Wallet, VPN, Leo, News, Talk, P3A,
stats, and Web Discovery. The nlzOS installer writes
`/etc/brave/policies/managed/brave-privacy.json` as root and owns it; the
dotfiles never write it. Check `brave://policy` for the active set.

## Niri

Under `~/.config/niri/`, `config.kdl` loads the managed `conf.d/` fragments,
including the German keyboard layout and shared navigation and app
shortcuts. Niri starts Noctalia and opens its launcher with `Mod+Space`.
There is no unmanaged `custom/` fragment include. Personal shortcuts and
displays must be changed in the source `conf.d/` fragments and applied
through chezmoi.

The shared Noctalia shortcuts use `Mod+Shift+L` to lock and `Mod+Shift+Z`
for the clipboard. Print captures the focused window, Shift+Print the
focused screen, and Ctrl+Print a selected region; capture requires
supported compositor protocols.
Hardware volume, mute, microphone mute, media playback/track, and
brightness keys are available while locked; clipboard and screenshots are
not. Media keys target an MPRIS player, and brightness depends on supported
hardware and permissions. These shortcuts do not configure idle, suspend,
or DDC/CI.

The Niri-specific portal preferences select KDE for file choosing, GNOME
for screen casting, GTK for access and notifications, and GNOME Keyring for
secrets. Screen casting requires the appropriate Niri session environment
and PipeWire. Backend preferences do not guarantee runtime fallback,
RemoteDesktop, or remote input. KDE portal dependencies do not mean a
Plasma desktop is started. GNOME Keyring is the selected secret service;
the KWallet bridge setting disables KSecretD rather than migrating existing
wallets.

## Fonts

Nerdwand Mono is a shared default for apps such as Noctalia and Kitty.
On Linux, including during bootstrap, the hook reuses a system or user copy.
Otherwise, it installs the latest upstream TTFs into
`${XDG_DATA_HOME:-$HOME/.local/share}/fonts/nerdwand-mono`, without sudo,
when `curl`, `unzip`, and Fontconfig are available. Old user copies are not
removed and may still be selected.
Check the selected file with
`fc-match -f '%{file}\n' 'Nerdwand Mono'`.

On Linux, the automatic desktop font hook sets GSettings, GTK 3/4, and
QtEngine font families where supported, without replacing existing themes
or font sizes. Once Nerdwand Mono is available, the hook checks GTK and Qt
independently. GTK integration needs `gsettings`, the GNOME desktop schema,
and a usable user D-Bus; Qt integration needs QtEngine and `jq`. Missing
prerequisites skip only the affected integration. Qt applications need
QtEngine selected in their session to use its settings. The public
Fontconfig file prefers Nerdwand Mono for generic `monospace` requests
while retaining fallback fonts. Alacritty and Kitty set the font explicitly.
These are per-user settings and do not change the greeter.

Shell, prompt, Kitty and Fastfetch settings can be used independently of
Niri and Noctalia. Review the desktop-wide environment file before applying
it on other desktops. Generated themes, machine-specific state and secrets
stay outside the repo.

## Wallpapers

`~/Pictures/Wallpapers` is kept in step with the release set from
[noeltz/wallpapers](https://github.com/noeltz/wallpapers). The hook runs on every
apply because a new release is external state that no managed file describes,
but the check is one HTTPS redirect: the archive is downloaded only when the
release tag differs from the one recorded in
`~/.local/state/nlzos-wallpapers/release`, or when the directory no longer
holds a wallpaper at all. A repeat apply costs about a third of a second.

Files are added or overwritten by name and never deleted, so personal
wallpapers survive, and the release's own directory layout is flattened.
Nothing is selected: the bundled `default-bg.jpg` stays the default until you
pick another in Noctalia. Missing tools skip the refresh. Download, extraction
and filesystem failures warn without stopping the apply. A partial copy can
leave some new images in place, but the release marker is replaced atomically
only after the whole copy succeeds. To force a
re-fetch, remove the state file; `DOTFILES_PROFILE=bootstrap` runs the same
hook, so a fresh install gets the set in one pass.

## Cursor

Breeze Dark (`breeze_cursors`) is the pointer everywhere, at size 24. It is a
static choice, not derived from the palette: switching between light and dark
changes the colour scheme, GTK theme and palette, and leaves the cursor alone.
The installed light variant is `Breeze_Light`; changing it is a one-line edit in
`conf.d/miscellaneous.kdl` plus the environment file.

Wayland has no global cursor setting, so the same name appears in every place
something reads it:

| Reader | Set in |
|---|---|
| Niri's own cursor, and processes Niri spawns | `conf.d/miscellaneous.kdl`: `cursor { xcursor-theme ... }` and `environment { XCURSOR_THEME ... }` |
| Apps started by the systemd user session | `environment.d/60-nlzos.conf` (`XCURSOR_THEME`, `XCURSOR_SIZE`) |
| GTK4 and libadwaita, including flatpak apps through the settings portal | the `set-cursor-theme` hook: `org.gnome.desktop.interface cursor-theme` and `cursor-size` |
| GTK3 | the same hook, in the existing `gtk-3.0/settings.ini` cursor keys |
| X11 and XWayland clients | `~/.icons/default/index.theme`, which inherits `breeze_cursors` |
| Flatpak sandboxes | the same hook: `flatpak override --user` with the two environment variables and `/usr/share/icons:ro`, because the sandbox sees neither the theme directory nor the session environment |

`XCURSOR_THEME` is fixed when the session starts, so a change to it takes
effect at the next login; the compositor picks up `xcursor-theme` on reload,
and running applications keep the cursor they loaded until they restart.

## File associations

Chezmoi manages the entire `~/.config/mimeapps.list` from
`dot_config/mimeapps.list`. It prefers Vivaldi for web links and HTML
(Firefox is the fallback), KWrite for text and source files, Okular for PDF
and supported ebooks, Dolphin for folders, Gwenview for images, Ark for
archives, Audacious for audio, and Haruna for video with mpv as an
alternative. `Mod+B` also launches Vivaldi.

Back up any existing `mimeapps.list` before the first apply and inspect
`chezmoi diff`. Port any preferences you want to keep into the source file,
then run `chezmoi apply`. Change future defaults in the source file too:
reapplying can overwrite changes made in desktop settings. To roll back,
stop managing the target with `chezmoi forget ~/.config/mimeapps.list` and
restore your backup.

After applying, check with `xdg-mime query default text/plain` or
`gio mime application/pdf`, and open a web link, `.txt` file, and PDF from
the desktop. If the results disagree, check for a desktop-specific file such
as `~/.config/niri-mimeapps.list` that can take precedence.

## Vivaldi

Chezmoi deploys two user-level helpers only when the Vivaldi package is
present: `~/.local/bin/vivaldi-stable` adds `--ozone-platform=wayland` for
terminal and other bare-name launches, and
`~/.local/share/applications/vivaldi-stable.desktop` adds the same flag to
the packaged entry so launcher and link launches stay native instead of
using XWayland. Both are skipped when `/usr/bin/vivaldi-stable` is absent.

The nlzOS installer owns the browser: `02_vivaldi.sh` installs the official
RPM, and the package's post-install script adds Vivaldi's own update
repository. These dotfiles manage no Vivaldi policies; the browser is
configured in its own settings.

### Live palette sync

Vivaldi reads its native theme from `Preferences` only at startup, ignores
Chromium's `BrowserThemeColor` policy, and does not repaint from
`chrome.storage` or `Preferences` writes (measured on Vivaldi 8.3). The one
API that repaints the running chrome is Vivaldi's native theme import, so
that is what the stack drives:

- The `vivaldi-live` Noctalia template renders the palette into
  `~/.config/vivaldi-mods/noctalia-palette.css` (custom properties).
- Its hook packs the same colors into a Vivaldi theme archive and embeds it
  base64 as `--nlz-zip` in `noctalia-import.css`, next to the palette.
- `~/.local/share/vivaldi-mods/nlzos-theme.js`, copied by the installer's
  root service from the user's staging directory and injected into Vivaldi's
  `window.html` by the nlzOS installer, polls the served CSS-mods file, once
  a second while the payload changes and every five seconds once it settles,
  and calls `vivaldi.themePrivate.import` when the embedded zip
  changed, plus twice at every window start (the startup pair beats
  Vivaldi's own store load). Vivaldi asks to confirm an imported theme
  update with a modal **Theme Preview** that reverts the colors when it
  expires; the mod clicks its **Update** button automatically. The import
  repaints but does not persist, so the mod also writes the stored theme
  via `vivaldi.prefs` for the next cold start. The chrome repaints while
  the browser runs: no restart, no clicks, no dialogs.
- `colorWindowBg` paints the window background behind the transparent
  toolbars, so the palette maps it to `surface` like `colorBg`; mapping it
  to `surface_dim` made the chrome look darker than themed content pages.
- Diagnostics: `window.__nlzosTheme` in the `vivaldi://inspect` console of
  any window shows tick count, last result, and recent errors.

One-time setup, which no script can perform for you:

1. Enable **Allow for using CSS modifications** in `vivaldi://experiments`.
2. Settings → Appearance → Custom UI Modifications → select
   `~/.config/vivaldi-mods`.
3. Restart Vivaldi once.

nlzOS seeds both settings before the first start, so on a fresh system no
manual step is needed. Only if Vivaldi was already running when the
installer ran do you still set them once by hand; rerunning nlzOS while
Vivaldi is quit also fixes it.

nlzOS `07_vivaldi_mods.sh` maintains the injection: a systemd path unit
re-applies it whenever a Vivaldi update replaces `window.html` or chezmoi
updates the mod script. Web page content is not themed. Cold start stays
covered by the community `vivaldi` template, which writes the theme into
`Preferences` while Vivaldi is closed; the mod shares its theme id, so both
writers update one Noctalia theme. The mod relies on Vivaldi's private
`themePrivate` API and the CSS-mods data URL, validated against Vivaldi
8.3.1; a future major version may need it adjusted.

### Start Page and search defaults

The installer seeds a search-only Start Page: widgets, navigation
shortcuts and add buttons are disabled in `Preferences`, the search field
stays, and `~/.config/vivaldi-mods/nlzos-ntp.css` hides the speed dial grid
(the only part without a preference). Seeded values are written only when
absent, so later adjustments in Quick Settings survive reruns.

Search-engine GUIDs are generated per profile, so the Google default is set
once by `nlzos-theme.js` on first start — for both the address bar and the
Start Page search field — and recorded in `chrome.storage.local`; engine
changes made afterwards are never overridden.

## Shell

### Bash

`~/.bashrc` uses the shared two-line Starship prompt when available and a
small ANSI prompt otherwise. Both use the terminal palette; `NO_COLOR`
or `TERM=dumb` selects a plain prompt. The file only affects interactive
Bash and doesn't change the default shell. Put local aliases and overrides
in `~/.config/bash/local.bash`.

### Zsh and Starship

Zsh uses Micro as `EDITOR` when it is unset or empty, including in terminals
launched from Niri. An explicit `EDITOR` is preserved, and tools that honor
an inherited `VISUAL` can still prefer it. Zsh initializes Starship without
overriding `STARSHIP_CONFIG`.

Kitty launches interactive Zsh without changing the account login shell.
The prompt lives in `~/.config/starship.toml`; personal aliases or
keybindings can go in unmanaged `~/.config/zsh/local.zsh`. With `fzf`
installed, Ctrl+T inserts selected files into the current command, and
Alt+C jumps to a directory. For example, type `python ` or `bash ` and press
Ctrl+T to pick a script. Both pickers search below the current directory and
use a compact list. They use `fd` when available (respecting its ignore
rules), or `find` otherwise. With zoxide installed, `z` jumps to familiar
directories and `zi` lets you pick one interactively. Approve a project's
`.envrc` yourself with `direnv allow` only after reviewing it.

### Sheldon plugins

After applying the dotfiles, run `~/.local/bin/nlzos-zsh-setup` once if you
want the plugins. It fetches the latest commits from their upstream default
branches and generates two local shell scripts for Zsh to load at startup.
Open a fresh Zsh shell to load them. Run setup again to update the plugins,
apply changes to `plugins.toml`, or rebuild after clearing Sheldon's data or
Zsh's cache. Zsh reads the generated scripts directly, so opening a terminal
requires no Sheldon process or network access. The shell and Starship also
work before plugin setup.

### Completion and pickers

The bundle adds extra completions before Zsh initializes its completion
system. With `fzf` installed, type `cd ` or `cd path/` and press Tab for a
compact, searchable list of matching directories. Use the arrow keys or
type to filter, then press Enter to insert the selection. Without `fzf`,
Tab uses Zsh's native completion menu. Autosuggestions and command
highlighting load once the interactive line editor is idle. Zsh audits
completion directories on startup and reuses a compiled completion dump.
History and generated files use XDG state and cache directories.

### Prompt

The prompt shows a shortened path and Git branch, with counts for changes
when present. Slow commands and failures add their duration or exit code
only when relevant. The hostname appears over SSH. Active Python virtual
environments, non-base Conda environments, and loaded direnv projects add
short labels. Starship uses terminal colors. The shell caches Starship's
initialization script and refreshes it when the executable changes.
`STARSHIP_CONFIG` still takes precedence when set.

## Personal tools

Proton Pass CLI is not part of the nlzOS bootstrap. On a normal apply with
`personal = true`, a run-once hook skips an existing `~/.local/bin/pass-cli`
or downloads and runs Proton's official installer over HTTPS. It installs
only the CLI into `~/.local/bin`, without sudo. Chezmoi does not deploy the
installer hook as a command on your PATH.

A second personal hook checks `pass-cli info` and, if there is no usable
session, offers browser login from an interactive terminal. Open the URL
shown by the CLI and enter any Pass-specific password at its prompt. The
hook uses no stored credentials or tokens, and skips login without a
terminal. Declining or a failed login does not stop the apply. It runs on
change, not on every apply, so declining is not re-prompted each time. To
retry outside chezmoi, run `pass-cli login`, then `pass-cli info`.

If `gh` and `git` are available, the next personal hook sets up GitHub. It
reuses an existing `github.com` login or reads the `password` field of
`personal` → `github-pat` from an authenticated Proton Pass session and
passes the token to `gh` over stdin. `gh` controls where the login is saved;
it can fall back to its local config if the system credential store is
unavailable. The hook skips if `GH_TOKEN` or `GITHUB_TOKEN` is already set, and
in that case git gets no helper from here.

Authenticating `gh` does not configure `git`. The hook therefore also runs
`gh auth setup-git`, which installs `credential.https://github.com.helper`, the
link that lets `git push` over HTTPS use the stored token. Without it git falls
back to its own prompt for a username and password, and GitHub rejects password
authentication for git operations. It then updates global Git `user.name` and
`user.email` from the account, using GitHub's ID-based noreply address. This
hook runs on every apply, because `gh` being logged in and `git` having a
helper are two separate pieces of state and a skipped run can leave either
missing; it is silent and does not rewrite the config when both are already
right. Failures do not stop the apply.

## How the nlzOS installer uses this repo

The [nlzOS post-installer](https://github.com/noeltz/nlzOS) uses the latest
default branch. It applies the same public CLI and desktop defaults and
applicable hooks once per installer run, even on a CLI-only install, because
bootstrap uses a temporary chezmoi state; every hook is therefore eligible
there rather than only the ones an ordinary apply would re-run. It
overwrites managed files without deleting unrelated files, then discards
the temporary checkout and state. It skips users who already have a source
directory. Personal additions are never applied by bootstrap. The installer
sets `DOTFILES_PROFILE=bootstrap` to enforce that boundary even if personal
mode is enabled. Re-running the installer does not disconnect or apply an
existing chezmoi checkout.

Installer and dotfiles releases must be coordinated: bootstrap fetches the
latest default branch, not a local checkout.

## Notes for existing setups

If you already use Dux, stop DMS and remove its startup wiring (such as a
Niri or systemd autostart entry) before applying the new Niri config.
Chezmoi does not disable services or delete existing Dux files or state;
those are left for manual cleanup.