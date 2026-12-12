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
- 2026-12-12: Live Vivaldi palette sync is an injected UI mod
  (`~/.local/share/vivaldi-mods/nlzos-theme.js`) that writes Vivaldi's
  native theme storage keys, not CSS variable overrides: only the storage
  route repaints the running chrome reliably and survives UI refactors.
  Rejected: CDP push (Chromium 136+ ignores `--remote-debugging-port` on
  the default profile; the `vivaldi://inspect` route raises an
  approval prompt per connection) and manual ZIP import (manual step per
  change).
- 2026-12-12: The mod reads the palette from the CSS-mods URL with two
  transports (cache-busted `fetch`, fallback one-shot `<link>` +
  computed custom properties) because neither freshness nor permissions
  were spike-tested before implementation; the owner validates live on
  this machine.
- 2026-12-12: Palette sync applies only while the `Noctalia` theme is
  current, mirroring the community template's name and 8.x color mapping;
  the `chromium-colors` hook dropped its Vivaldi entries because the
  community template README (tested on 8.2) confirms Vivaldi ignores
  `BrowserThemeColor`. The `color.json` path risk noted below is resolved.

## Risks

- The storage keys (`BROWSER_COLOR_*`, `THEMES_USER` shape) and the
  `chrome://vivaldi-data/css-mods/css` endpoint are Vivaldi-private;
  evidence predates or matches 8.3 but is not yet observed live on this
  install. The mod fails safe (no writes when anything is missing or
  unresolved), so a mismatch means silent no-sync, not breakage.
  Feedback from the owner's manual test settles it.
- Vivaldi major updates can rename keys, change the theme schema, or move
  `window.html`; the mod and the nlzOS injector then need re-validation.

## Deferred

- Pre-enabling the CSS-mods experiment and folder via a `Preferences`
  edit while Vivaldi is closed (keys not yet identified) to remove the
  one-time manual setup.
- No dedicated Vivaldi NTP template; the Noctalia community `vivaldi`
  template (already enabled in `nlz-templates.toml`) covers UI theming.
