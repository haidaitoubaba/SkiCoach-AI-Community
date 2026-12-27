"""Exercise the startup recovery paths without internet or model weights."""
import hashlib
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import init_workspace as setup


class SetupTests(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.engine = Path(folder.name)
        engine = patch.object(setup, 'ENGINE', self.engine)
        engine.start()
        self.addCleanup(engine.stop)
        self.target = self.engine / 'pose.task'
        self.source = self.engine / 'download.task'
        self.good = b'valid test model'
        (self.engine / 'model.sha256').write_text(hashlib.sha256(self.good).hexdigest())

    def test_verified_cache_does_not_use_network(self):
        self.target.write_bytes(self.good)
        with patch.object(subprocess, 'run') as run:
            setup.model(None)
            setup.model(None, offline=True)
        run.assert_not_called()

    def test_offline_repair_preserves_original(self):
        self.target.write_bytes(b'damaged')
        with patch.object(subprocess, 'run') as run:
            with self.assertRaisesRegex(RuntimeError, 'offline'):
                setup.model(None, offline=True)
            self.source.write_bytes(b'wrong')
            with self.assertRaisesRegex(RuntimeError, 'checksum'):
                setup.model(self.source, offline=True)
            self.assertEqual(self.target.read_bytes(), b'damaged')
            self.source.write_bytes(self.good)
            setup.model(self.source, offline=True)
        run.assert_not_called()
        self.assertEqual(self.target.read_bytes(), self.good)
        backups = list(self.engine.glob('.work-previous-*/pose.task'))
        self.assertEqual([p.read_bytes() for p in backups], [b'damaged'])

    def test_interrupted_download_keeps_previous_model(self):
        self.target.write_bytes(b'old')
        with patch.object(subprocess, 'run', side_effect=subprocess.CalledProcessError(28, 'curl')):
            with self.assertRaisesRegex(RuntimeError, 'download failed'):
                setup.model(None)
        self.assertEqual(self.target.read_bytes(), b'old')
        self.assertFalse(list(self.engine.glob('.work-model-*')))

    def test_incomplete_repair_restores_original(self):
        env = self.engine / '.venv'
        env.mkdir()
        (env / 'original').touch()
        with self.assertRaises(FileNotFoundError):
            setup.install_verified(self.engine / 'missing', env)
        self.assertTrue((env / 'original').exists())

    def test_dependency_failure_does_not_displace_previous_environment(self):
        env = self.engine / '.venv'
        env.mkdir()
        (env / 'original').touch()
        with patch.object(subprocess, 'run', side_effect=[None, subprocess.CalledProcessError(1, 'uv')]):
            with self.assertRaises(subprocess.CalledProcessError):
                setup.repair_runtime()
        self.assertTrue((env / 'original').exists())
        self.assertFalse(list(self.engine.glob('.work-setup-*')))
