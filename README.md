# Arch and WSL dotfiles

GNU Stow links individual files into your home directory. Edit the linked files normally and review changes with `git diff` in this repository.

## Restore the Sora desktop on fresh Arch

Start from a bootable Arch installation with working graphics drivers, internet, a regular user with sudo and an active login session. Use a clean home with the default XDG paths. Run from a text console before opening Firefox or starting a desktop.

With the extracted transfer archive in your home directory, run

```bash
cd ~/dotfiles
./restore-arch.sh
```

A Git clone of this revision also works. Keep the directory in place because Stow links files into it.

The script performs a full pacman upgrade and installs the packages in [setup/packages.txt](setup/packages.txt). It builds the modified Fuzzel 1.15.1 launcher from the included source and the GTK monitor from C. It puts both executables in ~/.local/bin, replacing those two generated tools on reruns. It installs Sora Minimal for SDDM and uses its wallpaper for Hyprland, the lock screen and monitor. Kitty has its own image.

It enables SDDM, NetworkManager, Bluetooth, time sync, periodic TRIM, audio, Hypridle, the clipboard watchers and three desktop widgets. Firefox gets the Sora CSS in the default profile and a system-wide policy to install Vimium and uBlock Origin. The installer sets up Codex CLI with a Sora status line for a new config. Sign in separately. A customized .bashrc or conflicting Stow target stops linking. Only an unchanged /etc/skel/.bashrc copy is automatically removed.

Reboot after installation. Choose Hyprland at login. The left Alt and Windows keys swap roles. Use physical left Alt + K for Kitty with tmux, Alt + R for the launcher and Alt + Y for Yazi. Open Neovim online and let Mason and Treesitter finish downloading language servers and parsers. Check :Mason and :checkhealth if needed.

### Save and restore workspaces

Use physical left Alt for Super with this keyboard layout.

| Shortcut | Action |
| --- | --- |
| Super + Ctrl + S | Save open windows across workspaces and all sessions on the default tmux server. |
| Super + Ctrl + R | Restore the latest save after logging in. |
| Super + Ctrl + Shift + R | Cycle display power, including while locked. |

The [session helper](arch/sora/.local/bin/sora-session) uses tmux-resurrect to restore missing sessions and reconnect Kitty windows to them. Other applications reopen on a best-effort basis. Exact tiling, unsaved work and running processes may be lost. Save documents separately before restarting.

Each manual save replaces the previous workspace snapshot. It can include terminal history. Keep `~/.local/state/sora-session/` private and outside the repository.

### Check after login

```bash
./verify-arch.py
hyprctl configerrors
systemctl --user --failed
systemctl --user is-active hypridle sora-{arch,stats,monitor} sora-clipboard@{image,text}
sora-fuzzel --version
python ~/.config/sora-monitor/stats.py --test
```

The configuration targets Hyprland 0.57 Lua and Neovim with vim.pack. Plugin revisions are recorded for native Neovim, lazy.nvim and tmux plugins. Yazi's smart-enter plugin is included. Arch packages, Firefox extensions, language servers and parsers may change over time. The widgets retain their original pixel dimensions. Adjust panel margins in setup/units for smaller screens. Some optional sensors depend on hardware.

The installer leaves partitioning, the bootloader, GPU drivers, power tuning and login credentials to the machine owner. Projects, personal files, browser data, session history, secrets and backup jobs are excluded. This is a snapshot of the original machine's desktop settings. Changes on the original machine outside the linked dotfiles need to be copied here separately.

## Link selected files only

Clone into the Linux filesystem, then run these commands from the repository root. Use Bash, GNU Stow, Git and Python 3. The installer assumes the default ~/.config directory.

```bash
./install.sh arch --dry-run
./install.sh arch --plugins
```

Replace `arch` with `wsl` for WSL. Move any conflicting files to a backup outside the repository and repeat the preview. Stow refuses to overwrite existing files. Keep the checkout in place while the links are active.

Omit `--plugins` to link files only. The plugin option clones missing native and lazy.nvim plugins and tmux plugins at recorded revisions. It leaves existing checkouts alone. On a new machine run it before opening Neovim, since the config loads Telescope early. Allow network access on first launch for lazy.nvim and other dependencies.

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
