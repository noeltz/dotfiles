# Dependencies by execution phase

## Rules

- **Before apply:** the Linux Nerdwand hook checks for the Regular face, then uses `curl`, `unzip`, and `fc-cache`. **After apply:** the Linux desktop-bootstrap hook needs GSettings with the GNOME interface schema and a usable D-Bus session (or `dbus-run-session`), updates GTK 3/4 settings, and uses `jq` for QtEngine.
- **Explicit setup:** `nlzos-zsh-setup` needs Sheldon and Zsh and resolves two revision-pinned GitHub plugins. The optional personal Proton Pass wrapper needs `curl`, `jq`, and Bash; it runs the vendor installer only when invoked manually.
- **Interactive startup:** guard optional `fzf`, `zoxide`, `direnv`, Starship, and `eza`. The `fzf` integration also needs terminal stdin, ZLE, and the distro's key-bindings script. Keep the plain prompt fallback and default `EDITOR` to Micro if unset or empty. Kitty launches Zsh without changing the account shell.
- **Desktop runtime:** Niri app binds require installed commands; DMS binds call IPC and rely on externally packaged DMS startup. The Dux Search unit calls `/usr/bin/dsearch serve` and relates its lifecycle to `niri.service`; it has no `[Install]` section or activation wiring here. The DMS file-search bind opens the UI, not the service.

## Examples

### Optional prompt with a fallback

`dot_config/zsh/integrations.zsh` checks for the tool before running it.

```zsh
if (( $+commands[starship] )); then
    eval "$(starship init zsh)"
else
    PROMPT='%~ %# '
fi
```

### Declare, rather than infer, service dependencies

`dot_config/systemd/user/dsearch.service.tmpl` orders the service after Niri and ties its lifecycle to it without starting it.

```ini
PartOf=niri.service
After=niri.service

[Service]
Type=simple
ExecStart=/usr/bin/dsearch serve
```

## Anti-patterns

### Treating runtime edges as installed packages or enabled services

There is no package allowlist or import graph. A managed unit, a bind that spawns a tool, and README statements about the external post-installer are not evidence of installed dependencies, activation, or a functioning session.

In `dot_config/systemd/user/dsearch.service.tmpl`, the following ordering edge is not an activation instruction:

```ini
After=niri.service
```
