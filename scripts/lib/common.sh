#!/usr/bin/env bash

set -euo pipefail

readonly REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)
readonly DEFAULT_PACKAGES=(zsh git tmux ghostty gh)

PACKAGES=()

die() {
  echo "error: $*" >&2
  exit 1
}

resolve_packages() {
  if (($# > 0)); then
    PACKAGES=("$@")
  else
    PACKAGES=("${DEFAULT_PACKAGES[@]}")
  fi
}

require_stow() {
  command -v stow >/dev/null 2>&1 || die "GNU Stow is required. Run scripts/bootstrap first."
}

run_stow() {
  cd "$REPO_ROOT"
  stow "$@" --dotfiles -t "$HOME" "${PACKAGES[@]}"
}
