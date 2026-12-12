# dotfiles Improvements

## Decisions

- 2026-12-12: Edge helpers replaced by Vivaldi equivalents: a
  `~/.local/bin/vivaldi-stable` Wayland wrapper and a
  `vivaldi-stable.desktop` override, same pattern as Edge had. Chezmoi
  skips both when `vivaldi-stable` is absent. Published together with the
  nlzOS installer change.
- 2026-12-12: The desktop override omits `StartupWMClass` because the RPM's
  shipped entry has none and Wayland reports the app id as `Vivaldi`;
  inventing a class risks icon and startup matching mismatches.

## Risks

- `chromium-colors/apply.sh` writes
  `/etc/opt/vivaldi/policies/managed/color.json`. If Vivaldi turns out to
  read only `/etc/chromium/policies` on openSUSE, the path must change in
  both repos (installer module prepares the same directory). Unverified.

## Deferred

- No dedicated Vivaldi NTP template; the Noctalia community `vivaldi`
  template (already enabled in `nlz-templates.toml`) covers UI theming.
