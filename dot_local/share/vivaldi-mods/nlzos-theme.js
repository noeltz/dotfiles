/*
 * nlzOS live palette sync for Vivaldi.
 *
 * Vivaldi 8.x repaints the running chrome only through its native theme
 * import (vivaldi.themePrivate.import); chrome.storage and Preferences
 * writes were verified not to trigger a repaint, and Vivaldi ignores
 * Chromium's BrowserThemeColor policy. So: the vivaldi-live Noctalia
 * template renders the palette into noctalia-palette.css, and its hook
 * embeds the same colors as a base64 theme zip (--nlz-zip) in
 * noctalia-import.css inside the CSS-mods folder. This mod polls the
 * served CSS, and re-imports whenever the embedded zip changes.
 *
 * Source of truth: dotfiles ~/.local/share/vivaldi-mods/nlzos-theme.js.
 * Injection is maintained by nlzOS /usr/local/lib/nlzos/vivaldi-inject.sh.
 * Fail-safe by design: missing palette, unconfigured mods folder, or a
 * changed private API means no imports at all.
 */
(() => {
    "use strict";

    const MODS_CSS_URL = "chrome://vivaldi-data/css-mods/css";
    // A wallpaper change settles within a few seconds; an idle window stops
    // waking once per second once consecutive polls see the same payload.
    const POLL_FAST_MS = 1000;
    const POLL_IDLE_MS = 5000;
    const ZIP_VAR = "--nlz-zip";
    // Community-template theme identity; import updates this entry in place.
    const THEME_ID = "c9d015eb-e046-45f4-8e7a-d6118a07696b";
    // [palette CSS variable, theme property] for drift detection.
    const COLORS = [
        ["--nlz-bg", "colorBg"],
        ["--nlz-fg", "colorFg"],
        ["--nlz-accent-bg", "colorAccentBg"],
        ["--nlz-highlight-bg", "colorHighlightBg"],
        ["--nlz-window-bg", "colorWindowBg"],
    ];

    // themePrivate.import repaints but does not update the stored theme
    // entry, so persist the same colors for cold start. Re-import and
    // re-persist once more shortly after window start to beat Vivaldi's
    // own store load racing the mod's first pass.
    const STARTUP_IMPORTS = 2;

    let lastZip = "";
    let startupImports = 0;
    let busy = false;
    let searchSeeded = false;

    // One-time default search engine seeding. Engine GUIDs are per-profile,
    // so this cannot be pre-seeded from files; the mod sets Google by name
    // on first start and records a marker, so later user choices are never
    // overridden.
    chrome.storage.local.get(["nlzos_search_default_seeded"], (state) => {
        searchSeeded = !!(state && state.nlzos_search_default_seeded);
    });

    async function ensureGoogleSearchDefault() {
        if (searchSeeded || typeof vivaldi === "undefined" || !vivaldi.searchEngines) return;
        try {
            const data = await vivaldi.searchEngines.getTemplateUrls();
            const google = (data.templateUrls || []).find((engine) => engine.name === "Google");
            if (!google) return;
            const defaults = vivaldi.searchEngines.DefaultType || {};
            const types = [defaults.DEFAULT_SEARCH, defaults.DEFAULT_SEARCH_FIELD].filter(Boolean);
            const needed = types.filter((type) => data[type] !== google.guid);
            if (needed.length) {
                await Promise.all(needed.map((type) => vivaldi.searchEngines.setDefault(type, google.guid)));
                console.info("nlzos-theme: Google set as default search engine");
            }
            searchSeeded = true;
            chrome.storage.local.set({ nlzos_search_default_seeded: true });
        } catch (error) {
            // Retried on the next tick; the marker stops repeats once seeded.
        }
    }

    // Diagnostics readable without DevTools console: inspect
    // window.__nlzosTheme in vivaldi://inspect or the browser console.
    const state = { started: Date.now(), ticks: 0, lastResult: "", lastZipLen: 0, errors: [] };
    window.__nlzosTheme = state;

    // Stylesheet loads bypass fetch's chrome:// restrictions, and computed
    // custom properties are readable from any loaded stylesheet. The
    // cache-busted URL re-reads the folder contents on every poll.
    function readPaletteCss() {
        return new Promise((resolve, reject) => {
            const link = document.createElement("link");
            link.rel = "stylesheet";
            const finish = (fn, value) => {
                link.remove();
                fn(value);
            };
            link.onload = () => {
                const style = getComputedStyle(document.documentElement);
                const zip = style.getPropertyValue(ZIP_VAR).trim().replace(/^"|"$/g, "");
                if (!zip) return finish(reject, new Error(ZIP_VAR + " empty"));
                const colors = {};
                for (const [cssVar] of COLORS) {
                    const value = style.getPropertyValue(cssVar).trim().toLowerCase();
                    if (!/^#[0-9a-f]{6}$/.test(value)) return finish(reject, new Error(cssVar + " unresolved"));
                    colors[cssVar] = value;
                }
                finish(resolve, { zip, colors });
            };
            link.onerror = () => finish(reject, new Error("css-mods load failed"));
            document.head.append(link);
            link.href = MODS_CSS_URL + "?ts=" + Date.now();
            setTimeout(() => finish(reject, new Error("css-mods load timeout")), 4000);
        });
    }

    function importTheme(base64) {
        const binary = atob(base64);
        const bytes = new Uint8Array(binary.length);
        for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
        return new Promise((resolve, reject) => {
            const timer = setTimeout(() => reject(new Error("import timeout")), 5000);
            try {
                vivaldi.themePrivate.import({ dataBlob: bytes.buffer }, (result) => {
                    clearTimeout(timer);
                    resolve(result);
                });
            } catch (error) {
                clearTimeout(timer);
                reject(error);
            }
        });
    }

    // Vivaldi's own store load can land after the mod's startup import and
    // leave stale colors behind; comparing the stored theme against the
    // palette lets every tick heal that drift without a browser restart.
    async function storedThemeMatchesPalette(colors) {
        const wrap = await vivaldi.prefs.get("vivaldi.themes.user");
        const theme = wrap && wrap.value && wrap.value.find((entry) => entry && entry.id === THEME_ID);
        if (!theme) return false;
        return COLORS.every(([cssVar, property]) => String(theme[property]).toLowerCase() === colors[cssVar]);
    }

    // Persist the palette as the stored Noctalia theme so a cold start
    // renders the right colors before the mod's first import.
    async function persistTheme(colors) {
        const wrap = await vivaldi.prefs.get("vivaldi.themes.user");
        const list = wrap && Array.isArray(wrap.value) ? wrap.value.map((entry) => ({ ...entry })) : [];
        const theme = list.find((entry) => entry && entry.id === THEME_ID);
        if (!theme) return;
        let changed = false;
        for (const [cssVar, property] of COLORS) {
            if (String(theme[property]).toLowerCase() !== colors[cssVar]) {
                theme[property] = colors[cssVar];
                changed = true;
            }
        }
        if (!changed) return;
        theme.version = (Number(theme.version) || 1) + 1;
        await vivaldi.prefs.set({ path: "vivaldi.themes.user", value: list });
    }

    // Vivaldi opens a modal "Theme Preview" dialog for an imported theme
    // update and reverts the colors when it expires unconfirmed. Accept it
    // automatically; the watch runs independently so a missing dialog never
    // stalls a poll tick.
    function acceptThemePreview() {
        const dialog = [...document.querySelectorAll(".modal-wrapper")]
            .find((el) => /Noctalia/.test(el.textContent || ""));
        const confirm = dialog && dialog.querySelector("input[type=submit]");
        if (confirm) confirm.click();
    }

    async function tick() {
        if (busy) return;
        busy = true;
        state.ticks++;
        try {
            await ensureGoogleSearchDefault();
            if (typeof vivaldi === "undefined" || !vivaldi.themePrivate) {
                state.lastResult = "vivaldi.themePrivate unavailable";
                return;
            }
            const palette = await readPaletteCss();
            state.lastZipLen = palette.zip.length;
            const changed = palette.zip !== lastZip;
            const startupShot = startupImports < STARTUP_IMPORTS;
            if (changed || startupShot || !(await storedThemeMatchesPalette(palette.colors))) {
                await importTheme(palette.zip);
                await persistTheme(palette.colors);
                lastZip = palette.zip;
                if (startupShot) startupImports++;
                state.lastResult = changed ? "imported" : startupShot ? "startup import" : "re-imported after drift";
                console.info("nlzos-theme: live palette imported");
            } else {
                state.lastResult = "in sync";
            }
        } catch (error) {
            // The mods folder, the served CSS, or the private API may be
            // unavailable; staying user-silent is the contract.
            state.lastResult = "error: " + (error && error.message || String(error));
            if (state.errors.length < 20) state.errors.push(state.lastResult);
        } finally {
            busy = false;
        }
    }

    // The first tick imports even matching colors, so a theme that drifted
    // (manual edit, stale Preferences) self-heals on window start. Each tick
    // schedules the next one, so the delay only has to describe idle windows.
    let pollDelay = POLL_FAST_MS;
    let idlePolls = 0;

    async function poll() {
        const before = lastZip;
        try {
            await tick();
        } catch (error) {
            // One failed tick must not stop the poller: the next round retries.
        }
        if (lastZip !== before) {
            idlePolls = 0;
            pollDelay = POLL_FAST_MS;
        } else if (++idlePolls > 1) {
            pollDelay = POLL_IDLE_MS;
        }
        setTimeout(poll, pollDelay);
    }

    setInterval(acceptThemePreview, 500);
    poll();
})();
