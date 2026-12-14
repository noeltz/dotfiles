# GTK4 live palette reload

Noctalia's built-in GTK4 template still owns `gtk-4.0/noctalia.css`. This
user template tracks the palette fields used by the built-in template so
its post-hook runs after a palette update. The hook checks the actual CSS
hash to avoid repeating the pulse on unchanged `templates-apply` runs.

GTK 4.22+ reparses user CSS imports when its reduced-motion CSS media
preference changes. The hook temporarily requests reduced motion, waits
for the Settings portal to report it, then restores the previous dconf
setting. It never turns reduced motion off for someone who already chose
it. It does not change the GTK theme, icons, contrast or light/dark mode.
Applications may briefly suppress animations. The portal acknowledgement
confirms publication, not that every running application handled it.

This does not cover GTK3 or runtimes without the relevant GTK4 and portal
support. To verify manually, keep Impression open in one light/dark mode,
switch between wallpapers with different colors, and check that both the
surface and accent update in the same process, without a scheme flash.
Also check that the original reduced-motion preference is restored.
