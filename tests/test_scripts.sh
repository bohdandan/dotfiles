#!/usr/bin/env bash

set -euo pipefail

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

assert_eq() {
  local actual=$1
  local expected=$2

  if [[ "$actual" != "$expected" ]]; then
    fail "expected [$expected], got [$actual]"
  fi
}

assert_contains() {
  local haystack=$1
  local needle=$2

  if [[ "$haystack" != *"$needle"* ]]; then
    fail "expected output to contain [$needle], got [$haystack]"
  fi
}

fakebin="$tmpdir/fakebin"
mkdir -p "$fakebin" "$tmpdir/home"

cat >"$fakebin/stow" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$@" >"$STOW_LOG"
EOF
chmod +x "$fakebin/stow"

run_with_fake_stow() {
  STOW_LOG="$tmpdir/stow.log" \
  PATH="$fakebin:/usr/bin:/bin:/usr/sbin:/sbin" \
  HOME="$tmpdir/home" \
  "$@"
  cat "$tmpdir/stow.log"
}

test_link_uses_default_packages() {
  local output
  output=$(run_with_fake_stow "$repo_root/scripts/link")

  assert_eq "$output" "--dotfiles
-t
$tmpdir/home
zsh
git
tmux
ghostty
gh"
}

test_unlink_uses_delete_flag() {
  local output
  output=$(run_with_fake_stow "$repo_root/scripts/unlink")

  assert_eq "$output" "-D
--dotfiles
-t
$tmpdir/home
zsh
git
tmux
ghostty
gh"
}

test_adopt_uses_adopt_flag() {
  local output
  output=$(run_with_fake_stow "$repo_root/scripts/adopt" zsh gh)

  assert_eq "$output" "--adopt
--dotfiles
-t
$tmpdir/home
zsh
gh"
}

test_link_accepts_explicit_packages() {
  local output
  output=$(run_with_fake_stow "$repo_root/scripts/link" zsh gh)

  assert_eq "$output" "--dotfiles
-t
$tmpdir/home
zsh
gh"
}

test_bootstrap_dry_run_prints_homebrew_steps() {
  local output
  output=$(
    PATH="/usr/bin:/bin:/usr/sbin:/sbin" \
    HOME="$tmpdir/home" \
    "$repo_root/scripts/bootstrap" --dry-run
  )

  assert_contains "$output" '/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
  assert_contains "$output" "brew install stow helix tmux gh eza bat"
}

test_link_uses_default_packages
test_unlink_uses_delete_flag
test_adopt_uses_adopt_flag
test_link_accepts_explicit_packages
test_bootstrap_dry_run_prints_homebrew_steps

echo "All script tests passed."
