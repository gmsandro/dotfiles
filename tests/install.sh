#!/usr/bin/env bash
# Run with bash tests/install.sh. Fixtures keep every mutation outside the checkout.
set -euo pipefail
unset CDPATH
root=$(cd -P -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
trap 'printf "Failed at line %s\n" "$LINENO" >&2' ERR

repo="$tmp/dot files"
export HOME="$tmp/my home"
mkdir -p "$repo"/{ghostty,linux/ghostty}/.config/ghostty "$repo/zsh" "$repo/tests"
cp "$root/install.sh" "$repo/"
printf 'desktop\n' > "$repo/ghostty/.config/ghostty/config"
printf 'linux\n' > "$repo/linux/ghostty/.config/ghostty/config"
printf 'shell\n' > "$repo/zsh/.zshrc"
touch "$repo/linux/arch.sh" "$repo/tests/check.sh"

run() {
  "$BASH" "$repo/install.sh" "$@"
}

reject() {
  if run "$@" > "$tmp/log" 2>&1; then
    printf 'Unexpected success: %s\n' "$*" >&2
    exit 1
  fi
}

list=$(run --list)
[[ $list == *linux/ghostty* && $list != *arch.sh* && $list != *tests* ]]
run -n zsh linux/ghostty
reject linux
reject ../zsh
reject zsh unknown
reject --target="$repo/zsh/new" zsh
reject --target= zsh
reject ghostty linux/ghostty
[[ ! -e $HOME && ! -e $repo/zsh/new ]]

# Exercise the terminal picker when util-linux provides a pseudo-terminal.
if [[ $OSTYPE == linux* ]] && command -v script >/dev/null; then
  printf -v picker '%q %q' "$BASH" "$repo/install.sh"
  printf '1\nzsh\n1\n\nn\n' | script -qec "$picker" /dev/null > "$tmp/log"
  [[ ! -e $HOME ]]
  printf '1\nzsh\n1\n\ny\n' | script -qec "$picker" /dev/null > "$tmp/log"
  grep -q 'Selected: ghostty zsh' "$tmp/log"
  [[ -L $HOME/.zshrc && ! -e $HOME/.config ]]
  run -D zsh
fi

run zsh ./zsh/
[[ -L $HOME/.zshrc && ! -e $HOME/.config ]]
run zsh
run -D zsh
[[ ! -L $HOME/.zshrc && -f $repo/zsh/.zshrc ]]

printf 'personal\n' > "$HOME/.zshrc"
printf 'older\n' > "$HOME/.zshrc.bak"
reject ghostty zsh
reject --force zsh
[[ ! -e $HOME/.config && $(cat "$HOME/.zshrc") == personal ]]
run --backup zsh
[[ $(cat "$HOME/.zshrc.bak") == older && $(cat "$HOME/.zshrc.bak.1") == personal ]]
[[ -L $HOME/.zshrc && $(cat "$HOME/.zshrc") == shell ]]

# A relative, Stow-folded ~/.config must never become another package's parent.
ln -s "../dot files/ghostty/.config" "$HOME/.config"
run ghostty
reject --backup linux/ghostty
run -D linux/ghostty
[[ -L $HOME/.config && ! -e $repo/ghostty/.config/ghostty/config.bak ]]
run -D ghostty
[[ ! -L $HOME/.config && -d $repo/ghostty/.config ]]

# Switch a folded app link. Back up the link itself, never a file inside it.
mkdir "$HOME/.config"
app="$HOME/.config/ghostty"
ln -s "../../dot files/ghostty/.config/ghostty" "$app"
reject linux/ghostty
run -b linux/ghostty
[[ -L $app.bak && -L $app && $(cat "$app/config") == linux ]]
[[ ! -L $repo/ghostty/.config/ghostty/config && $(cat "$app.bak/config") == desktop ]]
run -D ghostty
[[ -L $app ]]
run -D linux/ghostty
[[ ! -L $app && -L $app.bak ]]

# Merge into an existing directory and leave unrelated files alone.
mkdir "$app"
touch "$app/local"
run ghostty
[[ -L $app/config && ! -L $app && -f $app/local ]]
run -D ghostty
[[ ! -L $app/config && -f $app/local ]]

# Force real command failures even when running the tests as root.
mkdir "$tmp/bin"
for cmd in ln unlink; do
  printf '#!/bin/sh\nexit 1\n' > "$tmp/bin/$cmd"
  chmod +x "$tmp/bin/$cmd"
done
printf 'local\n' > "$app/config"
PATH="$tmp/bin:$PATH" reject -b ghostty
[[ $(cat "$app/config") == local && ! -e $app/config.bak ]]
PATH="$tmp/bin:$PATH" reject -D zsh
[[ -L $HOME/.zshrc ]]
printf 'Installer tests passed on Bash %s\n' "$BASH_VERSION"
