import sys
import unittest
from pathlib import Path

import numpy as np

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
import camera
from trajectory import describe, filtered, project


class MotionTests(unittest.TestCase):
    def test_known_pan_rotation_zoom_and_moving_outliers(self):
        rng=np.random.default_rng(4)
        grid=rng.uniform([0,0],[540,960],(400,2))
        m=np.array([[1.01,-.015,23],[.015,1.01,-19]])
        q=grid@m[:,:2].T+m[:,2]
        q[::7]+=60
        estimate,quality=camera.fit(grid.astype('f'),q.astype('f'),(960,540))
        np.testing.assert_allclose(estimate[:2],m,atol=.001)
        self.assertEqual(quality[0],2)
        d=np.array([[0.,0.,168.]])
        ankle=np.array([[160.,148.]])+q[1]
        recovered=project(ankle,d,1,np.linalg.inv(estimate)[None])
        np.testing.assert_allclose(recovered[0],grid[1],atol=.001)

    def test_reject_unreliable_registration(self):
        p: np.ndarray=np.zeros((10,2),np.float32)
        self.assertIsNone(camera.fit(p,p,(960,540)))
        p=np.arange(100,dtype=np.float32).reshape(-1,2)
        self.assertIsNone(camera.fit(p,p,(960,540)))

    def test_mirrored_shapes_and_time(self):
        x: np.ndarray=np.arange(-50,51,dtype=float)
        p=np.c_[x*x/24,x]
        a=describe(p,100)
        b=describe(p*[-3,3]+[105,150],300)
        self.assertEqual(a,b)
        self.assertEqual(a['index'],50)
        self.assertEqual(a['window'],[38,62])
        self.assertEqual(a['shape'][50],0)
        self.assertEqual(a['shape'][0],100)

    def test_masking_and_straight_line(self):
        p=np.c_[np.arange(101.),np.arange(101.)]
        self.assertIsNone(describe(p,100))
        p[:,0]=(p[:,0]-50)**2/25
        p[46:52]=np.nan
        z=filtered(p)
        self.assertTrue(np.isnan(z[46:52]).all())
        self.assertIsNone(describe(z,100))
        p[0]=np.nan
        self.assertIsNone(describe(p,100))


class ReportScripts(unittest.TestCase):
    def test_single_turn_rejected_before_writing(self):
        import tempfile
        import cycles
        with tempfile.TemporaryDirectory() as folder:
            output = Path(folder) / 'single.html'
            for fields in ({}, {'audit': {'total': 1}}, {'audit': {'total': 1}, 'route': {'scene': ['sample']}}):
                with self.assertRaisesRegex(ValueError, 'Two complete turns'):
                    cycles.render([dict(fields, turns=[{}])], output)
                self.assertFalse(output.exists())

    def test_combined_report_script(self):
        import subprocess
        import tempfile
        import cycles
        with tempfile.TemporaryDirectory() as folder:
            page = Path(folder) / 'test.html'
            cycles.render([{'turns': [{}, {}], 'audit': {'total': 1}, 'route': {'scene': ['sample']}}], page)
            html = page.read_text()
            self.assertNotIn('<!--coach-->', html)
            self.assertIn('function reviewText(', html)
            for script in html.split('<script>')[1:]:
                subprocess.run(['node', '--check'], input=script.split('</script>')[0],
                               text=True, check=True)
