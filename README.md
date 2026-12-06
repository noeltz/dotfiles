# Dotfiles

Reusable, chezmoi-managed user settings. You can use them on nlzOS or another
distribution without running the nlzOS installer. Install the tools you want
through your own distribution. These dotfiles do not install system packages
or enable services on their own.

## Connect to chezmoi

If you don't already have a source checkout, run:

```bash
chezmoi init https://github.com/noeltz/dotfiles.git
```

This connects the source without applying it. Review `chezmoi diff`, back up
any local edits, and start with individual files, for example
`chezmoi apply ~/.config/starship.toml`. If you already manage dotfiles from
another repo, keep that source intact and review this repo separately.

Normal chezmoi use defaults to the **public** settings for your platform.
To also manage personal additions, run `chezmoi edit-config` and add this
setting to the existing `[data]` table (or create it if absent):

```toml
[data]
nlzosPersonal = true
```

Review `chezmoi diff`, then run `chezmoi apply`. Personal additions are safe
to publish and use separate paths under `~/.local/bin/nlzos-personal/`;
they do not replace public files. Do not store secrets there.

The [nlzOS post-installer](https://github.com/noeltz/nlzOS) uses only the
**bootstrap** profile from the latest default branch. It applies the selected
public CLI and desktop defaults and applicable public hooks once per installer
run. It overwrites selected files without deleting unrelated files, then
discards the temporary checkout and state. It skips users who already have a
source directory. Personal additions are never applied by bootstrap.
New files under an included public app directory, such as Matugen templates,
do not need individual entries in `.chezmoiignore.tmpl`.

## Desktop shell selection

Fresh nlzOS desktop installs select Noctalia with
`NLZOS_DESKTOP_SHELL=noctalia` during desktop bootstrap. That selector has no
effect on CLI-only bootstrap. Ordinary Linux chezmoi use defaults to the
existing Dux (DMS) setup. To use Noctalia outside the installer, run
`chezmoi edit-config` and add this key to your existing `[data]` table (or
create it if absent):

```toml
[data]
nlzosDesktopShell = "noctalia"
```

Review `chezmoi diff` before applying. This selects dotfiles only, not a
migration: it does not install Noctalia, disable Dux services, or delete
existing Dux files or state. The Noctalia variant omits DMS, Dux Search,
and Matugen files, and Alacritty, Kitty and
Micro do not load a DMS-generated theme.

The login greeter is separate from the Noctalia shell. nlzOS configures
tuigreet through system-owned greetd settings and launches the packaged
`niri-session`. These dotfiles start Noctalia only after Niri starts; they do
not configure `/etc/greetd`.

Noctalia loads the managed `~/.config/noctalia/10-nlzos-bar.toml` automatically.
It sets a compact left bar with square-ish capsules and Nerdwand Mono for
the shell and bar. An unmanaged `90-local.toml` in the same directory can
override these defaults. GUI overrides in `~/.local/state/noctalia/settings.toml`
load last and are not managed by chezmoi.

If you already have a handwritten `bar.toml`, compare it with the managed
defaults before adopting them: it sorts later and can mask changes from this
repo. Back it up outside the Noctalia config directory and keep any intentional
differences in `90-local.toml`. Chezmoi does not remove the old file.

On Linux, both profiles install the latest patched Nerdwand Mono TTFs into
`${XDG_DATA_HOME:-$HOME/.local/share}/fonts/nerdwand-mono` before applying
Alacritty's font setting. The first install needs `curl`, `unzip`, and
Fontconfig; subsequent applies reuse the installed font. To refresh it from
upstream, remove that font directory and apply again.

Desktop bootstrap also sets the user's GSettings, GTK 3/4, and QtEngine font
families without replacing existing themes or font sizes. It prefers Nerdwand
Mono for generic `monospace` requests through Fontconfig, retaining fallback
fonts. For ordinary Linux chezmoi use, opt in by adding
`nlzosDesktopFonts = true` to your existing `[data]` table. The hook needs
`gsettings` with the GNOME desktop schemas, a session D-Bus or
`dbus-run-session`, and `jq`. Qt applications need the QtEngine platform theme
installed and selected in their session. Alacritty and Kitty set the font
explicitly. These settings are per-user and do not change the greeter.

In the Dux variant,
DMS reads the three font roles from `~/.config/dms/config.d/00-nlzos-fonts.json`;
a later drop-in can override them. Restart DMS and reopen applications to see
the changes.

In the Dux variant, ordinary Linux applies and desktop bootstrap install the bundled image at
`~/Pictures/Wallpapers/default-bg.jpg` if absent. With the default XDG state
location, chezmoi also seeds `~/.local/state/dms/session.json` if absent so
DMS can pick up the wallpaper at startup. Existing DMS session state is left
alone. Wallpaper selection belongs to DMS session state, not the
[`config.d/` settings drop-ins](https://duxlabs.dev/docs/dms/managing#drop-in-settings-files).

Shell, prompt, Kitty and Fastfetch settings can be used independently of Niri
and DMS. On Linux, only apply the Niri and Dux Search files if you use those
tools. Review the desktop-wide environment file before applying it on other
Linux desktops. Generated themes, machine-specific state and secrets stay
outside the repo.

The installer must verify the installed Dux Search version's handling of an
empty `text_extensions` list before enabling the search service. The template
does not enable a service by itself.

## Niri customization

Under `~/.config/niri/`, `config.kdl` loads the managed `nlzos/` defaults,
including the German keyboard layout and shared navigation and app shortcuts.
The Dux variant loads DMS bindings and generated fragments. The Noctalia
variant instead starts Noctalia from Niri and opens its launcher with
`Mod+Space`. Both variants load optional `custom/` fragments last. Put personal
shortcuts in `custom/binds.kdl` and machine-specific displays in
`custom/outputs.kdl`. For example:

```kdl
binds {
    Mod+B { spawn "firefox"; }
}
```

The installer does not manage `custom/` or `dms/`. Keep personal edits
out of `nlzos/` so they survive an explicit dotfiles reapply.

## Optional personal tools

Proton Pass CLI is not part of the nlzOS bootstrap. The personal profile
installs the executable wrapper, but does not run it. To install the CLI,
run `~/.local/bin/nlzos-personal/install-proton-pass-cli` yourself. The wrapper
downloads Proton's official installer over HTTPS and runs it with the target
set to `~/.local/bin`, without requiring a system-wide install or sudo.

## Zsh, Starship and Sheldon

Zsh uses Micro as `EDITOR` if unset and initializes Starship without overriding
`STARSHIP_CONFIG`. In the Dux variant, DMS can generate colors on theme changes
when user templates are enabled. The Matugen hook adds the generated palette
to the active Starship config, Micro selects `matugen` in `settings.json`,
and Alacritty and Kitty read their DMS-generated themes. Reapplying does not
overwrite the generated theme files.

Kitty launches interactive Zsh without changing the account login shell.
The prompt lives in `~/.config/starship.toml`; personal aliases or keybindings
can go in unmanaged `~/.config/zsh/local.zsh`. With `fzf` installed, Ctrl+T
inserts selected files into the current command, and Alt+C jumps to a
directory. For example, type `python ` or `bash ` and press Ctrl+T to pick a
script. Both pickers search below the current directory and use a compact
list. They use `fd` when available (respecting its ignore rules), or `find`
otherwise. With zoxide installed, `z` jumps to familiar directories and
`zi` lets you pick one interactively. Approve a project's `.envrc` yourself
with `direnv allow` only after reviewing it.

After applying the dotfiles, run `~/.local/bin/nlzos-zsh-setup` once if you
want the plugins. It fetches the latest commits from their upstream default
branches and generates two local shell scripts for Zsh to load at startup.
Open a fresh Zsh shell to load them. Run setup again to update the plugins,
apply changes to `plugins.toml`, or rebuild after clearing Sheldon’s data
or Zsh’s cache. Zsh reads the generated scripts directly, so opening a
terminal requires no Sheldon process or network access. The shell and
Starship also work before plugin setup.

The bundle adds extra completions before Zsh initializes its completion
system. With `fzf` installed, type `cd ` or `cd path/` and press Tab for a
compact, searchable list of matching directories. Use the arrow keys or
type to filter, then press Enter to insert the selection. Without `fzf`,
Tab uses Zsh's native completion menu. Autosuggestions and command
highlighting load once the interactive line editor is idle. Zsh audits
completion directories on startup and
reuses a compiled completion dump. History and generated files use XDG state
and cache directories.

The prompt shows a shortened path and Git branch, with counts for changes
when present. Slow commands and failures add their duration or exit code
only when relevant. The hostname appears over SSH. Active Python virtual
environments, non-base Conda environments, and loaded direnv projects add
short labels. Starship uses terminal colors, or Matugen colors when a theme
is active. The shell caches Starship's initialization script and
refreshes it when the executable changes. `STARSHIP_CONFIG` still takes
precedence when set.
