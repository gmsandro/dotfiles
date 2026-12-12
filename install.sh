#!/usr/bin/env bash
# Bash 3.2 allows empty selection arrays with nounset disabled.
set -eo pipefail
unset CDPATH
shopt -s nullglob
repo=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
target=${HOME:-}
mode="link"
backup=0
dry_run=0
interactive=0
list_only=0
requested=()

usage() {
  cat <<'HELP'
Usage: ./install.sh [options] [package ...]

Run without package names to pick packages by number in a terminal.
  -l, --list         Show packages and their status
  -n, --dry-run      Preview without changing anything
  -b, --backup       Move conflicts to .bak (never overwrite a backup)
  -D, --unlink       Remove only links to the selected packages
  -t, --target DIR   Install into DIR instead of $HOME
  -h, --help         Show this help

  ./install.sh nvim
  ./install.sh -n tmux linux/ghostty
  ./install.sh -D zsh
HELP
}

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

while (( $# )); do
  case $1 in
    -l|--list) list_only=1 ;;
    -n|--dry-run) dry_run=1 ;;
    -b|--backup) backup=1 ;;
    -D|--unlink) mode="unlink" ;;
    -t|--target)
      (( $# >= 2 )) || die "$1 needs a directory"
      target=$2
      shift ;;
    --target=*) target=${1#*=} ;;
    -h|--help) usage; exit 0 ;;
    -f|--force) die "Use --backup to keep a copy of existing files." ;;
    --) shift; requested+=("$@"); break ;;
    -*) die "Unknown option '$1'. See --help." ;;
    *) requested+=("$1") ;;
  esac
  shift
done
if (( list_only )) && [[ $mode == unlink || ${#requested[@]} != 0 ]]; then
  die "Use --list on its own or with --target."
fi

# Resolve the existing part first. Even a dry run can target a new directory.
resolve_target() {
  local dir=$1 suffix=
  while [[ ! -d $dir ]]; do
    [[ ! -e $dir && ! -L $dir ]] || die "$dir is not a directory"
    case ${dir##*/} in
      ..) die "Use a target without '..' after a missing directory" ;;
      ''|.) ;;
      *) suffix="/${dir##*/}$suffix" ;;
    esac
    dir=${dir%/*}
    dir=${dir:-/}
  done
  dir=$(cd -P -- "$dir" && pwd) || exit 1
  printf '%s\n' "${dir%/}$suffix"
}

[[ -n $target ]] || die "Choose a non-empty target directory."
[[ $target == /* ]] || target=$PWD/$target
target=$(resolve_target "$target")
[[ -n $target ]] || die "Refusing to install into /"
[[ $target != "$repo" && $target != "$repo/"* ]] || die "Choose a target outside $repo"

# Packages contain dotfiles. Skip standalone scripts and support directories.
packages=()
for dir in "$repo"/* "$repo"/linux/*; do
  [[ -d $dir && ! -L $dir && $dir != "$repo/linux" ]] || continue
  for entry in "$dir"/.[!.]*; do
    case ${entry##*/} in .git|.DS_Store) continue ;; esac
    packages+=("${dir#"$repo/"}")
    break
  done
done
shopt -s dotglob

# Build the entire plan before touching the target. An existing real directory
# is shared with the user. Recurse only into those, never through a symlink.
paths=()
sources=()
steps=()
backups=()
conflicts=0
blocked=0

inspect() {
  local src=$1 rel=$2 dst="$target/$2" child step bak="" i
  if [[ ! -L $dst && $dst -ef $repo ]]; then
    die "Refusing to install into the checkout at $dst"
  elif [[ -L $dst && $dst -ef $src ]]; then
    step=keep
    linked=$((linked + 1))
    if [[ $mode == unlink ]]; then step="unlink"; fi
  elif [[ -d $src && ! -L $src && ! -L $dst &&
          ( -d $dst || ( $rel == .config && ! -e $dst ) ) ]]; then
    # Always keep ~/.config shared, even on an empty machine.
    for child in "$src"/*; do
      case ${child##*/} in .git|.DS_Store) continue ;; esac
      inspect "$child" "$rel/${child##*/}"
    done
    return 0
  elif [[ $mode == unlink ]]; then
    return 0
  elif [[ ! -e $dst && ! -L $dst ]]; then
    step="link"
    missing=$((missing + 1))
  elif [[ $rel == .config || ( -d $dst && ! -L $dst ) ]]; then
    step=blocked
    blocked=$((blocked + 1))
  else
    step=backup
    conflicts=$((conflicts + 1))
    bak=$dst.bak
    i=0
    while [[ -e $bak || -L $bak ]]; do
      i=$((i + 1))
      bak=$dst.bak.$i
    done
  fi

  if [[ $mode == list ]]; then return 0; fi
  for i in "${!paths[@]}"; do
    if [[ ${paths[i]} == "$dst" && $step != blocked && ${steps[i]} != blocked ]]; then
      die "Two packages want $dst. Choose only one. Nothing changed."
    fi
    if [[ ${paths[i]} == "$bak" || ${backups[i]} == "$dst" ]]; then
      die "A backup would overlap a selected package. Nothing changed."
    fi
  done
  paths+=("$dst")
  sources+=("$src")
  steps+=("$step")
  backups+=("$bak")
}

