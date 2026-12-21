# GTK4 live palette reload

Noctalia's built-in GTK4 template still owns `gtk-4.0/noctalia.css`. This
user template tracks the palette fields used by the built-in template so
its post-hook runs after a palette update. Before pulsing, the hook mirrors
Noctalia's GTK4 CSS and companion imports into the sandbox config of each
installed app in `flatpaks`. It does not change Flatpak permissions or
replace unrelated `gtk.css` files. Add managed GTK Flatpak IDs to that list,
not unlisted local apps. A new mirror or changed CSS triggers a pulse;
unchanged `templates-apply` runs do not.

GTK 4.22+ reparses user CSS imports when its reduced-motion CSS media
preference changes. The hook temporarily requests reduced motion, waits
for the Settings portal to report it, then restores the previous dconf
setting. That value is written to the hook's runtime state before the
request, so a run killed before it restores is repaired on its next start
instead of adopting `reduce` as the user's choice. It never turns reduced
motion off for someone who already chose it. It does not change the GTK
theme, icons, contrast or light/dark mode. Applications may briefly
suppress animations. The portal acknowledgement confirms publication, not
that every running application handled it.

This does not cover GTK3 or runtimes without the relevant GTK4 and portal
support. To verify manually, keep Impression open in one light/dark mode,
switch between wallpapers with different colors, and check that both the
surface and accent update in the same process, without a scheme flash.
Repeat the test with Flatseal (or another listed app) using its sandbox
stylesheet. If the app was already open when it first received the CSS,
close and reopen it once before testing: GTK only registers the user CSS
source on startup. Also check that reduced motion is restored.
