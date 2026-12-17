"""Compare only native model crops from upgrade_proof.gd at equal scale."""
import argparse
import csv
from itertools import combinations
from pathlib import Path
import sys
import numpy as np
from PIL import Image

LABELS = ['Issue', 'II', 'III', 'Q1', 'Q2', 'Q3', 'E1', 'E2', 'E3']
EDGES = [(0,1), (1,2), (2,3), (3,4), (4,5), (2,6), (6,7), (7,8)]

def crop(panel, i, play):
    x = 28 + i % 3 * 748
    y = 146 + i // 3 * 544
    if play:
        x += 452
        y += 96
        return panel[y:y+276, x:x+284]
    y += 55
    return panel[y:y+358, x:x+452]

def changes(a,b):
    # A small shading difference or single-channel renderer jitter should
    # not allow two copies of the same kit to pass as different upgrades.
    return int(np.count_nonzero(np.max(np.abs(a-b),axis=2) >= 32))

def main():
    p = argparse.ArgumentParser()
    p.add_argument('sheets',type=Path)
    p.add_argument('--compare',type=Path)
    args = p.parse_args()
    items = sorted(args.sheets.glob('*.png'))
    w = csv.writer(sys.stdout,lineterminator='\n')
    w.writerow(['job','from','to','close pixels','play pixels','old play pixels'])
    assert len(items)==19
    faults=[]
    with (args.sheets/'Prices.csv').open() as f:
        prices=list(csv.DictReader(f))
    for item in items:
        job = item.stem
        series=[x for x in prices if x['crew']==job]
        assert [row['stage'] for row in series]==LABELS,job
        assert len({row['path'] for row in series})==9,job
        panel=np.asarray(Image.open(item).convert('RGB'),dtype=np.int16)
        assert panel.shape==(1840,2288,3),job
        if args.compare:
            old = np.asarray(Image.open(args.compare/item.name).convert('RGB'),dtype=np.int16)
        for a,b in combinations(range(9),2):
            play=changes(crop(panel,a,True),crop(panel,b,True))
            if not play:
                faults.append((job,a,b,'identical'))
            if (a,b) in EDGES:
                close=changes(crop(panel,a,False),crop(panel,b,False))
                if play<100 or close<400:
                    faults.append((job,a,b,close,play))
                before=changes(crop(old,a,True),crop(old,b,True)) if args.compare else ''
                w.writerow([job,LABELS[a],LABELS[b],close,play,before])
    if faults:
        raise SystemExit('Inspect the following steps: '+str(faults))

if __name__=='__main__':
    main()
