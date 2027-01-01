"""Guard version binding and independent onboarding paths before any tag write."""
from pathlib import Path
import re
import unittest
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
from ci_verify import check_text

from scripts.release_notes import validate


class ReleaseNotes(unittest.TestCase):
    notes: str
    version: str

    @classmethod
    def setUpClass(cls):
        root = Path(__file__).resolve().parents[1]
        cls.notes = (root / 'docs/release-notes.md').read_text()
        cls.version = re.findall(r'^# (v\d+\.\d+\.\d+) ', (root / 'CHANGELOG.md').read_text(), re.M)[0]

    def test_current_version(self):
        validate(self.notes, self.version)

    def test_packaging_rejects_embedded_data(self):
        check_text('fixture.tpl', b'data:image/webp;base64,@@image@@')
        for data in (b'a' * 1300, b'ghp_' + b'x' * 24, b'plain' + bytes([0])):
            with self.assertRaises(ValueError):
                check_text('fixture.tpl', data)

    def test_packaging_accepts_only_the_reviewed_picture(self):
        picture = (Path(__file__).resolve().parents[1] / 'web/share.jpg').read_bytes()
        check_text('web/share.jpg', picture)
        with self.assertRaises(ValueError):
            check_text('web/share.jpg', picture + b'x')

    def test_stale_release(self):
        with self.assertRaises(ValueError):
            validate(self.notes, 'v0.0.0')

    def test_incomplete_body(self):
        for token in ('SkiCoach.command', '#user-content-chinese', '/releases/download/',
                      'docs/setup.md', '<a name="english"></a>',
                      'https://haidaitoubaba.github.io/turnpeek/'):
            with self.subTest(token=token), self.assertRaises(ValueError):
                validate(self.notes.replace(token, '', 1), self.version)
        with self.assertRaises(ValueError):
            validate(self.notes.replace('[English](#user-content-english)', '', 2), self.version)
