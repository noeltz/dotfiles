# Dotfiles system overview

This repository ships reusable, chezmoi-managed nlzOS user settings. It is not the nlzOS post-installer, and ordinary use does not require the installer. Whether the installer or packaged desktop performs additional work is an external contract, not verified here.

Chezmoi maps `dot_zshrc`, `dot_config/`, and `dot_local/bin/` into the home directory, renders Go templates, and selects targets with `.chezmoiignore.tmpl`. Root font hooks run at apply time when selected; user commands and Matugen post-hooks run in different phases. The source uses POSIX shell, Bash, Zsh, TOML, KDL, JSON/JSONC, `.conf` files and a systemd user unit. There is no package manifest, framework, repository-managed database, build, CI, tracked test suite, or linter configuration.

Start with [deployment concepts](domain/concepts.md) for target selection, [layers](architecture/layers.md) for ownership, and [dependencies](stack/dependencies.md) for the phase-based runtime map. Use [validation](patterns/validation.md) before changing any deployment rule: parse shell with the matching interpreter, review `git diff --check`, and inspect `chezmoi --source . managed` under the relevant profiles. These checks do not execute hooks, verify installed-version behavior, or test a live session.
