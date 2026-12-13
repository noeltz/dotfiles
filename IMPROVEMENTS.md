# dotfiles Improvements

## Decisions

- 2026-12-13: `.chezmoiignore.tmpl` excludes the root `IMPROVEMENTS.md`, so the
  project ledger is no longer deployed to `$HOME`. The deployed copy was stale
  and has been removed. `AGENTS.md` is still not excluded; project instructions
  belong in this source only after adding it there too.
- 2026-12-13: chezmoi no longer deploys `~/.config/micro/settings.json`. Noctalia's
  community `micro` template writes both the colorscheme file and the
  `colorscheme` key, so a managed copy with `default` made every dotfiles apply
  strip the palette until the next template application. One writer now owns the
  file.
- 2026-12-13: Removed the second palette engine's remains: the empty
  `dot_config/matugen/` and `dot_config/dms/` source directories, the host's
  `~/.config/matugen`, `~/.config/dms`, and `matugen.micro` colorscheme, the
  DMS-era GTK files (`colors.css`, `dank-colors.css`, `window_decorations.css`,
  `assets/`, `gtk-theme.dms-backup`), and their imports in both `gtk.css`
  files. Those imports pulled static DMS-era colours into every GTK app and
  contradicted the single-palette rule; Noctalia's `noctalia.css` import is the
  only one left.
- 2026-12-13: libadwaita accent closed through the settings portal.
  `templates/gtk-accent` renders the palette primary and its hook sets
  `org.gnome.desktop.interface accent-color`, because libadwaita apps take
  their accent from that enum (nine names, read through
  `xdg-desktop-portal`) and ignore `gtk-4.0` CSS. The palette colour is mapped
  to the nearest hue, and neutrals map to `slate`. Rejected: relying on the
  `@define-color accent_*` values Noctalia already writes, which libadwaita
  does not use for its accent; and a custom portal backend, which is far
  larger than the gap.
- 2026-12-13: Removed the inert `gtkreload` user template. GTK reads its CSS
  when a process starts and Noctalia's builtin `gtk` apply script only appends
  the import and selects the `adw-gtk3` variant, so no helper can repaint a
  running GTK application.

- 2026-12-12: Edge helpers replaced by Vivaldi equivalents: a
  `~/.local/bin/vivaldi-stable` Wayland wrapper and a
  `vivaldi-stable.desktop` override, same pattern as Edge had. Chezmoi
  skips both when `vivaldi-stable` is absent. Published together with the
  nlzOS installer change.
- 2026-12-12: The desktop override omits `StartupWMClass` because the RPM's
  shipped entry has none and Wayland reports the app id as `Vivaldi`;
  inventing a class risks icon and startup matching mismatches.
- 2026-12-12: Live palette sync drives `vivaldi.themePrivate.import` from
  an injected UI mod, with the theme zip embedded base64 in the CSS-mods
  folder and a stored-theme-vs-palette drift check per tick. Mechanism
  verified at runtime on Vivaldi 8.3.1 (live re-import repaints; startup
  drift self-heals). Rejected after measurement: `chrome.storage.local`
  color keys (empty in 8.x; the old modding route predates the 6.2 UI
  rewrite), `vivaldi.prefs.set` (persists but never repaints), the
  `BrowserThemeColor` policy (unsupported by Vivaldi), CDP push on the
  default profile (Chromium 136+ ignores the flag; the `vivaldi://inspect`
  route prompts per connection), and manual ZIP import (a click per
  change).
- 2026-12-12: Transport is the cache-busted `<link>` reload of
  `chrome://vivaldi-data/css-mods/css` (freshness measured); `fetch()` on
  that URL is blocked and was dropped. The mod publishes
  `window.__nlzosTheme` diagnostics because the silent fail-safe design
  made the first field report undiagnosable.
- 2026-12-12: Start Page predefined as search-only. Preferences cover
  widgets (`vivaldi.dashboard.widgets=[]`), navigation hiding, navigation
  shortcuts off, add buttons off; the speed dial grid has no preference
  (checked in `prefs_definitions.json`), so `nlzos-ntp.css` hides it in the
  CSS-mods folder. Values are seeded only when absent.
