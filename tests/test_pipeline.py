"""Exercise the offline workflow in a disposable checkout with synthetic landmarks."""
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest
import zipfile

import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / '06_Analysis_Engine'))
from init_workspace import initialize
import coach
import share


class Pipeline(unittest.TestCase):
    def test_timing(self):
        turns = [dict(starts=[i], complete=True, side=s)
                 for i, s in [(0, 1), (30, -1), (75, 1), (105, -1)]]
        self.assertEqual(coach.timing(dict(turns=turns, n=150)), [1, 1.5, 50])
        turns[-1]['complete'] = False
        self.assertIsNone(coach.timing(dict(turns=turns, n=150))[2])

    def test_offline(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            initialize(root)
            engine = root / coach.E.name
            engine.mkdir()
            for path in coach.E.iterdir():
                if path.suffix in {'.py', '.tpl', '.json'}:
                    shutil.copy(path, engine)

            def run(tool, *args):
                subprocess.run([sys.executable, engine / (tool+'.py'), *args], check=True)

            source = root/'private-camera-name.mp4'
            work = root/'work'
            subprocess.run([coach.ff, '-v', 'error', '-f', 'lavfi', '-i',
                            'color=c=gray:s=180x320:r=30:d=1.2', '-c:v', 'libx264', source], check=True)
            run('track', 'scan', work, source)
            n = coach.read(work/'source.json')['n']
            points = np.ones((n, 13, 3))
            points[:, :, :2] = [[160,85],[135,100],[185,100],[120,120],[200,120],
                                [110,140],[210,140],[145,150],[175,150],[140,185],
                                [180,185],[135,215],[185,215]]
            np.savez(work/'raw.npz', track=np.tile([90,160,150],(n,1)), points=points)
            (work/'track.json').write_text('{"exclude":[[2,4]]}')
            (work/'poses').mkdir()
            for i in range(n):
                coach.cv.imwrite(str(work/'poses'/f'{i}.jpg'), np.zeros((320,320,3),np.uint8))
            run('track', 'smooth', work)
            self.assertEqual(np.load(work/'data.npy')[:,37].sum(), n-2)
            run('coach', 'draft', work)
            review = coach.read(work/'review.json')
            text = ['合成示例','Synthetic example']
            tag = '2000-01-01'
            for key in 'task terrain view level priority previous summary'.split():
                review[key] = text
            review.update(id=tag, date=tag, levels=[text]*4, targets=[text]*10, focus=15,
                          turns=[dict(starts=[0,7,14,21,28], peak=15, side=1, complete=False,
                                      pole=None, pole_note=text, notes=[text]*5, fixes=[text]*5)])
            for day in review['days']:
                day.update(range=[0,n], cue=text)
            (work/'review.json').write_text(json.dumps(review))
            run('coach', 'render', work)
            run('coach', 'archive', work, source)
            self.assertTrue((root/'03_Training_Plans'/f'{tag}.md').exists())
            dashboard = (root/'00_Training_Dashboard.html').read_text()
            self.assertIn(tag, dashboard)
            subprocess.run(['node','--check'],input=dashboard.split('<script>')[1].split('</script>')[0],
                           text=True,check=True)
            folder = root/'05_Sharing'/tag
            with zipfile.ZipFile(folder/'Ski-Share.zip') as z:
                html = z.read('Ski-Review.html').decode()
                self.assertNotIn(source.name, html)
                self.assertNotIn(coach.digest(source), html)
                for phrase in text:
                    self.assertIn(phrase, html)
            run('share', 'prepare', tag)
            self.assertFalse((folder/'.worker.json').exists())
            self.assertIsNone(share.saved(folder))


if __name__ == '__main__':
    unittest.main()
