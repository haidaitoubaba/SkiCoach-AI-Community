"""Offline evidence selection, original timestamps and two-run consistency."""
import base64
import json
from pathlib import Path
import sys
import unittest
from unittest.mock import Mock,patch

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'06_Analysis_Engine'))
import pocket_video as movie
from replay_media import DATA, MOVIE


def turns():
    return [dict(number=i+1,a=i*130,b=i*130+duration,side=side,
                 coverage=100-gap,gap=gap,state=state)
            for i,(duration,side,gap,state) in enumerate([
                (121,-1,0,'ok'),(87,1,0,'ok'),(99,-1,0,'manual'),
                (91,1,4,'candidate'),(80,-1,0,'ok'),(60,1,0,'partial')])]


def fixture(key):
    data=json.dumps(dict(clip=key,method='manual',turns=turns())).encode()
    return DATA+data+b'</script>'+MOVIE+base64.b64encode(b'0000ftyp'+key.encode())+b'"'


class PhoneEvidence(unittest.TestCase):
    def test_mean_example_uses_selected_turns_and_prefers_no_gap_on_tie(self):
        info={'turns':turns()}
        self.assertEqual([t['number'] for t in movie.pick(info,[1,2,3,4,5])],[3,2])
        self.assertEqual([t['number'] for t in movie.pick(info,[1,4,5])],[1,4])
        self.assertEqual([t['number'] for t in movie.pick(info,[1,3,5])],[3])
        for ids in ([6],[True],[1,3,1],[0],[],[3,6]):
            with self.assertRaises(ValueError):
                movie.pick(info,ids)

    def test_shorter_lane_never_advances_into_unselected_next_turn(self):
        t=turns()[1]
        info={'sourceRange':[630,1600]}
        self.assertEqual(movie.source_frame(info,t,0),760)
        self.assertEqual(movie.source_frame(info,t,86),846)
        self.assertEqual(movie.source_frame(info,t,205),846)
        self.assertEqual(movie.source_frame({},t,86),216)
        self.assertEqual(movie.timestamp(1812),'01:00.40')

    def setup_pair(self):
        prior='a'*32
        current='b'*32
        store=Mock()
        store.replay.side_effect=fixture
        day=dict(clip=prior,method='manual',date='2025-01-17',turns=[{'num':n} for n in (1,2,5)])
        store.listing.return_value=dict(revision='d'*64,unreadable=0,days=[day])
        request=dict(name='saved-'+current+'.html',ids=[1,2,3,5],clip=current,english=True,title='Practice',
                     action='Film again.',side=-1,previous=prior,revision='d'*64,date='2025-01-18')
        return store,request

    def test_pair_keeps_saved_selection_first_and_matches_screen_side(self):
        store,request=self.setup_pair()

        def verify(_,sources,options):
            self.assertEqual([t['side'] for info,p,t in sources],[-1,-1])
            self.assertEqual([t['number'] for info,p,t in sources],[1,3])
            self.assertEqual([p.read_bytes()[8:].decode() for info,p,t in sources],
                             [request['previous'],request['clip']])
            self.assertEqual(options['earlierDate'],'2025-01-17')
            return b'ok'

        with patch.object(movie,'encode',side_effect=verify):
            self.assertEqual(movie.create(store,request),b'ok')

    def test_invalid_request_or_replaced_archive_does_not_export(self):
        store,request=self.setup_pair()
        with patch.object(movie,'encode') as writer:
            for changes in (dict(side=False),dict(side=0),dict(previous=request['clip']),
                            dict(clip='0'*32),dict(name='../new.mp4'),dict(action=' ' * 241),
                            dict(date='2025-01-09'),dict(date='2025-02-29'),dict(path='raw.mov')):
                with self.assertRaises(ValueError):
                    movie.create(store,{**request,**changes})
            with self.assertRaises(FileExistsError):
                movie.create(store,dict(request,revision='old'))
            writer.assert_not_called()

    def test_newer_revision_during_encode_discards_the_obsolete_pair(self):
        store,request=self.setup_pair()
        original=store.listing()
        store.listing.side_effect=[original,dict(original,revision='3'*64)]
        with patch.object(movie,'encode',return_value=b'old'):
            with self.assertRaises(FileExistsError):
                movie.create(store,request)
