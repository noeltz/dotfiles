# nlzOS dotfiles

This repository is the chezmoi source for portable user settings shared by
nlzOS devices. It is under development and is not yet a complete desktop
configuration. Machine-specific state, generated themes, search indexes and
secrets are kept outside this repository.

The installer must verify the installed Dux Search version's handling of an
empty `text_extensions` list before enabling the search service. The template
does not enable a service by itself.

## Niri customization

Under `~/.config/niri/`, `config.kdl` loads the managed `nlzos/` defaults,
then the DMS-generated colors, layout and Alt-Tab fragments, then your
optional `custom/` fragments. Put personal shortcuts in `custom/binds.kdl`
and machine-specific displays in `custom/outputs.kdl`. For example:

```kdl
binds {
    Mod+B { spawn "firefox"; }
}
```

The installer does not manage `custom/` or `dms/`. Keep personal edits
out of `nlzos/` so they survive an explicit dotfiles reapply.

## Optional personal tools

Proton Pass CLI is not part of the nlzOS Base install. To install it, apply
these dotfiles with chezmoi, then run `install-proton-pass-cli`. The wrapper
downloads Proton's official installer over HTTPS and runs it with the target
set to `~/.local/bin`, without requiring a system-wide install or sudo.

## Zsh, Starship and Sheldon

Kitty launches interactive Zsh without changing the account login shell.
The prompt lives in `~/.config/starship.toml`; personal aliases or keybindings
can go in unmanaged `~/.config/zsh/local.zsh`. Ctrl+R searches history,
Ctrl+T picks files, and `z` jumps to familiar directories. Approve a project's
`.envrc` yourself with `direnv allow` only after reviewing it.

After applying the dotfiles, run `~/.local/bin/nlzos-zsh-setup` once to fetch
both pinned plugins and generate the local bundle, then open a fresh terminal.
Run it again after changing the plugin list or clearing the cache. Interactive
startup never invokes Sheldon; before setup, the prompt and builtin editing
still work without autosuggestions or highlighting.
