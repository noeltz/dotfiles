# Architecture

## Overview

This repository is the chezmoi source for reusable nlzOS user settings. It can
be used independently; the [nlzOS post-installer](https://github.com/noeltz/nlzOS)
is maintained separately and consumes these files as its bootstrap payload.

## Stack and source layout

There is no application build or package manifest. Chezmoi deploys native app
configuration (TOML, KDL, JSON/JSONC, and service/config files), renders Go
templates, and runs shell hooks. Runtime tools are installed separately.

| Source | Responsibility |
| --- | --- |
| [`.chezmoiignore.tmpl`](.chezmoiignore.tmpl) | Platform and profile selection; excludes repository documentation. |
| [`dot_zshrc`](dot_zshrc), [`dot_config/zsh/`](dot_config/zsh/), [`dot_config/sheldon/`](dot_config/sheldon/) | Interactive Zsh entry point, shell fragments, and pinned plugin definitions. |
| [`dot_config/niri/`](dot_config/niri/), [`dot_config/dms/`](dot_config/dms/), [`dot_config/environment.d/`](dot_config/environment.d/) | Niri session defaults, DMS font drop-in, and session environment. |
| [`dot_config/alacritty/`](dot_config/alacritty/), [`dot_config/kitty/`](dot_config/kitty/), [`dot_config/fastfetch/`](dot_config/fastfetch/) | Terminal settings and system summary. |
| [`dot_config/matugen/`](dot_config/matugen/), [`dot_config/micro/`](dot_config/micro/), [`dot_config/starship.toml`](dot_config/starship.toml) | Theme generation, editor settings, and prompt defaults. |
| [`dot_config/dsearch/`](dot_config/dsearch/), [`dot_config/systemd/user/`](dot_config/systemd/user/) | Dux Search config and user service definition. |
| [`dot_local/bin/`](dot_local/bin/) | Explicitly invoked setup commands, including opt-in personal tools. |
| [`.chezmoiscripts/run_before_install-nerdwand-mono.sh`](.chezmoiscripts/run_before_install-nerdwand-mono.sh), [`.chezmoiscripts/run_after_set-desktop-fonts.sh`](.chezmoiscripts/run_after_set-desktop-fonts.sh) | Apply-time font installation and desktop font settings. |

## Deployment and configuration

- Chezmoi maps `dot_config/` to `~/.config/`, `dot_zshrc` to `~/.zshrc`, and
  `dot_local/bin/` to `~/.local/bin/`. The ignore template matches destination
  names, not source names. The `.chezmoiscripts/run_*` files are hooks, not installed commands.
- Ordinary use gets public settings for the platform. Outside bootstrap,
  `[data] nlzosPersonal = true` opts into `~/.local/bin/nlzos-personal/`.
  The Proton Pass wrapper there downloads and runs the vendor installer only
  if explicitly invoked.
- `NLZOS_DOTFILES_PROFILE=bootstrap` excludes personal files, and `NLZOS_CLI=1`
  and `NLZOS_DESKTOP=1` enable the respective lists in `.chezmoiignore.tmpl`.
  The desktop list is Linux-only; Kitty is gated only in bootstrap. Micro
  settings are not in either list. The installer uses a temporary checkout
  rather than setting up a permanent chezmoi source (see [README](README.md)).
- The Linux before-apply hook downloads Nerdwand Mono if absent and refreshes
  the font cache. The after-apply hook runs only for Linux desktop bootstrap;
  it updates GSettings and the user's GTK 3/4 and QtEngine font settings.
- The Dux Search template points at `.chezmoi.homeDir` and disables HTTP.
  Deploying its user unit does not enable it. Before enabling it, verify that
  the installed Dux Search version interprets `text_extensions = []` as
  filename-only indexing, as noted in [`config.toml.tmpl`](dot_config/dsearch/config.toml.tmpl).

## Runtime data flow

- **Shell:** [`dot_zshrc`](dot_zshrc) sources `editing.zsh`, `integrations.zsh`,
  and unmanaged `local.zsh`, then loads the cached Sheldon bundle if readable.
  [`nlzos-zsh-setup`](dot_local/bin/executable_nlzos-zsh-setup) generates that
  bundle under `${XDG_CACHE_HOME:-$HOME/.cache}/nlzos-zsh/`. Interactive startup
  does not invoke Sheldon. Kitty starts Zsh without changing the account's
  login shell.
- **Desktop:** [`config.kdl`](dot_config/niri/config.kdl) loads managed `nlzos/`
  fragments, then optional DMS-generated `dms/` fragments, then optional
  user-owned `custom/` fragments. Alacritty and Kitty reference DMS-generated
  theme files outside this source tree.
- **Theme generation:** When DMS runs the user templates,
  [`matugen/config.toml`](dot_config/matugen/config.toml) writes a Micro
  colorscheme and a cached Starship palette, then invokes each app's `apply.sh`.
  Micro's hook updates the live `settings.json`; Starship's hook injects a
  palette into the active config (`STARSHIP_CONFIG` or a detected/fallback
  path). Both can write to destinations that chezmoi also manages. A reapply
  can restore tracked defaults without removing the separate generated files.
  The tracked Starship prompt uses literal colors, and the checkout does not
  contain the Micro `init.lua` watcher described in the README.

## Validation and application

There is no tracked test suite or CI workflow. From this checkout,
`chezmoi --source . managed` lists targets without applying them; repeat with
bootstrap flags when changing the ignore template. Use `chezmoi --source . diff`
to review destination changes before applying selected paths. See the
[README](README.md) for user setup and [CODE_STYLE.md](CODE_STYLE.md) for
syntax checks. A live apply can run hooks and change the home directory.
