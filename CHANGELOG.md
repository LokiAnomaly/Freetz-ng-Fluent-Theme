# Changelog

## Unreleased

### Fixed

- Installer: the "at least one skin" patch anchored on a `phoenix` line
  with a trailing `&& \`, but upstream `freetz.in` ends the list at
  `phoenix` with no continuation -- the script failed on a clean tree.
  The patch now handles both the terminal and non-terminal positions.
- Installer: both files are validated before either is written, so a
  failure no longer leaves a half-patched tree.
- Drawer toggle was `aria-hidden` with `tabindex="-1"`: unreachable by
  keyboard. It is now a normal focusable checkbox with an `aria-label`.
- `sed -r` (GNU-only) changed to `sed -E` (BusyBox-compatible) in the
  footer uptime parsing.
- Status badges used `display: inline`, which ignores vertical padding
  and `border-radius`; they are now `inline-block`.
- Mobile close "X" (`::after`) had no positioned ancestor; the toggle
  label is now `position: relative`.

### Changed

- `skin.sh` now reserves 264px (851-1100px) or 320px (>1100px) instead
  of a flat 320px, matching the narrower sidebar at <=1100px.
- Dropped the unused `--fluent-shadow-4` tokens and the redundant
  inline `#world` sizing block (the stylesheet owns the 1600px cap).
- Page titles are HTML-escaped before output.
- Screenshots renamed from opaque hashes to descriptive names and
  referenced from the README.

### Added

- `scripts/add-fluent-skin-config.sh --dry-run` / `--help`.
- `tests/test_installer.py`, CI workflow, `.editorconfig`,
  `.gitattributes`, `.gitignore`.
