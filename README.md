# dotfiles

Pick the configs you want on each machine. The installer uses Bash 3.2+ and standard macOS or Linux commands. No GNU Stow or other package manager is required. Keep this checkout in place and install the apps separately.

```bash
git clone https://github.com/gmsandro/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

**Nothing is preselected.** Type a package name or number and press Enter. Add another the same way, or repeat a choice to remove it. Press Enter on a blank line to review the changes, then `y` to apply. Use `q` to quit.

For example, type `nvim`, press Enter, type `tmux`, then press Enter twice to review just those two. Run `./install.sh -D` for the same picker in unlink mode.

## Direct commands

Named packages skip the picker and apply immediately. Use `-n` to preview first.

```bash
./install.sh --list               # Show what's linked on this machine
./install.sh nvim                 # Link only Neovim
./install.sh -n tmux linux/btop   # Preview a selection
./install.sh -b zsh               # Back up an existing .zshrc before linking
./install.sh -D nvim              # Remove only Neovim's matching links
./install.sh -t /tmp/dotfiles-demo linux/hypr
```

Choose **one** of `ghostty` and `linux/ghostty`. They share the same destination. To switch, unlink the current variant and link the other.

```bash
./install.sh -D ghostty && ./install.sh linux/ghostty
```

## Neovim themes

Press `Space u t` in normal mode to preview Aura, Kingfisher, Nightbloom or Sandalwood with fzf-lua.
Use the arrow keys to browse, Enter to save the selection on this machine, or Esc to cancel.
Aura is the default until you choose a theme. The picker saves only the name in Neovim's state directory, so `:colorscheme` still works for temporary changes.

`Space u b` toggles light and dark backgrounds for the three local themes. Aura is dark only.
UndoTree moved to `Space u u`.

## Existing files and updates

- **Conflicts** stop a named install before it changes anything. The picker offers to back up conflicts. Use `--backup` on the command line. Backups stay next to the original path as `.bak`, `.bak.1`, and so on. To restore one, unlink the package and move the backup back.
- **Existing directories** keep their unrelated files. The installer links the missing entries inside them. On a fresh machine, it links whole app directories where possible and keeps `~/.config` shared.
- **Updates** to linked files work in both directions. Edits affect your checkout, and `git pull` updates linked configs. Rerun a package after pulling to pick up new entries in shared directories. Repeating an install leaves matching links alone.

## Moving from GNU Stow

Start with `./install.sh --list`. Existing Stow links to this checkout already work. You can use the installer to remove them without Stow.

If Stow made **all of `~/.config`** a symlink to one package, other packages will show as `blocked`. The list prints the command for your package. For example, if Neovim owns that link, run

```bash
./install.sh -D nvim && ./install.sh nvim
```

This replaces the shared directory link with a real `~/.config` containing a link to Neovim. The installer leaves an unrelated `~/.config` symlink alone.

## Adding a package

Mirror the home directory under a new folder, such as `myapp/.config/myapp/config` or `linux/myapp/.config/myapp/config`. The picker discovers both layouts automatically. Run `bash tests/install.sh` to check the installer in a temporary directory.
