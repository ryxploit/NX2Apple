"""tools/build-ios-shell: the argument checks, which run before anything is built (LNPANDY/NX2Apple#1628).

Each case stops in the script's own checks, so no Mac, Xcode or game is needed."""
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / 'build-ios-shell'


def run(*args):
    return subprocess.run(['bash', str(SCRIPT), *args], capture_output=True, text=True, timeout=30)


class BuildIosShellArgs(unittest.TestCase):
    def test_help_lists_the_options(self):
        r = run('--help')
        self.assertEqual(r.returncode, 0)
        for option in ('--keys', '--team', '--device', '--no-data', '--skip-build'):
            self.assertIn(option, r.stdout)

    def test_unknown_option_fails(self):
        r = run('--nope')
        self.assertNotEqual(r.returncode, 0)
        self.assertIn('unknown option', r.stderr)

    def test_missing_games_folder_fails(self):
        r = run()
        self.assertNotEqual(r.returncode, 0)
        self.assertIn('games folder', r.stderr)

    def test_missing_keys_fails(self):
        with tempfile.TemporaryDirectory() as d:
            r = run(d)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn('prod.keys', r.stderr)

    def test_device_without_team_fails(self):
        with tempfile.TemporaryDirectory() as d:
            keys = Path(d) / 'prod.keys'
            keys.write_text('')
            r = run(d, '-k', str(keys), '--device', 'x')
        self.assertNotEqual(r.returncode, 0)
        self.assertIn('--team', r.stderr)


if __name__ == '__main__':
    unittest.main()
