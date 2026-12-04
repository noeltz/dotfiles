# Shell diagnostics and service logs

## Rules

- Use direct stderr messages for shell failures; include the command, missing tool, or key the user needs to act on. Keep routine success messages on stdout. There is no shared application logger.
- Keep user-service output routed through the service manager. Use the existing journal identifier when investigating Dux Search rather than adding an unmanaged logfile.

## Examples

### Make prerequisite failures actionable

`dot_local/bin/executable_nlzos-zsh-setup` reports which tool or input is missing.

```sh
command -v sheldon >/dev/null || { echo 'Install the sheldon RPM first.' >&2; exit 1; }
test -r "$config" || { echo "Missing plugin list: $config" >&2; exit 1; }
```

### Send service output to the journal

`dot_config/systemd/user/dsearch.service.tmpl` specifies the output channels and identifier.

```ini
StandardOutput=journal
StandardError=journal
SyslogIdentifier=dsearch
```

## Anti-patterns

### Hiding a transform error before changing live settings

`dot_config/matugen/templates/micro/apply.sh` hides `jq` diagnostics before treating every transform failure as corrupt JSON. Keep the error visible and leave the original intact rather than resetting it.

```bash
if jq '.colorscheme = "matugen"' "$json_file" >"$tmp_file" 2>/dev/null; then
```
