#!/usr/bin/env bash

set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
TARGET_DIR="${HOME}"
ACTION="link"
CONFLICT_MODE="skip"
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [OPTIONS] <package>...
       ./install.sh --list

Zero-dependency symlink manager for this dotfiles repository.
Works with the existing stow-style package layout on macOS and Linux.

Options:
  -t, --target DIR   Target directory (default: $HOME)
  -D, --unlink       Remove symlinks for the given packages
  -n, --dry-run      Show what would be done without making changes
  -b, --backup       Back up conflicting files to <file>.bak before linking
  -f, --force        Replace conflicting files/symlinks without backing up
  -l, --list         List available packages
  -h, --help         Show this help message

Examples:
  ./install.sh nvim tmux zsh
  ./install.sh linux/ghostty linux/hypr
  ./install.sh -n -b zsh
  ./install.sh -D nvim
EOF
}

has_top_level_dotentry() {
  local dir="$1"
  local entry base
  for entry in "$dir"/.*; do
    [[ -e "$entry" || -L "$entry" ]] || continue
    base="$(basename -- "$entry")"
    case "$base" in
      .|..|.git|.DS_Store) continue ;;
      *) return 0 ;;
    esac
  done
  return 1
}

is_package_group() {
  local dir="$1"
  if has_top_level_dotentry "$dir"; then
    return 1
  fi
  local sub
  for sub in "$dir"/*; do
    [[ -d "$sub" ]] || continue
    if has_top_level_dotentry "$sub"; then
      return 0
    fi
  done
  return 1
}

list_packages() {
  local entry name sub subname
  local found=()

  for entry in "$REPO_DIR"/*; do
    [[ -d "$entry" ]] || continue
    name="$(basename -- "$entry")"
    if is_package_group "$entry"; then
      for sub in "$entry"/*; do
        [[ -d "$sub" ]] || continue
        subname="$(basename -- "$sub")"
        found+=("${name}/${subname}")
      done
    else
      found+=("$name")
    fi
  done

  if (( ${#found[@]} > 0 )); then
    printf '%s\n' "${found[@]}" | LC_ALL=C sort
  fi
}

backup_path() {
  local dest="$1"
  local candidate="${dest}.bak"
  if [[ ! -e "$candidate" && ! -L "$candidate" ]]; then
    printf '%s\n' "$candidate"
    return
  fi

  local ts
  ts="$(date +%Y%m%d%H%M%S)"
  candidate="${dest}.bak.${ts}"
  local i=1
  while [[ -e "$candidate" || -L "$candidate" ]]; do
    candidate="${dest}.bak.${ts}.${i}"
    i=$((i + 1))
  done
  printf '%s\n' "$candidate"
}

prune_empty_dirs() {
  local dir="$1"
  while [[ "$dir" != "$TARGET_DIR" && "$dir" != "/" && "$dir" != "." ]]; do
    if rmdir -- "$dir" 2>/dev/null; then
      dir="$(dirname -- "$dir")"
    else
      break
    fi
  done
}

normalize_package() {
  local pkg="$1"
  while [[ "$pkg" == ./* ]]; do
    pkg="${pkg#./}"
  done
  while [[ "$pkg" == */ ]]; do
    pkg="${pkg%/}"
  done
  printf '%s\n' "$pkg"
}

validate_package() {
  local pkg="$1"

  if [[ -z "$pkg" || "$pkg" == /* || "/$pkg/" == */.* ]]; then
    printf 'error: invalid package name: %s\n' "$pkg" >&2
    return 1
  fi

  local pkg_dir="${REPO_DIR}/${pkg}"
  if [[ ! -d "$pkg_dir" ]]; then
    printf 'error: package not found: %s (run with --list to see available packages)\n' "$pkg" >&2
    return 1
  fi

  if is_package_group "$pkg_dir"; then
    printf "error: '%s' is a package group, not a package (run with --list to see packages inside it)\n" "$pkg" >&2
    return 1
  fi

  return 0
}

log_action() {
  local verb="$1"
  local msg="$2"
  if (( DRY_RUN )); then
    printf '[dry-run] %-8s %s\n' "$verb" "$msg"
  else
    printf '%-8s %s\n' "$verb" "$msg"
  fi
}

