# macOS App Config Design

Date: 2026-05-10

## Goal

Add install support for the user's GUI apps in `scripts/bootstrap` and track only portable, reusable app settings in the repo while excluding noisy machine-specific state such as window positions, histories, license blobs, hardware identifiers, recordings, and runtime caches.

## Scope

In scope:

- Add Homebrew cask installation for:
  - `rectangle-pro`
  - `clipy`
  - `easydict`
  - `betterdisplay`
  - `voiceink`
  - `hiddenbar`
  - `hyperkey`
  - existing `markedit`
- Add a repo-managed portable-preferences workflow for supported apps.
- Update `README.md` to explain the split between Stow packages, bootstrap-installed apps, and portable app preferences.
- Update tests so bootstrap dry-run coverage includes the new casks.

Out of scope:

- Repo-managing full app containers or `~/Library/Application Support` trees that contain caches, history, content stores, or machine-specific state.
- Managing BetterDisplay runtime data.
- Installing apps outside Homebrew.

## Design

### 1. Keep Stow for true file packages only

`scripts/lib/common.sh` and the Stow-based scripts remain focused on packages whose files are safe to symlink directly into `$HOME`.

Current Stow packages stay:

- `zsh`
- `git`
- `tmux`
- `ghostty`
- `gh`
- `markedit`

No new app plist/config package will be added to the default Stow package list for these GUI apps.

### 2. Add a portable app preferences workflow

Introduce a small scripted workflow for curated macOS preferences:

- `scripts/apply-portable-prefs`
  - Applies repo-tracked portable plist snapshots to the current machine.
- `scripts/export-portable-prefs`
  - Re-exports portable settings from the current machine into the repo after the user intentionally changes app settings.

These scripts will work on sanitized plist snapshots stored in the repo, rather than copying raw live preference files.

### 3. Repo layout for portable prefs

Add a new top-level directory:

- `portable-prefs/`

Proposed structure:

- `portable-prefs/rectangle-pro.plist`
- `portable-prefs/clipy.plist`
- `portable-prefs/easydict.plist`
- `portable-prefs/voiceink.plist`
- `portable-prefs/hiddenbar.plist`
- `portable-prefs/hyperkey.plist`

Each file will contain only curated keys that are stable across machines.

### 4. App-by-app tracking policy

#### Rectangle Pro

Track:

- shortcut-related keys
- `allowAnyShortcut`
- `alternateDefaultShortcuts`
- `hideMenubarIcon`
- `launchOnLogin`
- tiling behavior keys if present and portable

Skip:

- update timestamps
- window frame keys
- local nav panel state
- `~/Library/Application Support/Rectangle Pro/*.padl`
- `~/Library/Application Support/Rectangle Pro/*.spadl`

Reason:

The plist contains a small set of portable toggles and shortcuts, while the support files contain product/license data.

#### Clipy

Track:

- hotkey keys
- item count preferences
- login item preference

Skip:

- clipboard history data
- debug prefs
- open panel state
- status item position
- Sparkle update state
- Realm/history databases in `~/Library/Application Support`

Reason:

Clipboard content and history should stay local; only behavior prefs are portable.

#### EasyDict

Track:

- shortcut keys
- built-in AI prompt/model settings
- hide menu bar icon toggle
- relevant display/behavior toggles that are not machine-specific

Skip:

- query history
- usage counters
- window frame keys
- status item position
- update check timestamps

Reason:

The live plist mixes useful language-learning prompts and shortcuts with personal history and telemetry-like counters.

#### VoiceInk

Track:

- selected transcription model
- selected language
- custom prompts
- hotkey configuration
- menu-bar-only toggle
- pause/mute/context behavior toggles

Skip:

- recordings
- CloudKit cache
- SwiftData stores
- license/runtime flags
- microphone device IDs
- onboarding/update state
- window and split-view layout keys

Reason:

The plist has portable productivity settings, but the app support tree and many plist keys are runtime, device, or license related.

#### Hidden Bar

Track:

- `areSeparatorsHidden`
- `isAutoStart`

Skip:

- status item position keys

Reason:

The useful behavior prefs are simple and portable; menu bar positions are machine-specific.

#### Hyperkey

Track:

- `hideMenuBarIcon`
- `hyperFlags`
- `keyRemap`
- `launchOnLogin`
- `physicalKeycode`

Skip:

- update timestamps
- update window frames

Reason:

The core remap behavior is portable enough to be useful across machines.

#### BetterDisplay

Install only, do not repo-manage config.

Reason:

The current live data is dominated by:

- display IDs
- EDID and hardware metadata
- color profile paths
- per-display current values
- product/license blobs

That makes it a poor fit for portable dotfiles.

### 5. Bootstrap changes

Update `scripts/bootstrap` so the cask install step includes:

- `markedit`
- `rectangle-pro`
- `clipy`
- `easydict`
- `betterdisplay`
- `voiceink`
- `hiddenbar`
- `hyperkey`

The formula install list remains unchanged unless a separate dependency request is made.

### 6. README changes

Update `README.md` to explain:

- which apps are installed by bootstrap
- which apps have portable prefs tracked in the repo
- that BetterDisplay is install-only
- how to apply portable prefs on a new machine
- how to export fresh portable prefs after changing settings intentionally

### 7. Testing

Update `tests/test_scripts.sh` to verify:

- `scripts/bootstrap --dry-run` prints the expanded cask install list

No automated tests are planned for plist filtering beyond keeping the scripts deterministic and shell-safe.

## Risks

- Some apps may rewrite live plists and reintroduce skipped keys. The repo snapshots avoid this by storing only curated subsets.
- Some portable settings may still need adjustment on a second machine, especially launch-at-login or keyboard-remap behavior.
- BetterDisplay settings will still require manual setup on each machine.

## Implementation Notes

- Prefer `defaults import` or `plutil`-driven writes over symlinking raw plist files.
- Keep exported plist snapshots human-auditable where possible.
- Do not track secrets, histories, recordings, or license material.
