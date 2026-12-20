"""Regression tests for scripts/add-fluent-skin-config.sh.

The fixtures mirror the relevant upstream Freetz-NG fragments
(config/ui/freetz.in and make/pkgs/mod/mod.mk, master branch). In
particular, upstream ends the "at least one skin" depends-on list at
FREETZ_SKIN_phoenix with NO trailing `&&` continuation -- the case the original
installer got wrong.

Run: python3 -m unittest discover -s tests -v  (requires bash + python3)
"""
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
SCRIPT = REPO_ROOT / "scripts" / "add-fluent-skin-config.sh"

MOD_MK = """$(PKG)_EXCLUDED += $(if $(FREETZ_SKIN_cuma),,usr/share/*/cuma)
$(PKG)_EXCLUDED += $(if $(FREETZ_SKIN_phoenix),,usr/share/*/phoenix)
$(PKG)_EXCLUDED += $(if $(FREETZ_STYLE_COLORED),usr/share/style/colorscheme-grey.css,usr/share/style/colorscheme-colored.css)
"""

FREETZ_IN = (
    '\tcomment "CAUTION: You should select at least one skin."\n'
    '\tdepends on \\\n'
    '\t\t!FREETZ_SKIN_cuma && \\\n'
    '\t\t!FREETZ_SKIN_legacy && \\\n'
    '\t\t!FREETZ_SKIN_newfreetz && \\\n'
    '\t\t!FREETZ_SKIN_phoenix\n'
    '\n'
    '\tconfig FREETZ_SKIN_phoenix\n'
    '\t\tbool "phoenix"\n'
    '\t\tdefault n\n'
    '\t\thelp\n'
    '\t\t\tMain color red, menu at top.\n'
    '\t\t\tSize: about 15 kB (uncompressed)\n'
)


@unittest.skipUnless(shutil.which("bash"), "bash is required")
class InstallerTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        mod_mk = self.root / "make/pkgs/mod"
        mod_mk.mkdir(parents=True)
        (mod_mk / "mod.mk").write_text(MOD_MK)
        freetz = self.root / "config/ui"
        freetz.mkdir(parents=True)
        (freetz / "freetz.in").write_text(FREETZ_IN)

    def tearDown(self):
        self.tmp.cleanup()

    def run_installer(self, *args):
        return subprocess.run(
            ["bash", str(SCRIPT), *args],
            cwd=self.root, capture_output=True, text=True,
        )

    def read(self, *parts):
        return (self.root.joinpath(*parts)).read_text()

    def test_fresh_apply(self):
        result = self.run_installer()
        self.assertEqual(result.returncode, 0, result.stderr)
        mod_mk = self.read("make", "pkgs", "mod", "mod.mk")
        self.assertIn(
            "$(PKG)_EXCLUDED += $(if $(FREETZ_SKIN_fluent),,usr/share/*/fluent)",
            mod_mk,
        )
        freetz = self.read("config", "ui", "freetz.in")
        self.assertIn("!FREETZ_SKIN_phoenix && \\\n\t\t!FREETZ_SKIN_fluent\n", freetz)
        self.assertIn('config FREETZ_SKIN_fluent', freetz)
        self.assertTrue((self.root / "make/pkgs/mod/mod.mk.bak").exists())

    def test_idempotent(self):
        self.assertEqual(self.run_installer().returncode, 0)
        first = (self.read("make", "pkgs", "mod", "mod.mk"),
                 self.read("config", "ui", "freetz.in"))
        result = self.run_installer()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(first, (self.read("make", "pkgs", "mod", "mod.mk"),
                                 self.read("config", "ui", "freetz.in")))
        self.assertEqual(self.read("config", "ui", "freetz.in").count("FREETZ_SKIN_fluent"), 2)

    def test_dry_run_changes_nothing(self):
        result = self.run_installer("--dry-run")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("FREETZ_SKIN_fluent", result.stdout)
        self.assertEqual(self.read("make", "pkgs", "mod", "mod.mk"), MOD_MK)
        self.assertEqual(self.read("config", "ui", "freetz.in"), FREETZ_IN)
        self.assertFalse((self.root / "make/pkgs/mod/mod.mk.bak").exists())

    def test_broken_freetz_in_writes_nothing(self):
        # Remove the phoenix anchor from freetz.in: the run must fail
        # and mod.mk must stay untouched (no half-patched tree).
        (self.root / "config/ui/freetz.in").write_text(FREETZ_IN.replace(
            "!FREETZ_SKIN_phoenix", "!FREETZ_SKIN_other"))
        result = self.run_installer()
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(self.read("make", "pkgs", "mod", "mod.mk"), MOD_MK)

    def test_missing_file_fails(self):
        (self.root / "make/pkgs/mod/mod.mk").unlink()
        result = self.run_installer()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Missing file", result.stderr)


if __name__ == "__main__":
    unittest.main()
