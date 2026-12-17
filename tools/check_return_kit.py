"""Verify the M2 review kit against its image crops, prices and footage."""
import csv
import json
import re
import subprocess
from pathlib import Path

import numpy as np
from PIL import Image

from measure_fittings import EDGES, LABELS, changes, crop

ROOT = Path(__file__).resolve().parents[1]
PACK = ROOT / 'review/pass/1.8.0'
KIT = PACK / 'kit'
PLAN = ROOT / 'review/next'
CREWS = ('ball', 'ferry', 'bore')
FLEET = ('shutter', 'salvage', 'lineboat', 'ballast', 'clearing', 'cornice',
         'manifold', 'mainhead')


def prices_and_kit(job):
    with (KIT / f'{job}-prices.csv').open() as f:
        rows = list(csv.DictReader(f))
    assert [r['stage'] for r in rows] == LABELS, job
    names = {r['fitting'].split('/')[0].strip().casefold() for r in rows}
    assert len(names) == 9 and '' not in names, job
    assert all(r['concept'] == job for r in rows)
    assert int(rows[0]['price']) == int(rows[0]['total'])
    for row in rows:
        assert int(row['sell']) == int(row['total']) * 65 // 100
        assert (row['next'] == '0') == (row['stage'] in ('Q3', 'E3'))
    with Image.open(KIT / f'{job}-refits.png') as picture:
        panel = np.asarray(picture.convert('RGB'), dtype=np.int16)
    for start, end in EDGES:
        a, b = rows[start], rows[end]
        assert int(a['total']) + int(b['price']) == int(b['total'])
        assert a['next'] == b['price']
        counts = [changes(crop(panel, start, play), crop(panel, end, play))
                  for play in (False, True)]
        assert min(counts) > 0, (job, a['stage'], b['stage'])
        yield [job, a['stage'], b['stage'], *map(str, counts)]


def footage(job):
    n = 18 if job in CREWS else 6
    info = json.loads(subprocess.check_output([
        'ffprobe', '-v', 'error', '-show_streams', '-of', 'json',
        str(KIT / f'{job}.mp4')]))
    streams = {s['codec_type']: s for s in info['streams']}
    movie = streams['video']
    assert (movie['width'], movie['height']) == (1920, 1080), job
    assert int(movie['nb_frames']) == 12 * n, job
    assert streams['audio']['codec_name'] == 'aac', job
    for kind in ('video', 'audio'):
        assert abs(float(streams[kind]['duration']) - n) < .05, (job, kind)


def scale_and_fleet():
    with (PACK / 'Scale.csv').open() as stream:
        rows = {row['ID']:row for row in csv.DictReader(stream)}
    assert len(rows)==38 and set(FLEET)<=rows.keys()
    for col in ('Length','Footprint'):
        assert max(rows,key=lambda key:float(rows[key][col]))=='mainhead'
    assert float(rows['mainhead']['Length']) > 1.25*float(rows['draw']['Length'])
    for new in ('salvage','ballast','cornice','mainhead'):
        assert float(rows[new]['Length']) > 1.5*float(rows['hauler']['Length'])
    with Image.open(PACK / 'Livery.png') as sheet:
        assert sheet.size==(1920,1576)
        sheet.verify()
    for job in CREWS + FLEET:
        left=592 if job in CREWS else 1160
        with Image.open(PACK / 'pairs' / f'{job}.png') as pair, Image.open(KIT / f'{job}.png') as art:
            assert pair.size==(2280-left,518)
            assert pair.crop((0,263,2280-left,518)).tobytes()==art.crop((left,941,2280,1196)).convert('RGB').tobytes()


def main():
    scale_and_fleet()
    for doc in (PLAN / 'FullGame.md', PACK / 'README.md', PACK / 'Scale.md', PACK / 'Changes.md'):
        for link in re.findall(r'\]\(([^)]+)\)', doc.read_text()):
            if not link.startswith(('http', '#')):
                assert (doc.parent / link.split('#')[0]).exists(), link
    for stop in range(9, 17):
        plan, = (PLAN / 'plans').glob(f'{stop:02}-*.png')
        with Image.open(plan) as image:
            image.verify()
    with (KIT / 'Visibility.csv').open() as f:
        measurements = list(csv.reader(f))[1:]
    assert measurements == [r for job in CREWS for r in prices_and_kit(job)]
    for job in CREWS + FLEET:
        with Image.open(KIT / f'{job}.png') as image:
            image.verify()
        footage(job)
    print('8 plans, 27 prices and refunds, 24 changes, 11 sheets and 11 films passed')


if __name__ == '__main__':
    main()
