"""Check complete logs of the two drill schedules and three orders and publish a per-wave balance report."""
from argparse import ArgumentParser
from pathlib import Path
import json

SITES = dict(zip('deadwater limekiln salt coast canal mill dock thaw'.split(),
                 ('Deadwater Pass', 'Limekiln Cut', 'Salt Exchange', 'Low Tide Works',
                  'Ropewalk', 'Rag mill', 'Dry Dock 12', 'The thaw line')))
CAP = (4, 6, 5)
MODES = ('Relief', 'Standard', 'Drought')
TARGET = ((18, 20), (14, 17), (4, 9))
OUT = Path('review/pass/1.5.0')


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
    if row['player'] == 'plus':
        assert row['salvage'] > 0 and row['casts']
        for wave, spell, tick, price in row['casts']:
            assert 1 <= wave <= len(waves) and tick < waves[wave-1][5]
            assert list(SITES).index(row['site']) + 1 >= {'spill': 1, 'charge': 3, 'blockade': 5}[spell]
            assert price == {'spill': 60, 'charge': 80, 'blockade': 70}[spell]
        return '' if won else 'Assisted order lost'
    assert not row['spills'] and not row['casts']
    if good:
        assert row['salvage'] > 0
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


def end(row):
    return row['rows'][-1][0]


def result(row):
    return str(end(row)) if end(row) else 'Lost W'+str(len(row['rows']))


def report(runs):
    mistakes = {k: issue for k, r in runs.items() if (issue := check(r))}
    score = [48-sum(1 for k in mistakes if k[0] == d and k[3] != 'plus') for d in 'AB']
    lines = ['# Eight stops · 1.5.0', '',
        f'**No spells** · A at half health passed **{score[0]}/48**. B at 67% and 33% passed **{score[1]}/48**. '
        'Each comparison uses the same untrained first-visit crews, on the same difficulty, without retries or buying back reserve.', '',
        '**GOOD** reinvests and salvages. **WEAK** buys four posts with up to four refits, then leaves scrap idle. '
        '**GOOD + spells** follows the GOOD purchase order with the real cost of emergency casts deducted. '
        'Each order uses a rehearsed cast time for its stop and difficulty. Spending on a spell can defer a refit. A player learning the timing may see different results.', '',
        'The reserve is water through Rag mill, then diesel and heating oil. A loss names the wave. '
        'The change column measures the extra reserve at the end of the shift, including any difference caused by delayed purchases.', '',
        '| Stop | Difficulty | A GOOD | A WEAK | A GOOD + spells | Change | Casts | B GOOD | B WEAK |',
        '|---|---|---:|---:|---:|---:|---|---:|---:|']
    gains = []
    for site,name in SITES.items():
        for mode,label in enumerate(MODES):
            good,weak,plus = (runs['A',site,mode,p] for p in ('good','weak','plus'))
            delta = end(plus)-end(good)
            gains.append((delta,good['stock']-end(good)))
            casts = ', '.join(f'W{wave} '+{'spill':'B','charge':'A','blockade':'Z'}[s]
                              for wave,s,_,_ in plus['casts']) or 'None'
            extra = [result(runs['B',site,mode,p]) for p in ('good','weak')]
            lines.append('| '+' | '.join([name,label,result(good),result(weak),result(plus),
                                         f'{delta:+}',casts]+extra)+' |')
    room = [d for d,left in gains if left >= 2]
    lines += ['', 'B costs 60 scrap for Spillway, A costs 80 for Blasting charge and Z costs 70 for Roadblock. '
              'Those keys are independent of the two drill schedules.', '',
              f'{sum(2 <= d <= 4 for d in room)} of {len(room)} shifts with room to save two or more finished 2–4 higher. '
              f'{24-len(room)} were already within one unit of full. No reserve bonus is awarded for casting.', '',
              '## Checks', '',
              'Relief aims for 18–20 and 6–12. Standard aims for 14–17 with a first loss of at most 3 on waves 4–6, '
              'and up to 5 or a defeat on waves 9–10. Drought aims for 4–9 and defeat on waves 7–8. '
              'A dispatch can take at most 4, 6 or 5 respectively. The assisted run measures the difference separately.', '']
    lines += [f'- {d} · {SITES[s]} · {MODES[m]} · {p.upper()} — {issue}' for (d,s,m,p),issue in sorted(mistakes.items())] or ['Both schedules met every no-spell target.']
    lines += ['', '## Wave ledger', '', 'Each cell shows **reserve / unspent scrap**. A dash follows a lost shift.']
    for d,plan in [('A','Half health'),('B','Two thresholds')]:
        for mode,label in enumerate(MODES):
            lines += ['',f'### {d} · {plan} · {label}', '',
                '| Stop | Order | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Peak loss |',
                '|---|---|' + '---:|'*11]
            for site,name in SITES.items():
                for player in (('good','weak','plus') if d=='A' else ('good','weak')):
                    r = runs[d,site,mode,player]
                    ws = r['rows']
                    reserve = [r['stock']] + [w[0] for w in ws]
                    peak = max(a-b for a,b in zip(reserve,reserve[1:]))
                    data = [name, 'GOOD + spells' if player=='plus' else player.upper()]
                    data += [f'{w[0]}/{w[1]}' for w in ws]+['—']*(10-len(ws))
                    lines.append('| '+' | '.join(data+[str(peak)])+' |')
    lines += ['', '## Reproduce', '',
        'Run at the project root after import in Godot 4.7.2.', '', '```sh',
        'godot --headless -s test/frontier/line/references.gd > half.log',
        'godot --headless -s test/frontier/line/references.gd -- '+','.join(SITES)+' 0,1,2 good,weak B > twice.log',
        'python3 tools/reference_report.py half.log twice.log', '```', '',
        'The test steps the game in tenths of a second and checks each ledger. The four pilot files sit alongside the harness. '
        '[Raw rows](Shifts.json) record reserve, scrap, posts, refit count, arrivals that drew stock and elapsed ticks. '
        'Casts give wave, spell, tick and scrap paid. With no arguments the report tool validates the committed data and tables.', '']
    return '\n'.join(lines),score


def main():
    args = ArgumentParser(description=__doc__)
    args.add_argument('logs', nargs='*', type=Path)
    opts = args.parse_args()
    data = OUT/'Shifts.json'
    md = OUT/'Difficulty.md'
    items = [json.loads(line[4:]) for p in opts.logs for line in p.read_text().splitlines()
             if line.startswith('REF ')] if opts.logs else json.loads(data.read_text())
    runs = {(r['drill'],r['site'],r['mode'],r['player']):r for r in items}
    if len(runs)!=len(items) or len(runs)!=120:
        raise SystemExit(f'Expected 120 unique runs, got {len(runs)} across {len(items)} records')
    text,score = report(runs)
    if opts.logs:
        OUT.mkdir(parents=True,exist_ok=True)
        data.write_text('[\n'+',\n'.join(json.dumps(runs[k],sort_keys=True) for k in sorted(runs))+'\n]\n')
        md.write_text(text)
    elif md.read_text()!=text:
        raise SystemExit('Stale report')
    print(f'A {score[0]}/48, B {score[1]}/48 in band')
    raise SystemExit(int(score!=[48,48] or any(r['phase']!='won' for r in items if r['player']=='plus')))


if __name__ == '__main__':
    main()
