# Arch and WSL dotfiles

GNU Stow links individual files into your home directory. Edit the linked files normally and review changes with `git diff` in this repository.

## Install

Clone into the Linux filesystem, then run these commands from the repository root. Use Bash, GNU Stow, Git and Python 3. The installer assumes the default ~/.config directory.

```bash
./install.sh arch --dry-run
./install.sh arch --plugins
```

Replace `arch` with `wsl` for WSL. Move any conflicting files to a backup outside the repository and repeat the preview. Stow refuses to overwrite existing files. Keep the checkout in place while the links are active.

Omit `--plugins` to link files only. The plugin option clones missing native Neovim plugins and tmux plugins at recorded revisions. It leaves existing checkouts alone. On a new machine run it before opening Neovim, since the config loads Telescope early. Allow network access on first launch for lazy.nvim and other dependencies.

## Packages

- Both profiles use Bash, Readline, Git, Neovim with vim.pack, tmux and Yazi. The shared Git setting selects main for new repositories. Configure your name and email separately with git config --global.
- Arch adds Kitty with its wallpaper, the Hyprland focus helper, and Yazi file openers for Neovim, Zathura, imv, mpv and Firefox. Use IosevkaTerm Nerd Font Mono and wl-clipboard for the desktop setup.
- WSL uses the shared packages and Yazi's default openers. The tmux copy helper falls back to clip.exe when wl-copy is absent. Native Windows settings are outside this installer.
- Install applications separately. Useful extras include fzf, zoxide, ripgrep, fd and bash-completion.

## Remove links

Run the Arch command only on Arch. The second command applies to both profiles. Stow keeps the source files in this checkout.

```bash
stow --no-folding -D -t "$HOME" -d arch desktop kitty yazi
stow --no-folding -D -t "$HOME" -d common bash git nvim tmux yazi
```