link_file() {
  local src="$1"
  local dest="$2"
  local dest_dir
  dest_dir="$(dirname -- "$dest")"

  if [[ -L "$dest" ]]; then
    if [[ "$(readlink -- "$dest")" == "$src" ]] || [ "$dest" -ef "$src" ]; then
      log_action "ok" "$dest -> $src"
      return 0
    fi
  elif [[ -e "$dest" ]]; then
    if [ "$dest" -ef "$src" ]; then
      log_action "ok" "$dest (already linked via parent directory)"
      return 0
    fi
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    case "$CONFLICT_MODE" in
      skip)
        log_action "conflict" "$dest already exists (use --backup or --force)" >&2
        return 1
        ;;
      backup)
        local bak
        bak="$(backup_path "$dest")"
        log_action "backup" "$dest -> $bak"
        if (( ! DRY_RUN )); then
          mv -- "$dest" "$bak"
        fi
        ;;
      force)
        if [[ -d "$dest" && ! -L "$dest" ]]; then
          log_action "conflict" "$dest is a directory; refusing to remove with --force (use --backup)" >&2
          return 1
        fi
        log_action "remove" "$dest"
        if (( ! DRY_RUN )); then
          rm -f -- "$dest"
        fi
        ;;
    esac
  fi

  log_action "link" "$dest -> $src"
  if (( ! DRY_RUN )); then
    mkdir -p -- "$dest_dir"
    ln -s -- "$src" "$dest"
  fi
  return 0
}

unlink_file() {
  local src="$1"
  local dest="$2"

  if [[ -L "$dest" ]]; then
    if [[ "$(readlink -- "$dest")" == "$src" ]] || [ "$dest" -ef "$src" ]; then
      log_action "unlink" "$dest"
      if (( ! DRY_RUN )); then
        rm -- "$dest"
        prune_empty_dirs "$(dirname -- "$dest")"
      fi
    else
      log_action "skip" "$dest (symlink points elsewhere)"
    fi
  elif [[ -e "$dest" ]]; then
    if [ "$dest" -ef "$src" ]; then
      log_action "skip" "$dest (linked via parent directory, e.g. stow)"
    else
      log_action "skip" "$dest (not a symlink to this repo)"
    fi
  fi
}

process_package() {
  local pkg="$1"
  local pkg_dir="${REPO_DIR}/${pkg}"
  local src rel dest
  local status=0

  printf '==> %s\n' "$pkg"

  while IFS= read -r src; do
    [[ -n "$src" ]] || continue
    rel="${src#"$pkg_dir/"}"
    dest="${TARGET_DIR}/${rel}"

    if [[ "$ACTION" == "link" ]]; then
      if ! link_file "$src" "$dest"; then
        status=1
      fi
    else
      unlink_file "$src" "$dest"
    fi
  done < <(find "$pkg_dir" \( -type f -o -type l \) -not -name '.DS_Store' | LC_ALL=C sort)

  return "$status"
}

main() {
  local packages=()
  local do_list=0

  while (( $# > 0 )); do
    case "$1" in
      -t|--target)
        if (( $# < 2 )); then
          printf 'error: %s requires a directory argument\n' "$1" >&2
          exit 1
        fi
        TARGET_DIR="$2"
        shift 2
        ;;
      --target=*)
        TARGET_DIR="${1#*=}"
        shift
        ;;
      -D|--unlink)
        ACTION="unlink"
        shift
        ;;
      -n|--dry-run)
        DRY_RUN=1
        shift
        ;;
      -b|--backup)
        if [[ "$CONFLICT_MODE" == "force" ]]; then
          printf 'error: --backup and --force cannot be used together\n' >&2
          exit 1
        fi
        CONFLICT_MODE="backup"
        shift
        ;;
      -f|--force)
        if [[ "$CONFLICT_MODE" == "backup" ]]; then
          printf 'error: --backup and --force cannot be used together\n' >&2
          exit 1
        fi
        CONFLICT_MODE="force"
        shift
        ;;
      -l|--list)
        do_list=1
        shift
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      --)
        shift
        while (( $# > 0 )); do
          packages+=("$1")
          shift
        done
        ;;
      -*)
        printf 'error: unknown option: %s\n' "$1" >&2
        usage >&2
        exit 1
        ;;
      *)
        packages+=("$1")
        shift
        ;;
    esac
  done

  if (( do_list )); then
    list_packages
    exit 0
  fi

  if (( ${#packages[@]} == 0 )); then
    usage >&2
    exit 1
  fi

  if [[ -d "$TARGET_DIR" ]]; then
    TARGET_DIR="$(cd -- "$TARGET_DIR" && pwd -P)"
  elif [[ "$ACTION" == "link" ]]; then
    if (( ! DRY_RUN )); then
      mkdir -p -- "$TARGET_DIR"
      TARGET_DIR="$(cd -- "$TARGET_DIR" && pwd -P)"
    else
      TARGET_DIR="${TARGET_DIR%/}"
    fi
  else
    printf 'error: target directory does not exist: %s\n' "$TARGET_DIR" >&2
    exit 1
  fi

  local normalized=()
  local pkg norm
  for pkg in "${packages[@]}"; do
    norm="$(normalize_package "$pkg")"
    validate_package "$norm"
    normalized+=("$norm")
  done

  local exit_code=0
  for pkg in "${normalized[@]}"; do
    if ! process_package "$pkg"; then
      exit_code=1
    fi
  done

  exit "$exit_code"
}

main "$@"
