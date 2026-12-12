/*
 * nlzOS live palette sync for Vivaldi.
 *
 * Vivaldi reads its native theme from Preferences only at startup and does
 * not support Chromium's BrowserThemeColor policy, so the Noctalia palette
 * reaches the running browser through this UI mod. It polls the CSS
 * modification folder (noctalia-palette.css, rendered by the vivaldi-live
 * Noctalia template) and writes changed colors into the browser-ui storage
 * keys Vivaldi's own theme controls use, so the chrome repaints live.
 *
 * Source of truth: dotfiles ~/.local/share/vivaldi-mods/nlzos-theme.js.
 * Injection is maintained by nlzOS /usr/local/lib/nlzos/vivaldi-inject.sh.
 * Fail-safe by design: unknown palette, missing storage, or a foreign
 * active theme means no writes at all.
 */
(() => {
    "use strict";

    // Community template's theme name and id are fixed; the mod mirrors it.
    const THEME_NAME = "Noctalia";
    const MODS_CSS_URL = "chrome://vivaldi-data/css-mods/css";
    const POLL_MS = 2000;
    const HEX = /^#[0-9a-fA-F]{6}$/;

    // [storage key, theme property, palette CSS variable]; mapping follows
    // noctalia-dev/community-templates vivaldi/settings.json (Vivaldi 8.x).
    const PALETTE = [
        ["BROWSER_COLOR_BG", "colorBg", "--nlz-bg"],
        ["BROWSER_COLOR_FG", "colorFg", "--nlz-fg"],
        ["BROWSER_COLOR_ACCENT_BG", "colorAccentBg", "--nlz-accent-bg"],
        ["BROWSER_COLOR_HIGHLIGHT_BG", "colorHighlightBg", "--nlz-highlight-bg"],
        ["BROWSER_COLOR_WINDOW_BG", "colorWindowBg", "--nlz-window-bg"],
    ];
    const STORAGE_KEYS = ["THEME_CURRENT", "THEMES_USER"].concat(PALETTE.map((entry) => entry[0]));

    function parse(text) {
        const values = {};
        for (const [, , cssVar] of PALETTE) {
            const match = text.match(new RegExp(cssVar + "\\s*:\\s*(#[0-9a-fA-F]{6})"));
            if (!match) return null;
            values[cssVar] = match[1].toLowerCase();
        }
        return values;
    }

    // Transport 1: fetch the served mod CSS directly, cache-busted so file
    // changes show up instead of the startup snapshot.
    async function readViaFetch() {
        const response = await fetch(MODS_CSS_URL + "?ts=" + Date.now(), { cache: "no-store" });
        if (!response.ok) throw new Error("css-mods fetch status " + response.status);
        const values = parse(await response.text());
        if (!values) throw new Error("palette variables not found in css-mods");
        return values;
    }

    // Transport 2: one-shot <link> with a cache-busted URL, then computed
    // custom properties. Stylesheet loads bypass fetch's cross-origin rules
    // and computed styles are readable regardless of stylesheet origin.
    function readViaLink() {
        return new Promise((resolve, reject) => {
            const link = document.createElement("link");
            link.rel = "stylesheet";
            const finish = (fn, value) => {
                link.remove();
                fn(value);
            };
            link.onload = () => {
                const style = getComputedStyle(document.documentElement);
                const values = {};
                for (const [, , cssVar] of PALETTE) {
                    const value = style.getPropertyValue(cssVar).trim().toLowerCase();
                    if (!HEX.test(value)) return finish(reject, new Error(cssVar + " unresolved"));
                    values[cssVar] = value;
                }
                finish(resolve, values);
            };
            link.onerror = () => finish(reject, new Error("css-mods link load failed"));
            document.head.append(link);
            link.href = MODS_CSS_URL + "?ts=" + Date.now();
        });
    }

    function readStorage() {
        return new Promise((resolve) => {
            try {
                chrome.storage.local.get(STORAGE_KEYS, (result) => resolve(result));
            } catch (error) {
                resolve(null);
            }
        });
    }

    function apply(ui, palette) {
        const patch = {};
        for (const [key, , cssVar] of PALETTE) {
            const current = typeof ui[key] === "string" ? ui[key].toLowerCase() : "";
            if (current !== palette[cssVar]) patch[key] = palette[cssVar];
        }

        // Keep the Noctalia theme entry in sync so the Settings UI and the
        // Preferences snapshot written on exit match the live colors.
        let themes = ui.THEMES_USER;
        const storedAsString = typeof themes === "string";
        if (storedAsString) {
            try {
                themes = JSON.parse(themes);
            } catch (error) {
                themes = [];
            }
        }
        if (Array.isArray(themes)) {
            const theme = themes.find((entry) => entry && entry.name === THEME_NAME);
            if (theme) {
                let themeChanged = false;
                for (const [, property, cssVar] of PALETTE) {
                    const current = typeof theme[property] === "string" ? theme[property].toLowerCase() : "";
                    if (current !== palette[cssVar]) {
                        theme[property] = palette[cssVar];
                        themeChanged = true;
                    }
                }
                if (themeChanged) {
                    patch.THEMES_USER = storedAsString ? JSON.stringify(themes) : themes;
                }
            }
        }

        if (Object.keys(patch).length) chrome.storage.local.set(patch);
        return Object.keys(patch).length > 0;
    }

    let readPalette = readViaFetch;
    let announced = false;
    let busy = false;

    async function tick() {
        if (busy) return;
        busy = true;
        try {
            if (typeof chrome === "undefined" || !chrome.storage || !chrome.storage.local) return;
            const ui = await readStorage();
            // Respect a manually chosen theme: sync only while Noctalia is current.
            if (!ui || ui.THEME_CURRENT !== THEME_NAME) return;
            const palette = await readPalette();
            const changed = apply(ui, palette);
            if (!announced) {
                announced = true;
                console.info(changed
                    ? "nlzos-theme: live palette sync active"
                    : "nlzos-theme: live palette sync active (already in sync)");
            }
        } catch (error) {
            // Rotate transports on failure; a permanently failing pair means
            // the mod idles without touching anything.
            readPalette = readPalette === readViaFetch ? readViaLink : readViaFetch;
        } finally {
            busy = false;
        }
    }

    setInterval(tick, POLL_MS);
    tick();
})();