inspect_package() {
  local pkg=$1 src
  linked=0 missing=0
  for src in "$repo/$pkg"/.[!.]*; do
    case ${src##*/} in .git|.DS_Store) continue ;; esac
    inspect "$src" "${src##*/}"
  done
}

show_packages() {
  local mode=list i label conflicts blocked pkg
  printf 'Target: %s\n\n' "$target"
  for i in "${!packages[@]}"; do
    conflicts=0 blocked=0
    inspect_package "${packages[i]}"
    if (( blocked )); then label=blocked
    elif (( conflicts )); then label=conflict
    elif (( ! linked )); then label=available
    elif (( missing )); then label=partial
    else label=linked
    fi
    printf '  %2d) %-20s %s\n' "$((i + 1))" "${packages[i]}" "$label"
  done
  if [[ -L $target/.config ]]; then
    for pkg in "${packages[@]}"; do
      if [[ $target/.config -ef $repo/$pkg/.config ]]; then
        printf '\n.config points to %s. Run this to share .config with other apps.\n' "$pkg"
        printf '  ./install.sh -t %q -D %q && ./install.sh -t %q %q\n' "$target" "$pkg" "$target" "$pkg"
        break
      fi
    done
  fi
}

selected=()
select_package() {
  local name=${1#./} i
  name=${name%/}
  for i in "${!packages[@]}"; do
    if [[ $name == "${packages[i]}" || ( $interactive == 1 && $name == "$((i + 1))" ) ]]; then
      if (( interactive )) && [[ -n ${selected[i]} ]]; then
        unset 'selected[i]'
      else
        selected[i]=${packages[i]}
      fi
      return 0
    fi
  done
  if (( ! interactive )); then die "Unknown package '$1'. See --list."; fi
  printf "Unknown choice '%s'. Use a number or package name.\n" "$1" >&2
}

if (( ! ${#requested[@]} )); then
  show_packages
  if (( list_only )) || [[ ! -t 0 ]]; then exit 0; fi
  interactive=1
  printf '\nPick packages to %s by number or name. Repeat to deselect.\n' "$mode"
  printf 'Enter to review, q to cancel. You can also type several, e.g. 1 3.\n'
  while IFS=$' \t,' read -r -p '> ' -a requested; do
    (( ${#requested[@]} )) || break
    for arg in "${requested[@]}"; do
      [[ $arg != q ]] || exit 0
      select_package "$arg"
    done
    printf 'Selected: %s\n' "${selected[*]:-none}"
  done
  (( ${#selected[@]} )) || exit 0
else
  for arg in "${requested[@]}"; do select_package "$arg"; done
fi

for pkg in "${selected[@]}"; do
  inspect_package "$pkg"
done

changes=0
printf '\nPlan for %s in %s\n' "${selected[*]}" "$target"
for i in "${!steps[@]}"; do
  dst=${paths[i]}
  src=${sources[i]}
  case ${steps[i]} in
    keep) printf '  linked  %s\n' "$dst"; continue ;;
    blocked)
      printf '  blocked %s (move it or unlink its owning package first)\n' "$dst" >&2
      continue ;;
    unlink) printf '  unlink  %s\n' "$dst" ;;
    backup|link)
      if [[ ${steps[i]} == backup ]]; then
        if (( ! backup && ! interactive )); then
          printf '  conflict %s already exists\n' "$dst" >&2
          continue
        fi
        printf '  backup  %s -> %s\n' "$dst" "${backups[i]}"
      fi
      printf '  link    %s -> %s\n' "$dst" "${src#"$repo/"}" ;;
  esac
  changes=$((changes + 1))
done

(( ! blocked )) || die "Check --list for existing links. Nothing changed."
if (( conflicts && ! backup && (! interactive || dry_run) )); then
  die "Existing files or links. Retry with --backup to keep copies. Nothing changed."
fi
if (( dry_run )); then printf 'Dry run. Nothing changed.\n'; exit 0; fi
if (( ! changes )); then printf 'Nothing to do.\n'; exit 0; fi
if (( interactive )); then
  prompt='Apply these changes?'
  if (( conflicts )); then prompt='Back up the conflicts and apply these changes?'; fi
  read -r -p "$prompt [y/N] " answer || exit 0
  case $answer in y|Y|yes|YES) ;; *) printf 'Cancelled.\n'; exit 0 ;; esac
fi

# Recheck the parents after confirmation. Never follow a folded Stow link
# into the checkout. Let failures stop Bash or handle them explicitly.
[[ $(resolve_target "$target") == "$target" ]] || die "Target changed: $target"
for i in "${!steps[@]}"; do
  step=${steps[i]}
  [[ $step != keep ]] || continue
  dst=${paths[i]}
  src=${sources[i]}
  parent=${dst%/*}
  while [[ $parent != "$target" ]]; do
    [[ ! -L $parent ]] || die "Directory changed: $parent"
    parent=${parent%/*}
  done
  if [[ $step == unlink ]]; then
    [[ -L $dst && $dst -ef $src ]] || die "Link changed: $dst"
    unlink "$dst"
  else
    mkdir -p "${dst%/*}"
    if [[ $step == backup ]]; then
      bak=${backups[i]}
      [[ ! -e $bak && ! -L $bak ]] || die "Backup already exists: $bak"
      [[ -L $dst || ! -d $dst ]] || die "Path changed: $dst"
      mv "$dst" "$bak"
    fi
    [[ ! -e $dst && ! -L $dst ]] || die "Path already exists: $dst"
    if ! ln -s "$src" "$dst"; then
      if [[ $step == backup && ! -e $dst && ! -L $dst ]]; then
        mv "$bak" "$dst"
      fi
      die "Could not link $dst"
    fi
  fi
done
printf 'Done. Links changed: %d\n' "$changes"
