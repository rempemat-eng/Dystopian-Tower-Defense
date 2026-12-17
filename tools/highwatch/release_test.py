"""Offline tests of hosted receipts. All fixtures are synthetic and temporary."""
from base64 import b64encode
import contextlib
import copy
import gzip
import io
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

import release
from budget import SETTINGS, STOCK


def pair(road):
    host = dict(SETTINGS, game='2.0.0', cpu='fixture', gpu='fixture', os='fixture', godot='fixture',
                driver='fixture', waves=18, greybox=road not in STOCK)
    first = [100000, 2000, 2500, 96000, 1500, 400, 1000000, 3, ['fixture'], 500]
    return [
        dict(host=host,stop=road,wave=wave,valid=True,frames=80,peak_calls=400,peak_prims=1000000,
             worst_ms=100,slow=first,slow_index=0,samples=[first.copy() for i in range(80)])
        for wave in (9,18)]


def log(road):
    result = []
    for row in pair(road):
        frames = row.pop('samples')
        result.append('PROXY '+json.dumps(row))
        for offset in (40,0,40):
            result.append('TIMES '+json.dumps([road,row['wave'],offset,frames[offset:offset+40]]))
    return '\n'.join(result)


def notices(group):
    joined = []
    for name in release.GROUPS[group]:
        data = b64encode(gzip.compress(log(name).encode())).decode()
        joined.extend(dict(message=f'PAIR {group}-{name} {i} {data[i:i+112]}') for i in range(0,len(data),112))
    return joined[::-1]


def fetch(route):
    if route.startswith('check-runs'):
        return notices(list(release.GROUPS)[int(route.split('/')[1]) - 1])
    if '/jobs?' in route:
        return {'jobs':[dict(id=i,head_sha='testsha',name=f'timings ({g})',conclusion='success')
                        for i,g in enumerate(release.GROUPS,1)]}
    return dict(head_branch='campaign-qa',path='.github/workflows/hosted-review.yml',
                conclusion='success',head_sha='testsha',run_attempt=1)


class ReceiptTests(unittest.TestCase):
    def test_missing_raw_offsets(self):
        lines = log('taps').splitlines()
        with self.assertRaises(ValueError):
            release.parse('taps','\n'.join(lines[:2]+lines[3:]))

    def test_notice_order_and_integrity(self):
        parts = notices('taps')
        scenes = release.collect('taps',parts+parts)
        self.assertEqual(scenes['thaw'],pair('thaw'))
        self.assertEqual(scenes['taps'],pair('taps'))
        with self.assertRaises(ValueError):
            release.collect('taps',parts+[{'message':'PAIR taps-taps 0 AAAA'}])
        with self.assertRaises(ValueError):
            release.collect('taps',parts[:-1])

    @patch.object(release, 'api', fetch)
    def test_no_borrowed_caps(self):
        run = release.load_run(77)
        scenes = run['jobs']['gallery']['scenes']
        for name in ('draw','gallery'):
            row = scenes[name][0]
            row['peak_calls'] = row['samples'][3][5] = 401
        other = run['jobs']['zero']['scenes']['thaw'][0]
        other['peak_calls'] = other['samples'][5][5] = 900
        rows,_,_ = release.analyze(run)
        self.assertEqual(len(rows),44)
        self.assertEqual([r[0] for r in rows if r[-1]],['draw','gallery'])

    @patch.object(release, 'api', fetch)
    def test_missing_job_and_wrong_preset(self):
        run = release.load_run(80)
        other = copy.deepcopy(run)
        del other['jobs']['beds']
        with self.assertRaises(ValueError):
            release.analyze(other)
        run['jobs']['taps']['scenes']['deadwater'][0]['host']['auto'] = True
        with self.assertRaises(ValueError):
            release.analyze(run)

    @patch.object(release, 'api', fetch)
    def test_lead_in_is_complete_and_visible(self):
        before, after = release.load_run(83), release.load_run(84)
        for job in after['jobs'].values():
            for scenes in job['scenes'].values():
                for scene in scenes:
                    scene['approach'] = copy.deepcopy(scene['samples'][:48])
        probe = after['jobs']['zero']['scenes']['thaw'][0]['approach']
        probe[2][0] = 353000
        table, failed = release.report(after)
        self.assertFalse(failed)
        self.assertIn('1 of 2,112 approach frames', table)
        self.assertIn('353.00', release.compare(before,after))
        probe.pop()
        with self.assertRaises(ValueError):
            release.analyze(after)

    @patch.object(release, 'api', fetch)
    def test_strict_gate_and_archive(self):
        first = release.load_run(81)
        row = first['jobs']['zero']['scenes']['thaw'][0]
        row['samples'][21][0] = 300000
        row['samples'][35][0] = 300001
        row['slow'],row['slow_index'],row['worst_ms'] = row['samples'][35],35,300.001
        with TemporaryDirectory() as tmp, contextlib.redirect_stdout(io.StringIO()):
            folder = Path(tmp)
            history = dict(format=1,runs=[first])
            self.assertEqual(release.write(history,folder),1)
            history['runs'].append(release.load_run(82))
            self.assertEqual(release.write(history,folder),0)
            self.assertIn('| The thaw line | zero | 9 | 36 |', (folder/'High.md').read_text())
            self.assertNotIn('| The thaw line | zero | 9 | 22 |', (folder/'High.md').read_text())
            self.assertEqual(json.loads(gzip.decompress((folder/'High.json.gz').read_bytes())),history)


if __name__ == '__main__':
    unittest.main()
