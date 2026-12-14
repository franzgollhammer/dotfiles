"""The script picker offers top-level helpers only: not lib/, itself or setup."""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


REPO = Path(__file__).resolve().parents[1]


class ScriptsRunTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="dotfiles-scripts-run-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.picked = self.root / "picked"
        bin_dir = self.root / "bin"
        bin_dir.mkdir()
        # Stand-in for fzf: record what the picker offers, then pick $CHOICE.
        fzf = bin_dir / "fzf"
        fzf.write_text('#!/bin/sh\ncat > "$PICKER_INPUT"\n'
                       '[ -n "$CHOICE" ] && echo "$CHOICE"\n')
        fzf.chmod(0o755)
        self.env = dict(os.environ, PATH=str(bin_dir) + os.pathsep + os.environ["PATH"],
                        PICKER_INPUT=str(self.picked), CHOICE="")
        self.env.pop("SCRIPTS", None)

    def run_picker(self, script, **env):
        result = subprocess.run([str(script)], env=dict(self.env, **env),
                                capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        return self.picked.read_text().splitlines(), result.stdout

    def executable(self, path, body="exit 0"):
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text("#!/bin/sh\n" + body + "\n")
        path.chmod(0o755)

    def test_offers_top_level_executables_and_runs_the_choice(self):
        scripts = self.root / "scripts"
        scripts.mkdir()
        shutil.copy2(REPO / "scripts/scripts_run", scripts / "scripts_run")
        self.executable(scripts / "tool_do", 'echo "ran tool_do"')
        self.executable(scripts / "dotfiles_setup")
        self.executable(scripts / "lib/tool_list")
        (scripts / "notes.txt").write_text("not executable\n")
        offered, _ = self.run_picker(scripts / "scripts_run")
        self.assertEqual(offered, ["tool_do"])
        _, output = self.run_picker(scripts / "scripts_run", CHOICE="tool_do")
        self.assertEqual(output, "ran tool_do\n")

    def test_repository_lib_helpers_stay_out_of_the_picker(self):
        lib = sorted(path.name for path in (REPO / "scripts/lib").iterdir())
        self.assertLessEqual({"dev_list_projects", "tmux_init_session"}, set(lib))
        offered, _ = self.run_picker(REPO / "scripts/scripts_run")
        self.assertIn("tmux_switch_session", offered)
        self.assertFalse(set(lib) & set(offered), offered)
        for hidden in ("lib", "scripts_run", "dotfiles_setup"):
            self.assertNotIn(hidden, offered)


if __name__ == "__main__":
    unittest.main()
