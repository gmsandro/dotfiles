# dotfiles

Zero-dependency symlink installer (`install.sh`) with a GNU Stow-compatible package layout.

## usage

List available packages:

```bash
./install.sh --list
```

Link only the packages you need on the current machine:

```bash
./install.sh nvim tmux zsh
./install.sh linux/ghostty linux/hypr
```

Common options:

```bash
./install.sh -n nvim          # dry run (show actions without making changes)
./install.sh -b zsh           # back up conflicting files to <file>.bak
./install.sh -f zsh           # overwrite conflicting files/symlinks
./install.sh -D nvim          # unlink a package
./install.sh -t /path nvim    # use a custom target directory (default: $HOME)
```

### using GNU Stow (optional)

The directory structure remains Stow-compatible if you still prefer `stow`:

```bash
stow -v -t $HOME <package name>

# linux packages
cd linux && stow -v -t $HOME <package name>
```
