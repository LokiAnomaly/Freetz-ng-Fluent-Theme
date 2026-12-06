#!/usr/bin/env bash
set -euo pipefail

MOD_MK="make/pkgs/mod/mod.mk"
FREETZ_IN="config/ui/freetz.in"

for f in "$MOD_MK" "$FREETZ_IN"; do
    [[ -f "$f" ]] || {
        echo "ERROR: Missing file: $f" >&2
        exit 1
    }
done

python3 - "$MOD_MK" "$FREETZ_IN" <<'PY'
from pathlib import Path
import sys

mod_mk = Path(sys.argv[1])
freetz_in = Path(sys.argv[2])

def insert_after_once(text, anchor, addition, description):
    if addition.strip() in text:
        if text.count(addition.strip()) != 1:
            raise SystemExit(f"ERROR: Duplicate entry: {description}")
        print(f"OK: Already present: {description}")
        return text

    if text.count(anchor) != 1:
        raise SystemExit(
            f"ERROR: Expected exactly one insertion anchor for {description}"
        )

    print(f"ADD: {description}")
    return text.replace(anchor, anchor + addition, 1)


def save_if_changed(path, original, updated):
    if original == updated:
        print(f"UNCHANGED: {path}")
        return

    backup = path.with_suffix(path.suffix + ".bak")
    if not backup.exists():
        backup.write_text(original)

    path.write_text(updated)
    print(f"UPDATED: {path} (backup: {backup})")


# ---------------------------------------------------------
# 1. make/pkgs/mod/mod.mk
# ---------------------------------------------------------

original = mod_mk.read_text()

updated = insert_after_once(
    original,
    '$(PKG)_EXCLUDED += $(if $(FREETZ_SKIN_phoenix),,usr/share/*/phoenix)\n',
    '$(PKG)_EXCLUDED += $(if $(FREETZ_SKIN_fluent),,usr/share/*/fluent)\n',
    "Fluent skin packaging exclusion"
)

save_if_changed(mod_mk, original, updated)


# ---------------------------------------------------------
# 2. config/ui/freetz.in
# ---------------------------------------------------------

original = freetz_in.read_text()
updated = original

# Add Fluent to the "at least one skin" warning condition.
updated = insert_after_once(
    updated,
    '\t\t!FREETZ_SKIN_phoenix && \\\n',
    '\t\t!FREETZ_SKIN_fluent\n',
    "Fluent skin warning condition"
)

# Add the actual Kconfig option after the Phoenix option.
fluent_config = (
    '\tconfig FREETZ_SKIN_fluent\n'
    '\t\tbool "fluent"\n'
    '\t\tdefault n\n'
    '\t\thelp\n'
    '\t\t\tFluent-inspired dark theme with a left sidebar.\n'
)

if "config FREETZ_SKIN_fluent" in updated:
    if updated.count("config FREETZ_SKIN_fluent") != 1:
        raise SystemExit("ERROR: Duplicate FREETZ_SKIN_fluent config")
    print("OK: Already present: Fluent Kconfig option")
else:
    phoenix_block = (
        '\tconfig FREETZ_SKIN_phoenix\n'
        '\t\tbool "phoenix"\n'
        '\t\tdefault n\n'
        '\t\thelp\n'
        '\t\t\tMain color red, menu at top.\n'
        '\t\t\tSize: about 15 kB (uncompressed)\n'
    )

    if updated.count(phoenix_block) != 1:
        raise SystemExit(
            "ERROR: Could not uniquely locate the Phoenix Kconfig block"
        )

    updated = updated.replace(
        phoenix_block,
        phoenix_block + '\n' + fluent_config,
        1
    )
    print("ADD: Fluent Kconfig option")

save_if_changed(freetz_in, original, updated)

print("\nFluent Kconfig and packaging changes are ready.")
PY

echo
echo "Verification:"
grep -n 'FREETZ_SKIN_fluent' "$MOD_MK" "$FREETZ_IN"
