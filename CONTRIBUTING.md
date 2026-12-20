# Contributing

- Keep the `make/pkgs/...` overlay path intact; it mirrors the
  Freetz-NG source tree the build consumes.
- Styles go in `base.css` as design tokens first (`--fluent-*`), then
  component rules. Markup changes go in `skin.sh` only when the
  stylesheet needs a hook that does not exist yet.
- Installer changes must keep `tests/test_installer.py` green and must
  stay idempotent. Test against a pristine copy of upstream
  `config/ui/freetz.in` and `make/pkgs/mod/mod.mk`.
- Shell: tabs, `#!/usr/bin/env bash`, `set -euo pipefail` for scripts
  (not for `skin.sh`, which is sourced). CSS: 4 spaces, LF.
