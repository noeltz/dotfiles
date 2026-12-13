# GTK accent

libadwaita applications take their accent from the settings portal, not from
`~/.config/gtk-4.0/gtk.css`. The portal exposes
`org.gnome.desktop.interface accent-color`, an enum of nine fixed colours
(blue, teal, green, yellow, orange, red, pink, purple, slate), so the palette's
primary colour can only be approximated: the post-hook picks the named accent
closest to the palette hue and writes it with `gsettings`.

GTK3 and non-libadwaita GTK4 applications already receive the exact palette
colours through Noctalia's builtin `gtk3` and `gtk4` templates; this template
covers the libadwaita accent only.

The hook exits quietly when `gsettings`, the schema, or the `accent-color` key
is missing, so the dotfiles stay usable on systems without GNOME settings. It
does not touch `color-scheme`, which Noctalia owns through
`[theme].sync_color_scheme`.

Colours reach newly started applications. A running GTK application re-reads
neither its CSS nor the accent until it restarts, because GTK loads both at
startup.