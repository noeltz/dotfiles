# Deployment profiles and target groups

## Rules

- Only exact `NLZOS_DOTFILES_PROFILE=bootstrap` selects bootstrap. Otherwise deploy ordinary public defaults appropriate for the platform. Truthy `[data] nlzosPersonal` adds personal targets only outside bootstrap; it does not replace public files or run the wrapper.
- In bootstrap, `NLZOS_CLI=1` and `NLZOS_DESKTOP=1` select independent groups. The CLI group is Zsh, Sheldon, explicit Zsh setup, Fastfetch, and the root Starship config. The desktop group is Linux-only and includes Niri, DMS, Alacritty, Dux Search and its unit, session environment, and Matugen. Kitty is gated in bootstrap (including the Linux condition), but not in ordinary use.
- Micro settings and the nested Starship file are outside both groups. The Nerdwand before-hook is Linux-only regardless of switches; the desktop fonts after-hook is Linux desktop bootstrap only. Installer lifecycle and packaged DMS startup are external assumptions, not tested here.

## Examples

### Gate personal additions independently of public settings

`.chezmoiignore.tmpl` excludes the personal directory and descendants if disabled or in bootstrap.

```gotemplate
{{- $bootstrap := eq (env "NLZOS_DOTFILES_PROFILE") "bootstrap" }}
{{- if or $bootstrap (not (index . "nlzosPersonal")) }}
.local/bin/nlzos-personal
.local/bin/nlzos-personal/**
{{- end }}
```

### Check the CLI switch against the exact enabling value

The CLI exclusions in `.chezmoiignore.tmpl` apply only during bootstrap.

```gotemplate
{{- if and $bootstrap (ne (env "NLZOS_CLI") "1") }}
.zshrc
.config/fastfetch/**
.config/sheldon/**
.config/starship.toml
.config/zsh/**
.local/bin/nlzos-zsh-setup
{{- end }}
```

### Gate apply-time scripts by their own conditions

`.chezmoiignore.tmpl` uses mapped hook names and does not tie the before-hook to either feature switch.

```gotemplate
{{- if or (not $bootstrap) (ne .chezmoi.os "linux") (ne (env "NLZOS_DESKTOP") "1") }}
set-desktop-fonts.sh
{{- end }}
{{- if ne .chezmoi.os "linux" }}
install-nerdwand-mono.sh
{{- end }}
```

## Anti-patterns

### Treating an app name as the scope of a target group

The CLI exclusion below is for one destination. It leaves `.config/starship/starship.toml` managed, even when CLI bootstrap is off. Likewise, a desktop-off bootstrap still includes Micro settings. Verify actual paths rather than inferring membership from app names.

```text
.config/starship.toml
```
