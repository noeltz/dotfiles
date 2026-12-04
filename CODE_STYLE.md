# Code Style

## Naming and organization

| Convention | Example |
| --- | --- |
| Use chezmoi source names for managed files. | [`dot_zshrc`](dot_zshrc) becomes `.zshrc`; [`executable_nlzos-zsh-setup`](dot_local/bin/executable_nlzos-zsh-setup) becomes `nlzos-zsh-setup`. |
| Keep machine-dependent rendering in `.tmpl` files. | [`dot_config/dsearch/config.toml.tmpl`](dot_config/dsearch/config.toml.tmpl) quotes the rendered home path with `{{ .chezmoi.homeDir \| quote }}`. |
| Name `.chezmoiscripts/` hooks by execution phase. | [`.chezmoiscripts/run_before_install-nerdwand-mono.sh`](.chezmoiscripts/run_before_install-nerdwand-mono.sh) and [`.chezmoiscripts/run_after_set-desktop-fonts.sh`](.chezmoiscripts/run_after_set-desktop-fonts.sh). |
| Use `nlzOS` in prose, `nlzos` in paths, and uppercase environment switches. | [`README.md`](README.md) and [`.chezmoiignore.tmpl`](.chezmoiignore.tmpl) use `NLZOS_DESKTOP` and the `nlzosPersonal` data key. |

- Put app defaults beneath [`dot_config/`](dot_config/), usually in an
  app-named directory. Match the formatting of the file being edited: the DMS
  [JSON drop-in](dot_config/dms/config.d/00-nlzos-fonts.json) uses two-space
  indentation and camelCase keys; [Matugen's TOML](dot_config/matugen/config.toml)
  uses both aligned and unaligned assignments.
- Keep Matugen templates and their shell hooks together in
  [`dot_config/matugen/templates/<app>/`](dot_config/matugen/templates/).
  The `.matugen` files use the theme renderer's lookup syntax, not the
  chezmoi data used in `.tmpl` files.
- Keep Niri defaults under [`dot_config/niri/nlzos/`](dot_config/niri/nlzos/)
  and split bindings by purpose. The app shortcuts in
  [`binds/apps.kdl`](dot_config/niri/nlzos/binds/apps.kdl) use readable overlay
  titles. Preserve the include order defined in [`config.kdl`](dot_config/niri/config.kdl).

## Shell, sourcing, and errors

- Follow the shebang: `.chezmoiscripts/` hooks and
  [`nlzos-zsh-setup`](dot_local/bin/executable_nlzos-zsh-setup) use `/bin/sh`
  with `set -eu`; [Matugen hooks](dot_config/matugen/templates/) and the
  [Proton Pass wrapper](dot_local/bin/nlzos-personal/executable_install-proton-pass-cli)
  use Bash with `set -euo pipefail`.
- Existing scripts use lowercase local names with underscores, four-space
  block indentation, XDG fallbacks where available, and quoted path arguments.
  For example, [`dot_zshrc`](dot_zshrc) checks readability before sourcing
  fragments and loads the bundle last so highlighting can wrap existing widgets.
- Follow the setup command's validation pattern when publishing generated shell
  code: check prerequisites, stage output in a temporary file, verify it is
  nonempty, and run `zsh -n` before replacing the cached bundle.
- Diagnostics use direct messages on stderr, not a shared logging framework.
  For example, the [desktop font hook](.chezmoiscripts/run_after_set-desktop-fonts.sh) reports
  the GSettings key it failed to persist and exits nonzero. The
  [Dux Search unit](dot_config/systemd/user/dsearch.service.tmpl) routes service
  output and errors to the journal.

## Checks

There is no tracked formatter, linter configuration, test suite, or CI.
Run checks appropriate to the files changed without executing the hooks:

```sh
sh -n .chezmoiscripts/run_before_install-nerdwand-mono.sh
bash -n dot_config/matugen/templates/micro/apply.sh
zsh -n dot_zshrc
chezmoi --source . managed
NLZOS_DOTFILES_PROFILE=bootstrap NLZOS_CLI=1 NLZOS_DESKTOP=1 chezmoi --source . managed
git diff --check
```

## Do and don't

- **Do** check profile rules against installed paths when adding a managed
  component. Add repository-only files to [`.chezmoiignore.tmpl`](.chezmoiignore.tmpl)
  if chezmoi would otherwise treat them as targets.
- **Do** distinguish source defaults from generated output when changing a
  theme or settings file. See [the runtime data flow](ARCHITECTURE.md#runtime-data-flow).
- **Don't** add machine-specific Niri settings, Zsh overrides, generated
  themes, or secrets to the managed defaults.
- **Don't** fetch plugins at shell startup or enable services as part of a
  syntax check. Use the explicit setup path and review deployment separately.
