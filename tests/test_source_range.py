"""Excerpts keep one source identity and map user edits back to source time."""
import json
import sys
import tempfile
import subprocess
import unittest
from pathlib import Path

import cv2 as cv
import numpy as np

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
import track
import quick
import source_range
from turn_windows import bounds


class SourceRangeTests(unittest.TestCase):
    def test_rejects_invalid_ranges_before_decoding(self):
        for pair in ('',[],[None],[[0,29],None],[[-1,30],None],[[True,90],None],
                     [[5.0,60],None],[[100,2592001],None],[None,[20,60]]):
            with self.subTest(pair=pair),self.assertRaises(ValueError):
                source_range.pair(pair,False)
        self.assertEqual(source_range.pair([[0,30],[41,71]],True),((0,30),(41,71)))

    def test_exclusive_end_and_absolute_edit_round_trip(self):
        windows=((23,340),(51,235))
        original=[[(23,56),(71,204),(212,340)],[(51,106),(106,235)]]
        local=[]
        for turns,window in zip(original,windows):
            point=[window[0]/30,.4,.3]
            text='\n'.join(f'{a/30:.2f} {b/30:.2f}' for a,b in turns)
            pick,shifted=source_range.local(point,text,window)
            self.assertEqual(pick,[0.,.4,.3])
            local.append(bounds(shifted))
        self.assertEqual(source_range.original(local,windows),
                         [[list(t) for t in turns] for turns in original])
        for pick,edits in (([.1,.4,.5],''),([340/30,.4,.5],''),(None,'0 4'),(None,'9 12')):
            with self.assertRaises(ValueError):
                source_range.local(pick,edits,windows[0])

    def test_first_and_last_kept_frames_and_same_original(self):
        def read(folder):
            media=cv.VideoCapture(str(folder/'Ski-Review.mp4'))
            frames=[]
            try:
                while True:
                    ok,image=media.read()
                    if not ok:break
                    frames.append(image[12:50,12:50].mean())
            finally:media.release()
            return np.array(frames)
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp)
            for rate in (24,60):
                with self.subTest(rate=rate):
                    clip=root/f'phone-{rate}.mp4'
                    # A visible intensity clock. Identity, length and alignment
                    # checks are independent of motion estimation.
                    subprocess.run([track.ff,'-v','error','-f','lavfi','-i',
                      f"nullsrc=size=80x80:r={rate}:duration=3,geq=lum=20+N*{60/rate:.2f}:cb=128:cr=128",
                      '-c:v','libx264','-crf','0',str(clip)],check=True)
                    full,part=root/f'all{rate}',root/f'part{rate}'
                    track.scan(clip,full,diagnostics=False)
                    track.scan(clip,part,diagnostics=False,window=(17,68))
                    self.assertEqual(len(read(full)),90)
                    self.assertEqual(len(read(part)),51)
                    np.testing.assert_allclose(read(part),read(full)[17:68],atol=1)
                    original=json.loads((full/'source.json').read_text())
                    trimmed=json.loads((part/'source.json').read_text())
                    self.assertEqual(trimmed['sourceRange'],[17,68])
                    def key(meta):
                        return quick.evidence(meta,np.zeros((meta['n'],38)),np.ones(meta['n'],bool))['clip']
                    self.assertEqual(key(original),key(trimmed))
                    with self.assertRaisesRegex(ValueError,'Excerpt'):
                        track.scan(clip,root/f'beyond{rate}',diagnostics=False,window=(52,175))


    def test_camera_delay_is_neither_lost_nor_padded_with_frozen_evidence(self):
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp)
            clip=root/'phone.mov'
            # A movie where the audio clock starts half a second before the
            # first picture. Each frame has a different visible brightness.
            subprocess.run([track.ff,'-v','error','-itsoffset','0.5','-f','lavfi','-i',
                "nullsrc=size=96x160:r=30:duration=3,geq=lum=20+2*N:cb=128:cr=128,setsar=4/3",
                '-f','lavfi','-i','anullsrc=r=48000:cl=mono:d=3.5',
                '-fps_mode','passthrough','-c:a','aac','-c:v','libx264','-crf','0',str(clip)],check=True)
            levels=[]
            for k,(window,expected) in enumerate([(None,[15,105]),((4,80),[15,80]),((30,80),[30,80])]):
                work=root/str(k)
                track.scan(clip,work,window=window,diagnostics=False)
                meta=json.loads((work/'source.json').read_text())
                self.assertEqual(meta.get('sourceRange'),expected)
                self.assertEqual(meta['n'],expected[1]-expected[0])
                self.assertEqual([meta['width'],meta['height']],[128,160])
                cap=cv.VideoCapture(str(work/'Ski-Review.mp4'))
                try:
                    levels.append([float(cap.read()[1].mean()) for _ in range(meta['n'])])
                finally:
                    cap.release()
                point,changes=source_range.local([1.5,.5,.1],'1.00 2.50',meta['sourceRange'])
                self.assertAlmostEqual(point[0],1.5-expected[0]/30)
                self.assertEqual(source_range.selection([1.5,.5,.1],window,expected),point)
                start=(window[0] if window else 0)/30
                self.assertEqual(source_range.selection([start,.5,.1],window,expected),[0.,.5,.1])
                if window:
                    with self.assertRaises(ValueError):
                        source_range.selection([start-1/30,.4,.5],window,expected)
                self.assertEqual(source_range.original([bounds(changes)],[meta['sourceRange']]),[[[30,75]]])
            np.testing.assert_allclose(levels[0][:65],levels[1],atol=1)
            np.testing.assert_allclose(levels[0][15:65],levels[2],atol=1)

    def test_a_vfr_pause_cannot_multiply_one_pose_into_many_observations(self):
        import auto_track
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp)
            clip=root/'paused.mp4'
            subprocess.run([track.ff,'-v','error','-f','lavfi','-i',
                'color=white:size=160x192:rate=30:duration=4',
                '-vf',"drawbox=x=56:y=36:w=30:h=103:c=black:t=fill,select='not(between(n,40,57))'",
                '-fps_mode','passthrough','-c:v','libx264',str(clip)],check=True)
            for k,(window,expected) in enumerate([(None,[[40,58]]),((51,112),[[0,7]]),((58,110),[])]):
                work=root/str(k)
                track.scan(clip,work,window=window,diagnostics=False)
                meta=json.loads((work/'source.json').read_text())
                self.assertEqual(meta.get('holds',[]),expected)
                auto_track.locate(work)
                self.assertEqual(json.loads((work/'track.json').read_text())['exclude'],expected)
                if not k:
                    with self.assertRaisesRegex(ValueError,'held picture'):
                        auto_track.selection([40/30,.5,.35],meta)
                    self.assertIsNotNone(auto_track.selection([58/30,.5,.35],meta))

    def test_a_constant_rate_export_does_not_turn_a_freeze_into_more_poses(self):
        import auto_track
        with tempfile.TemporaryDirectory() as tmp:
            root=Path(tmp)
            clip=root/'regular.mp4'
            # All frames have distinct presentation times. A slow camera
            # repeats pairs normally. An editor then copies one picture.
            def frame(i):
                photo: np.ndarray=np.full((192,160,3),235,np.uint8)
                tick=17 if 36<=i<54 else i//2
                x=70+round(23*np.sin(tick*.24))
                cv.rectangle(photo,(x-14,36),(x+14,142),(22,32,48),-1)
                return photo.tobytes()
            subprocess.run([track.ff,'-v','error','-f','rawvideo','-r','30',
                '-pix_fmt','bgr24','-s','160x192','-i','pipe:0',
                '-c:v','libx264','-pix_fmt','yuv420p',str(clip)],check=True,
                input=b''.join(frame(i) for i in range(96)))
            work=root/'run'
            track.scan(clip,work,diagnostics=False)
            self.assertFalse(json.loads((work/'source.json').read_text()).get('holds'))
            auto_track.locate(work)
            meta=json.loads((work/'source.json').read_text())
            self.assertEqual(meta.get('holds'),[[35,54]])
            self.assertEqual(json.loads((work/'track.json').read_text())['exclude'],[[35,54]])
            with self.assertRaisesRegex(ValueError,'held picture'):
                auto_track.selection([46/30,.5,.35],meta)

    def test_weak_motion_and_leading_stills_are_not_evidence_of_a_freeze(self):
        from picture_holds import RepeatedPictures
        seen=RepeatedPictures()
        for i in range(64):
            photo: np.ndarray=np.full((320,180,3),224,np.uint8)
            # A fixed camera and a small, low-contrast subject. Wait at
            # both ends, with a very slow but continuous change in between.
            x=72+max(0,min(i-9,44))/4
            cv.circle(photo,(round(16*x),160*16),12*16,(174,)*3,-1,cv.LINE_AA,shift=4)
            seen.add(i,photo)
        self.assertEqual(seen.spans,[])

    def test_exact_and_visual_holds_form_nonoverlapping_intervals(self):
        from picture_holds import RepeatedPictures
        seen=RepeatedPictures()
        for i in range(24):
            value=60 if 5<=i<=12 else 104+2*i
            seen.add(i,np.full((120,90,3),value,np.uint8))
        mask: np.ndarray=np.zeros(24,bool)
        mask[0:2]=True
        mask[7:16]=True
        mask[21:]=True
        self.assertEqual(seen.merge(mask),[[0,2],[6,16],[21,24]])
