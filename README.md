# Dotfiles

macOS-first dotfiles managed with GNU Stow.

## Packages

- `zsh`: shell startup files
- `git`: global git config and ignore rules
- `tmux`: tmux config only, not plugin clones
- `ghostty`: Ghostty terminal config
- `gh`: GitHub CLI config without auth hosts

## Quick Start

1. Run `./scripts/bootstrap --dry-run` to review the install plan.
2. Run `./scripts/bootstrap` on a new machine to install the CLI dependencies used by these dotfiles.
3. Run `./scripts/link` to symlink the default packages into `$HOME`.

## Migrating An Existing Machine

1. Review `git diff` to confirm the package files match the current machine.
2. Run `./scripts/adopt` to move existing tracked targets into the repo and replace them with symlinks.
3. Run `./scripts/link` again if you add a new package later.

## Common Commands

- `./scripts/link`: stow the default packages
- `./scripts/link zsh gh`: stow only selected packages
- `./scripts/unlink`: unstow the default packages
- `./scripts/adopt`: adopt existing files before symlinking

## Not Tracked

These stay local to the machine:

- `~/.config/gh/hosts.yml`
- `~/.tmux/plugins/`
- `~/.zsh_history`
- `~/.zsh_sessions/`
- `~/.config/gcloud/`
- `~/.config/sops/`
- `~/.ssh/`

## Notes

- `scripts/bootstrap` installs the core CLI tools used by this repo: `stow`, `helix`, `tmux`, `gh`, `eza`, `bat`, and `herdr`. It also installs Zed.
- Oh My Zsh remains the shell framework for now.
- Install other GUI apps like Ghostty separately.
- For tmux plugins on a fresh machine, clone TPM with `git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm`, then open tmux and run `prefix + I`.
