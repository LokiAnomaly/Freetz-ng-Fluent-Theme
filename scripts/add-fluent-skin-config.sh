#!/usr/bin/env bash
# Patch a Freetz-NG source tree to register the Fluent skin.
#
# Run from the Freetz-NG repository root:
#   ./add-fluent-skin-config.sh            # apply
#   ./add-fluent-skin-config.sh --dry-run  # show a diff, change nothing
#
# Patches make/pkgs/mod/mod.mk and config/ui/freetz.in. Idempotent:
# re-running after a successful apply is a no-op. Both files are
# validated before either is written, so a failure never leaves a
# half-patched tree. A .bak copy is kept next to each changed file
# (first backup wins).
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: add-fluent-skin-config.sh [--dry-run]

  --dry-run   Print the changes that would be made and exit without
              modifying any file.
  -h, --help  Show this help.
EOF
}

DRY_RUN=0
for arg in "$@"; do
    case "$arg" in
        --dry-run) DRY_RUN=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "ERROR: Unknown option: $arg" >&2; usage >&2; exit 2 ;;
    esac
done

command -v python3 >/dev/null 2>&1 || {
    echo "ERROR: python3 is required but was not found in PATH." >&2
    exit 1
}

MOD_MK="make/pkgs/mod/mod.mk"
FREETZ_IN="config/ui/freetz.in"

for f in "$MOD_MK" "$FREETZ_IN"; do
    [[ -f "$f" ]] || {
        echo "ERROR: Missing file: $f" >&2
        echo "Run this script from the Freetz-NG repository root." >&2
        exit 1
    }
done

python3 - "$MOD_MK" "$FREETZ_IN" "$DRY_RUN" <<'PY'
import difflib
import os
import sys
import tempfile
from pathlib import Path

mod_mk = Path(sys.argv[1])
freetz_in = Path(sys.argv[2])
dry_run = sys.argv[3] == "1"


def fail(message):
    raise SystemExit(f"ERROR: {message}")


def insert_line_after_once(text, anchor_line, new_line, description):
    """Insert new_line directly after the unique anchor_line."""
    if new_line.rstrip("\n") in text.splitlines():
        if text.count(new_line) != 1:
            fail(f"Duplicate entry: {description}")
        print(f"OK: Already present: {description}")
        return text
    if text.count(anchor_line) != 1:
        fail(f"Expected exactly one anchor line for {description}")
    print(f"ADD: {description}")
    return text.replace(anchor_line, anchor_line + new_line, 1)


def add_fluent_to_skin_warning(text):
    """Add !FREETZ_SKIN_fluent to the 'at least one skin' depends-on list."""
    lines = text.splitlines(keepends=True)
    fluent = "\t\t!FREETZ_SKIN_fluent"
    if any(line.rstrip(" \n") == fluent or line.rstrip(" \n") == fluent + " && \\" for line in lines):
        if text.count(fluent) != 1:
            fail("Duplicate FREETZ_SKIN_fluent warning condition")
        print("OK: Already present: Fluent skin warning condition")
        return text
    for i, line in enumerate(lines):
        if line.rstrip("\n") == "\t\t!FREETZ_SKIN_phoenix":
            # Phoenix is the last term: give it a continuation and
            # make Fluent the new (terminal) last term.
            lines[i] = "\t\t!FREETZ_SKIN_phoenix && \\\n"
            lines.insert(i + 1, fluent + "\n")
            print("ADD: Fluent skin warning condition")
            return "".join(lines)
        if line.rstrip("\n") == "\t\t!FREETZ_SKIN_phoenix && \\":
            # Phoenix is followed by more terms: Fluent needs a
            # continuation of its own.
            lines.insert(i + 1, fluent + " && \\\n")
            print("ADD: Fluent skin warning condition")
            return "".join(lines)
    fail("Could not find the FREETZ_SKIN_phoenix line in the skin warning condition")


def add_fluent_kconfig(text):
    fluent_config = (
        "\tconfig FREETZ_SKIN_fluent\n"
        "\t\tbool \"fluent\"\n"
        "\t\tdefault n\n"
        "\t\thelp\n"
        "\t\t\tFluent-inspired theme with a left sidebar.\n"
    )
    if "config FREETZ_SKIN_fluent" in text:
        if text.count("config FREETZ_SKIN_fluent") != 1:
            fail("Duplicate FREETZ_SKIN_fluent config")
        print("OK: Already present: Fluent Kconfig option")
        return text
    phoenix_block = (
        "\tconfig FREETZ_SKIN_phoenix\n"
        "\t\tbool \"phoenix\"\n"
        "\t\tdefault n\n"
        "\t\thelp\n"
        "\t\t\tMain color red, menu at top.\n"
        "\t\t\tSize: about 15 kB (uncompressed)\n"
    )
    if text.count(phoenix_block) != 1:
        fail("Could not uniquely locate the Phoenix Kconfig block")
    print("ADD: Fluent Kconfig option")
    return text.replace(phoenix_block, phoenix_block + "\n" + fluent_config, 1)


def show_diff(path, original, updated):
    print(f"--- {path} (dry run)")
    sys.stdout.writelines(
        difflib.unified_diff(
            original.splitlines(keepends=True),
            updated.splitlines(keepends=True),
            fromfile=str(path),
            tofile=str(path),
        )
    )


def save_if_changed(path, original, updated):
    if original == updated:
        print(f"UNCHANGED: {path}")
        return
    if dry_run:
        show_diff(path, original, updated)
        return
    backup = Path(str(path) + ".bak")
    if not backup.exists():
        backup.write_text(original)
    # Write via a temp file in the same directory so a crash cannot
    # leave a truncated target file.
    fd, tmp_name = tempfile.mkstemp(dir=str(path.parent), prefix=path.name + ".")
    try:
        with os.fdopen(fd, "w") as handle:
            handle.write(updated)
        os.chmod(tmp_name, 0o644)
        os.replace(tmp_name, path)
    except BaseException:
        os.unlink(tmp_name)
        raise
    print(f"UPDATED: {path} (backup: {backup})")


# Compute both patches first; only write after both succeed.
mod_mk_original = mod_mk.read_text()
mod_mk_updated = insert_line_after_once(
    mod_mk_original,
    "$(PKG)_EXCLUDED += $(if $(FREETZ_SKIN_phoenix),,usr/share/*/phoenix)\n",
    "$(PKG)_EXCLUDED += $(if $(FREETZ_SKIN_fluent),,usr/share/*/fluent)\n",
    "Fluent skin packaging exclusion",
)

freetz_original = freetz_in.read_text()
freetz_updated = add_fluent_to_skin_warning(freetz_original)
freetz_updated = add_fluent_kconfig(freetz_updated)

save_if_changed(mod_mk, mod_mk_original, mod_mk_updated)
save_if_changed(freetz_in, freetz_original, freetz_updated)

if dry_run:
    print("\nDRY-RUN: no files were modified.")
else:
    print("\nFluent Kconfig and packaging changes are ready.")
PY

if [[ "$DRY_RUN" == "0" ]]; then
    echo
    echo "Verification:"
    grep -n 'FREETZ_SKIN_fluent' "$MOD_MK" "$FREETZ_IN"
fi
