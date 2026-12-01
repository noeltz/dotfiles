# Dotfiles

Reusable, chezmoi-managed user settings. You can use them on nlzOS or another
distribution without running the nlzOS installer. Install the tools you want
through your own distribution. These dotfiles do not install system packages
or enable services on their own.

## Connect to chezmoi

If you don't already have a source checkout, run:

```bash
chezmoi init https://github.com/noeltz/dotfiles.git
```

This connects the source without applying it. Review `chezmoi diff`, back up
any local edits, and start with individual files, for example
`chezmoi apply ~/.config/starship.toml`. If you already manage dotfiles from
another repo, keep that source intact and review this repo separately.

The [nlzOS post-setup installer](https://github.com/noeltz/nlzOS) already
connects this source and applies selected defaults from `main` on a fresh
setup. No separate `chezmoi init` is needed there.

Shell, prompt, Kitty and Fastfetch settings can be used independently of Niri
and DMS. On Linux, only apply the Niri and Dux Search files if you use those
tools. The desktop-wide environment file is opt-in: apply it with
`NLZOS_DESKTOP=1` only if you want the nlzOS Wayland, QtEngine and Plasma menu
settings. Generated themes, machine-specific state and secrets stay outside
the repo.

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
the wrapper with `NLZOS_PERSONAL_TOOLS=1 chezmoi apply ~/.local/bin/install-proton-pass-cli`,
then run `~/.local/bin/install-proton-pass-cli`. The wrapper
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
