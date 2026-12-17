"""The kraxl installer without Homebrew, with stand-ins for uname and curl."""

import hashlib
import io
from pathlib import Path
import shutil
import subprocess
import tarfile
import tempfile
import unittest


REPO = Path(__file__).resolve().parents[1]
INSTALLER = REPO / "scripts/lib/kraxl_install"


class KraxlInstallTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="dotfiles-kraxl-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.home = self.root / "home with spaces"
        self.target = self.home / ".local/bin/kraxl"
        self.bin = self.root / "bin"
        self.bin.mkdir()
        self.env = {"HOME": str(self.home), "PATH": f"{self.bin}:/usr/bin:/bin"}

        # A release with a script that answers like kraxl, and the installer
        # with the checksum of that release.
        text = INSTALLER.read_text()
        self.version = next(line.split("=")[1] for line in text.splitlines()
                            if line.startswith("version="))
        self.archive = self.root / "release.tar.gz"
        program = f"#!/bin/sh\necho kraxl {self.version}\n".encode()
        with tarfile.open(self.archive, "w:gz") as archive:
            for name, data in (("LICENSE", b"MIT"), ("kraxl", program)):
                info = tarfile.TarInfo(name)
                info.size, info.mode = len(data), 0o755
                archive.addfile(info, io.BytesIO(data))
        digest = hashlib.sha256(self.archive.read_bytes()).hexdigest()
        lines = [f"sha256_arm64={digest}" if line.startswith("sha256_arm64=") else line
                 for line in text.splitlines()]
        self.installer = self.root / "kraxl_install"
        self.installer.write_text("\n".join(lines) + "\n")
        self.installer.chmod(0o755)

        self.urls = self.root / "urls"
        self.executable("uname", '[ "$1" = -m ] && echo "${MACHINE:-aarch64}" || echo "${SYSTEM:-Linux}"')
        self.executable("curl", f'''for url; do :; done
echo "$url" >> "{self.urls}"
while [ "$1" != --output ]; do shift; done
cp "{self.archive}" "$2"''')
        if not shutil.which("sha256sum", path="/usr/bin:/bin"):
            self.executable("sha256sum", 'exec shasum -a 256 "$@"')

    def executable(self, name, body):
        script = self.bin / name
        script.write_text("#!/bin/sh\n" + body + "\n")
        script.chmod(0o755)

    def install(self, *args, expected=0, **env):
        result = subprocess.run([str(self.installer), *args], env=dict(self.env, **env),
                                capture_output=True, text=True, check=False)
        self.assertEqual(result.returncode, expected, result.stdout + result.stderr)
        return result

    def test_checksums_are_filled_in(self):
        for name in ("sha256_amd64", "sha256_arm64"):
            self.assertRegex(INSTALLER.read_text(), rf"(?m)^{name}=[0-9a-f]{{64}}$")

    def test_installs_once_and_replaces_another_version(self):
        self.install()
        self.assertEqual([path.name for path in self.target.parent.iterdir()], ["kraxl"])
        self.assertIn(f"/{self.version}/kraxl_linux_arm64.tar.gz", self.urls.read_text())
        self.assertIn("OK", self.install().stdout)
        self.assertEqual(len(self.urls.read_text().splitlines()), 1)

        self.target.write_text("#!/bin/sh\necho kraxl v0.0.1\n")
        self.install()
        self.assertIn(self.version, self.target.read_text())

    def test_wrong_checksum_installs_nothing(self):
        result = self.install(MACHINE="x86_64", expected=1)
        self.assertIn("does not match", result.stderr)
        self.assertEqual(list(self.target.parent.iterdir()), [])

    def test_keeps_another_program_of_that_name(self):
        self.target.parent.mkdir(parents=True)
        self.target.write_text("#!/bin/sh\necho something else\n")
        self.target.chmod(0o755)
        self.install(expected=1)
        self.assertIn("something else", self.target.read_text())

    def test_dry_run_and_unsupported_systems_write_nothing(self):
        self.assertIn("INSTALL", self.install("--dry-run").stdout)
        self.install(SYSTEM="Darwin", expected=1)
        self.install(MACHINE="riscv64", expected=1)
        self.install("--unknown", expected=2)
        self.assertFalse(self.home.exists())


if __name__ == "__main__":
    unittest.main()
