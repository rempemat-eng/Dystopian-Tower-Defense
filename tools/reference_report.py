"""Check complete logs of the two players and publish a per-wave balance report."""
from argparse import ArgumentParser
from pathlib import Path
import json

SITES = dict(zip('deadwater limekiln salt coast canal mill dock thaw'.split(),
                 ('Deadwater Pass', 'Limekiln Cut', 'Salt Exchange', 'Low Tide Works',
                  'Ropewalk', 'Rag mill', 'Dry Dock 12', 'The thaw line')))
CAP = (4, 6, 5)
MODES = ('Relief', 'Standard', 'Drought')
TARGET = ((18, 20), (14, 17), (4, 9))
OUT = Path('review/pass/1.4.8')


def check(row):
    mode = row['mode']
    good = row['player'] == 'good'
    stock = row['stock']
    waves = row['rows']
    water = [w[0] for w in waves]
    cost = [a-b for a,b in zip([stock]+water, water)]
    loss = next((i+1 for i,d in enumerate(cost) if d), None)
    won = row['phase'] == 'won'
    last = water[-1]
    assert stock == (20,20,15)[mode] and 0 <= last <= stock
    assert min(cost) >= 0 and max(cost) <= CAP[mode], row
    assert (won and len(water)==10 and last>0) or (row['phase']=='lost' and last==0)
    assert all(0 < w[5] < 2000 and w[1] >= 0 for w in waves)
    if good:
        assert row['salvage'] > 0 and len(row['spills']) == 1
        lo,hi = TARGET[mode]
        if not won or not lo <= last <= hi:
            return f'Expected {lo}–{hi}'
        if mode == 1 and (loss not in (4,5,6) or cost[loss-1] > 3):
            return 'First Standard hit outside waves 4–6 or above 3'
    else:
        assert not row['spills'] and waves[-1][2] == 4 and waves[-1][3] <= 4, row
        if mode == 0 and not (won and 6 <= last <= 12):
            return 'Expected 6–12'
        if mode == 1 and not ((won and last <= 5) or (not won and len(water) in (9,10))):
            return 'Expected 1–5 or defeat on wave 9–10'
        if mode == 2 and (won or len(water) not in (7,8)):
            return 'Expected defeat on wave 7–8'
    return ''


def report(runs):
    lines = ['# Regional Line · 1.4.8', '',
        'These tests measure repeatable orders. Human win rates are still unknown. Both players start each stop with its first-visit crews, no training, no retries and no purchases of water, diesel or oil. Each player follows the same orders on all three difficulties of a given stop. GOOD spends during the shift, banks wrecks and makes one successful release. WEAK stops at four posts and at most four refits, leaves salvage to automatic collection and makes no release.', '',
        'Each cell gives **reserve / unspent scrap** after that wave. A dash means the shift already ended. Relief and Standard open at 20, Drought at 15. A paid release uses the same exposed reserve as a ram. After the tank seals, a Picker can still steal a wreck and a raider can still spoil a no-leak objective.', '',
        'Relief aims for 18–20 and 6–12. Standard aims for 14–17 with a first small loss on waves 4–6, and up to 5 or a defeat in waves 9–10. Drought aims for 4–9 and defeat in waves 7–8. The last column checks these targets and the maximum debit on any one wave.', '']
    faults = []
    for mode,label in enumerate(MODES):
        lines += [f'## {label} · up to {CAP[mode]} per wave', '',
            '| Stop | Order | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Peak loss | Check |',
            '|---|---|' + '---:|'*11 + '---|']
        for site,name in SITES.items():
            for player in ('good','weak'):
                r = runs[site,mode,player]
                issue = check(r)
                if issue:
                    faults.append(f'{name} · {label} · {player.upper()} — {issue}')
                ws = r['rows']
                reserve = [r['stock']] + [w[0] for w in ws]
                peak = max(a-b for a,b in zip(reserve,reserve[1:]))
                data = [name, player.upper()]+[f'{w[0]}/{w[1]}' for w in ws]+['—']*(10-len(ws))
                lines.append('| '+' | '.join(data+[str(peak),issue or 'Pass'])+' |')
        lines.append('')
    lines += ['## Exceptions', ''] + (faults or ['All 48 lines met their bands.']) + ['', '## Reproduce', '',
        'Run `godot --headless -s test/frontier/line/references.gd > shifts.log` at the repository root, then `python3 tools/reference_report.py shifts.log`. The test steps the game in tenths of a second and checks each ledger. The four pilot files sit alongside the harness. The JSON file records each wave’s reserve, scrap, posts, refit count, arrivals that drew stock and elapsed simulation ticks, in that order. Passing multiple partial logs requires exactly one run per combination.', '']
    return '\n'.join(lines),faults


def main():
    args = ArgumentParser(description=__doc__)
    args.add_argument('logs', nargs='*', type=Path)
    opts = args.parse_args()
    data = OUT/'Shifts.json'
    md = OUT/'Difficulty.md'
    items = [json.loads(line[4:]) for p in opts.logs for line in p.read_text().splitlines()
             if line.startswith('REF ')] if opts.logs else json.loads(data.read_text())
    runs = {(r['site'],r['mode'],r['player']):r for r in items}
    if len(runs)!=len(items) or len(runs)!=48:
        raise SystemExit(f'Expected 48 unique runs, got {len(runs)} across {len(items)} records')
    text,misses = report(runs)
    if opts.logs:
        data.write_text('[\n'+',\n'.join(json.dumps(runs[k],sort_keys=True) for k in sorted(runs))+'\n]\n')
        md.write_text(text)
    elif md.read_text()!=text:
        raise SystemExit('Stale report')
    print(f'{48-len(misses)}/48 in band',*misses,sep='\n')
    raise SystemExit(int(bool(misses)))


if __name__ == '__main__':
    main()
