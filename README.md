# nlzOS dotfiles

This repository is the chezmoi source for portable user settings shared by
nlzOS devices. It is under development and is not yet a complete desktop
configuration. Machine-specific state, generated themes, search indexes and
secrets are kept outside this repository.

The installer must verify the installed Dux Search version's handling of an
empty `text_extensions` list before enabling the search service. The template
does not enable a service by itself.
