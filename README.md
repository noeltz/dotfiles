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

Normal chezmoi use defaults to the **personal** profile: the shared defaults
plus personal configurations and scripts. Run `chezmoi apply` to apply all
platform-appropriate files.

The [nlzOS post-installer](https://github.com/noeltz/nlzOS) uses only the
**bootstrap** profile from the latest default branch. It applies the selected
standard CLI and desktop defaults, overwrites those files if needed, and leaves
chezmoi disconnected. It skips users who already have a source directory.
Use the normal connection steps above when you want personal extras such as
the Proton Pass helper. Applying that profile does not sign you in to anything.

On Linux, both profiles install the latest patched Nerdwand Mono TTFs into
`${XDG_DATA_HOME:-$HOME/.local/share}/fonts/nerdwand-mono` before applying
Alacritty's font setting. The first install needs `curl`, `unzip`, and
Fontconfig; subsequent applies reuse the installed font. To refresh it from
upstream, remove that font directory and apply again.

Desktop bootstrap also sets the user's GSettings, GTK 3/4, and QtEngine font
families without replacing existing themes or font sizes. DMS reads the three
font roles from `~/.config/dms/config.d/00-nlzos-fonts.json`; a later drop-in can
override them. Restart DMS and reopen applications to see the changes.

Shell, prompt, Kitty and Fastfetch settings can be used independently of Niri
and DMS. On Linux, only apply the Niri and Dux Search files if you use those
tools. Review the desktop-wide environment file before applying it on other
Linux desktops. Generated themes, machine-specific state and secrets stay
outside the repo.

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

Proton Pass CLI is not part of the nlzOS bootstrap. The personal profile
installs the executable wrapper, but does not run it. To install the CLI,
run `~/.local/bin/install-proton-pass-cli` yourself. The wrapper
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