- 2026-12-12: Google as default search: `default_search_provider_data`
  in Preferences is accepted but does not change the effective default, and
  engine GUIDs (`default_search_provider.guid`) are per-profile, so neither
  can be seeded pre-start. `nlzos-theme.js` sets both the browser and Start
  Page search defaults to Google by name on first start and records a
  marker in `chrome.storage.local`; later user choices stand. Verified on a
  seeded profile: address bar and Start Page report Google via
  `vivaldi.searchEngines`.
- 2026-12-12: `colorWindowBg` paints the `#browser` window background behind
  the transparent toolbars (proven by importing a theme with a distinctive
  window color); it is not exposed as a CSS variable. Mapping it to
  `surface_dim` made the chrome read darker than themed content, so the
  palette maps it to `surface`, same as `colorBg`. Rejected alternatives:
  `surface_container_low` (still darker than content) and dropping the
  field (changes Vivaldi's default window shading).
- 2026-12-12: `themePrivate.import` repaints live but does not update
  `vivaldi.themes.user`; measured on 8.3.1. The mod therefore persists the
  same colors with `vivaldi.prefs.set` after each import, and imports twice
  right after window start to beat Vivaldi's own store load. Without the
  persistence the drift check re-imported every tick; with it the steady
  state is "in sync".
- 2026-12-12: Latency measured after the theme-preview fix: Noctalia's
  wallpaper palette extraction ~0.4 s, full template re-apply ~0.25 s, the
  community vivaldi hook ~0.22 s, the vivaldi-live hook ~0.1 s. The mod's
  poll was the largest controllable term; halved it to 1 s (measured
  hook-to-repaint 0.14-1.12 s) and made the preview auto-accept a
  non-blocking watch (every 500 ms) so a missing dialog can no longer
  stall ticks for 6 s, which was the >5 s case.
- 2026-12-12: `themePrivate.import` of an existing theme shows Vivaldi's
  modal **Theme Preview** ("updated theme, would you like to install and
  apply?") which reverts the colors when its ~30 s countdown expires. The
  mod auto-accepts it by clicking the modal's `input[type=submit]` when the
  dialog text names the Noctalia theme; other theme imports are left
  alone. No API option suppresses the preview (the Settings UI calls
  `import({dataBlob})` exactly like the mod).
- 2026-12-12: The manual CSS-mod settings are no longer a user step: nlzOS
  `07_vivaldi_mods.sh` seeds the `vivaldi-css-mods@1` experiment in
  `Local State` and `vivaldi.appearance.css_ui_mods_directory` in every
  profile while Vivaldi is stopped, verified on a clean profile. The
  documented manual steps remain only as a fallback for systems where the
  installer ran while Vivaldi was open.
- 2026-12-12: The hook shares the community template's theme id
  (`c9d015eb-…`) so cold start and live import update one Noctalia theme;
  its own version counter lives under `~/.local/state/nlzos/vivaldi-live/`
  and skips writes when colors are unchanged. The `chromium-colors` hook
  dropped its Vivaldi entries (policy unsupported).

## Risks

- Noctalia drops or awaits post-hooks left over from a superseded theme
  change, and inline hooks wait behind background ones, including
  `chromium-colors` refreshing browsers with a 5 s timeout. Rapid successive
  palette changes can therefore leave a channel (accent, QtEngine, Vivaldi,
  Brave) on an older palette until the next change. Measured on Noctalia
  5.7.0: about 10 s from `theme-mode-toggle` to a settled accent. Verify hook
  results by waiting for the value to settle, not with a short fixed sleep.

- `themePrivate.import`, the `css-mods` data URL, and the theme schema are
  Vivaldi-private; validated on 8.3.1 only. A major update can break the
  import route or the anchor the `window.html` patch relies on. The mod
  fails safe (no imports on any error) and the nlzOS injector refuses to
  patch without its `</body>` anchor, so breakage means stale colors, not
  an unusable browser — but re-validation is due after major releases.
- The mods folder is shared with any user CSS mods; the `noctalia-*.css`
  names are reserved by this setup.

## Deferred

- No dedicated Vivaldi NTP template; the Noctalia community `vivaldi`
  template (already enabled in `nlz-templates.toml`) covers UI theming.
