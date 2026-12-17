"""Collect a hosted-review.yml run, or verify its entire history offline.

python3 -B tools/highwatch/release.py --id RUN_ID
python3 -B tools/highwatch/release.py --verify
Returns 0 for a clean last run, 1 for a measured overrun, 2 for missing evidence.
"""
import argparse
import base64
import gzip
import json
from pathlib import Path
import re
import statistics
import subprocess
import sys
import time

sys.dont_write_bytecode = True
from budget import STOCK, UPPER, RETURN, metrics

SITES = STOCK + UPPER + RETURN
NAMES = dict(zip(SITES, [
    'Deadwater Pass','Limekiln Cut','Salt Exchange','Low Tide Works','Ropewalk',
    'Rag mill','Dry Dock 12','The thaw line','The long siphon','First draw',
    'Wind registry','Chain ferry','Filter beds','Snow gallery','Kilometre zero','Tap street']))
GROUPS = {
    'beds':'thaw deadwater canal siphon beds'.split(),
    'gallery':'thaw deadwater limekiln mill draw gallery'.split(),
    'zero':'thaw deadwater salt dock registry zero'.split(),
    'taps':'thaw deadwater coast ferry taps'.split()
}
REPO = 'rempemat-eng/Dystopian-Tower-Defense'
ROOT = Path(__file__).resolve().parents[2] / 'review/pass/2.0.0'


def check(ok, message):
    if not ok:
        raise ValueError(message)


def insert(table, key, value):
    check(key not in table or table[key] == value, f'Conflicting duplicate at {key}')
    table[key] = value


def concatenate(parts):
    merged = []
    offset = 0
    for pos, block in sorted(parts.items()):
        check(pos == offset and block, f'Expected offset {offset}, got {pos}')
        merged.append(block)
        offset += len(block)
    return merged


def parse(road, text):
    windows, samples = {}, {}
    for line in text.splitlines():
        if line.startswith('PROXY '):
            row = json.loads(line[6:])
            check(row['stop'] == road, f'Wrong road for {road}')
            insert(windows, row['wave'], row)
        if line.startswith('TIMES '):
            name, wave, offset, block = json.loads(line[6:])
            check(name == road, f'Mixed sample for {road}')
            insert(samples.setdefault(wave, {}), offset, block)
    check(len(samples) == 2 and samples.keys() == windows.keys(), f'Incomplete pair for {road}')
    result = []
    for wave, row in sorted(windows.items()):
        row['samples'] = [r for block in concatenate(samples[wave]) for r in block]
        metrics(row)
        result.append(row)
    return result


def collect(group, messages):
    # Each invocation receives exactly one check-run's annotations. The
    # offset starts at zero for EACH road. A notice step may cut anywhere.
    parts = {name: {} for name in GROUPS[group]}
    for item in messages:
        msg = item['message'].strip()
        if msg.startswith('PAIR '):
            _, stem, offset, block = msg.split()
            site, road = stem.split('-')
            check(site == group and road in parts, f'Foreign receipt {stem}')
            insert(parts[road], int(offset), block)
    scenes = {}
    for road, blocks in parts.items():
        check(blocks, f'No notices for {group}-{road}')
        data = base64.b64decode(''.join(concatenate(blocks)), validate=True)
        scenes[road] = parse(road, gzip.decompress(data).decode())
    return scenes


def api(path):
    for i in range(4):
        try:
            return json.loads(subprocess.check_output(['gh','api',f'repos/{REPO}/{path}']))
        except subprocess.CalledProcessError:
            if i == 3:
                raise
            time.sleep(4)


def load_run(rid, logs=None):
    info = api(f'actions/runs/{rid}')
    check(info['head_branch'] == 'campaign-qa' and info['path'].endswith('/hosted-review.yml')
          and info['conclusion'] == 'success', 'Expected completed successful campaign-qa hosted review')
    run = dict(id=rid, sha=info['head_sha'], attempt=info['run_attempt'], jobs={})
    for job in api(f'actions/runs/{rid}/jobs?per_page=100')['jobs']:
        name = re.fullmatch(r'timings \((\w+)\)', job['name'])
        check(name and name[1] in GROUPS and name[1] not in run['jobs'], 'Unexpected review job')
        group = name[1]
        check(job['head_sha'] == run['sha'] and job['conclusion'] == 'success',
              f'Wrong commit or incomplete {group} test')
        key = job['id']
        if logs:
            scenes = {}
            for road in GROUPS[group]:
                paths = list(logs.rglob(f'{group}-{road}.log'))
                check(len(paths) == 1, f'Expected one log for {group}-{road}')
                scenes[road] = parse(road, paths[0].read_text())
        else:
            messages = api(f'check-runs/{key}/annotations?per_page=100')
            scenes = collect(group, messages)
        run['jobs'][group] = dict(job=key, scenes=scenes)
    return run


def analyze(run):
    check(set(run['jobs']) == set(GROUPS), 'Expected one job per host group')
    check(len({j['job'] for j in run['jobs'].values()}) == 4, 'Duplicate check-run IDs')
    results, limits, machines = [], {}, {}
    for group, names in GROUPS.items():
        scenes = run['jobs'][group]['scenes']
        check(set(scenes) == set(names), f'Wrong road set for {group}')
        readings, hosts = [], set()
        for road in names:
            windows = scenes[road]
            count = windows[0]['host']['waves']
            check([w['wave'] for w in windows] == [(count+1)//2, count], f'Wrong waves for {road}')
            for w in windows:
                h = w['host']
                check(w['stop'] == road and h['waves'] == count and h['game'] == '2.0.0'
                      and h['greybox'] == (road not in STOCK), f'Wrong scene or version for {road}')
                hosts.add(tuple(h[k] for k in ('cpu','gpu','os','godot','driver')))
                vals = metrics(w)
                frames = w['samples']
                check(vals[0] > 0 and vals[1] > 0 and all(len(f) == 10 for f in frames)
                      and w['slow'] == frames[w['slow_index']] and w['slow'][0] == round(vals[3]*1000),
                      f'Bad rendered sample in {road}')
                readings.append((road,w,*vals))
        check(len(hosts) == 1, f'{group} host changed')
        machines[group] = hosts.pop()
        controls = [r for r in readings if r[0] in STOCK]
        caps = tuple(max(r[i] for r in controls) for i in (2,3))
        limits[group] = caps
        for road,w,calls,prims,med,worst,multiple in readings:
            issues = []
            if calls > caps[0]:
                issues.append('calls')
            if prims > caps[1]:
                issues.append('primitives')
            if multiple > 3:
                issues.append('spike')
            results.append((road,w,group,calls,prims,med,worst,multiple,issues))
    modes = {'approach' in w for _,w,*_ in results}
    check(len(modes) == 1, 'Cannot compare different approach methods in one survey')
    if True in modes:
        for road,w,*_ in results:
            lead = w['approach']
            check(len(lead) == 48 and all(len(r)==10 and r[0]>0 for r in lead),
                  f'Incomplete approach in {road}')
    return results, limits, machines


def approach(rows):
    if 'approach' not in rows[0][1]:
        return ['The opening survey simulated the 48 approach ticks without drawing them, then presented the last state '
                '12 times. Its intervals remain below, including first presentation effects.']
    out = ['### Lead-in checks','',
           'The same 48 steps from 23.3 to 24.1 s now render as the order advances. The driver presents a frame per '
           'simulation tick, so these intervals are a separate check for first use. The 12 settling draws and the '
           'real-time test at 24.1 s are unchanged. Peaks during the approach are included here even if they sit '
           'outside the timed gate. The raw archive keeps every approach draw.']
    peaks = []
    for road,w,job,*_ in rows:
        frames = w['approach']
        med = statistics.median([t[0] for t in frames])
        for i,(dt,update,pre,draw,post,calls,prims,count,arrivals,_) in enumerate(frames,1):
            peaks.append((dt/med,road,job,w['wave'],i,dt,med,draw,update,arrivals))
    high = max(peaks,key=lambda r:r[5])
    out.append(f"The slowest approach draw took {high[5]/1000:.2f} ms on {NAMES[high[1]]}, "
               f"wave {high[3]}, job {high[2]}, frame {high[4]}. "
               f"{sum(row[0]>3 for row in peaks)} of {len(peaks):,} approach frames exceeded three times their approach median.")
    if any(p[0]>3 for p in peaks):
        out.append('\n| Stop | Job | Wave | Lead frame | Total ms | Median ms | Ratio | Update ms | Draw ms | First seen |\n'
                   '|---|---|---:|---:|---:|---:|---:|---:|---:|---|')
        for ratio,road,job,wave,i,dt,med,draw,update,arrivals in peaks:
            if ratio>3:
                out.append(f"| {NAMES[road]} | {job} | {wave} | {i} | {dt/1000:.2f} | {med/1000:.2f} | "
                           f"{ratio:.3f}× | {update/1000:.2f} | {draw/1000:.2f} | {', '.join(arrivals) or '–'} |")
    return out


def compare(first,last):
    old = analyze(first)[0]
    recent = analyze(last)[0]
    if 'approach' in old[0][1] or 'approach' not in recent[0][1]:
        return ''
    out = ['## Original survey and live lead-in', '',
           'Each row gives the worst frame across every tested job for that stop. The original time includes the '
           'first live presentation. The three right columns give the current lead-in, the timed run and the '
           'largest ratio within either series. Every repeated control and every spike remains below.', '',
           '| Stop | Original worst ms | Original ratio | Lead-in worst ms | Timed worst ms | Highest ratio, either |',
           '|---|---:|---:|---:|---:|---:|']
    for road in SITES:
        prior = [r for r in old if r[0] == road]
        current = [r for r in recent if r[0] == road]
        leads = [[f[0] for f in r[1]['approach']] for r in current]
        peak = max(max(r[7] for r in current),max(max(times)/statistics.median(times) for times in leads))
        out.append(f"| {NAMES[road]} | {max(r[6] for r in prior):.2f} | {max(r[7] for r in prior):.3f}× | "
                   f"{max(max(times) for times in leads)/1000:.2f} | {max(r[6] for r in current):.2f} | {peak:.3f}× |")
    out.extend(['', '### The thaw line • first live draw', '',
                'The [fixed-step replay](../../../tools/highwatch/thaw_trace.gd) shows two Ratchet shots in the nominal 0.1 s '
                'after the 24.1 s hold. The original preparation skipped drawing similar shots at 23.3 and 23.5 s. '
                'Frame 2 was the first advancing frame in every measured window. Compare it with the same frame '
                'after rendering the approach. The slowest earlier draw is shown too. A draw callback can include '
                'driver or host stalls. These samples alone cannot identify shader compilation.', '',
           'The 2.0 reference trace emitted 2,555 earlier Ratchet shots, starting about 9.5 s into wave 1. '
           'All share the same tracer draw path. The seek discards those earlier events while advancing the simulation. '
           'This creates a first presentation in wave 11 that a player reaching it normally will already have seen. '
           'No extra preload went into the game. Check the first volley of wave 1 on the physical Mac.', '',
                '| Job | Wave | Original frame 2 ms | New frame 2 ms | Peak approach ms | New timed peak ms |',
                '|---|---:|---:|---:|---:|---:|'])
    for road,w,job,*fields in old:
        if road!='thaw' or w['wave']!= (w['host']['waves']+1)//2:
            continue
        updated = next(r for r in recent if r[0]==road and r[1]['wave']==w['wave'] and r[2]==job)
        prior = w['samples'][1][0]/1000.
        current = updated[1]['samples'][1][0]/1000.
        lead = max(r[0] for r in updated[1]['approach'])/1000.
        out.append(f"| {job} | {w['wave']} | {prior:.2f} | {current:.2f} | {lead:.2f} | {updated[6]:.2f} |")
    return '\n'.join(out)


def report(run):
    rows, limits, machines = analyze(run)
    out = []
    url = f"https://github.com/{REPO}/actions/runs/{run['id']}"
    out.append(f"## [{run['sha'][:9]}]({url}) • attempt {run['attempt']}\n")
    hit = [r for r in rows if r[-1]]
    total = sum(r[1]['frames'] for r in rows)
    out.append(f"{len(rows)-len(hit)} of {len(rows)} windows pass across {total:,} measured frames. "
               f"{sum('spike' in r[-1] for r in rows)} windows contain a spike over three times their median.")
    over = [r for r in rows if r[0] not in STOCK and any(x in r[-1] for x in ('calls','primitives'))]
    later = [r for r in rows if r[0] not in STOCK]
    out.append(f"{len(later)-len(over)}/{len(later)} windows on stops 09–16 fit both original render ceilings.")
    old = [r for r in rows if r[0] in STOCK]
    for i, label in [(3,'draw calls'), (4,'primitives')]:
        road,w,group,*_ = row = max(old,key=lambda r:r[i])
        out.append(f"The highest original count is {row[i]:,} {label} in {NAMES[road]}, wave {w['wave']} on {group}.")
    out.extend(['', '| Host job | Original controls | Call ceiling | Primitive ceiling |',
                '|---|---|---:|---:|'])
    for key, (calls, prims) in limits.items():
        controls = ', '.join(NAMES[n] for n in GROUPS[key] if n in STOCK)
        jid = run['jobs'][key]['job']
        out.append(f'| [{key}]({url}/job/{jid}) | {controls} | {calls:,} | {prims:,} |')
    for spec in sorted(set(machines.values())):
        jobs = ', '.join(k for k in machines if machines[k]==spec)
        cpu, gpu, os, engine, driver = spec
        out.append(f"\n{jobs} • macOS {os} • {cpu} • {gpu} • Godot {engine} • {driver}")
    out.append('')
    out.extend(approach(rows))
    out.extend(['\n### Midpoint and finale','',
                '| Stop | Job | Wave | Frames | Calls | Primitives | Median ms | Worst ms | Worst / median | Gate |',
                '|---|---|---:|---:|---:|---:|---:|---:|---:|---|'])
    spikes = []
    for road,w,job,calls,prims,med,worst,ratio,reason in sorted(rows,key=lambda r:(SITES.index(r[0]),r[2],r[1]['wave'])):
        verdict = ', '.join(reason) if reason else 'pass'
        out.append(f"| {SITES.index(road)+1:02} {NAMES[road]} | {job} | {w['wave']} | {w['frames']} | "
                   f"{calls:,} | {prims:,} | {med:.2f} | {worst:.2f} | {ratio:.3f}× | {verdict} |")
        median = statistics.median([f[0] for f in w['samples']])
        for i,(dt,step,before,draw,after,c,p,n,seen,nodes) in enumerate(w['samples'],1):
            if dt > 3*median:
                spikes.append(f"| {NAMES[road]} | {job} | {w['wave']} | {i} | {dt/1000:.2f} | {dt/median:.3f}× | "
                              f"{step/1000:.2f} | {before/1000:.2f} | {draw/1000:.2f} | {after/1000:.2f} | "
                              f"{n} | {', '.join(seen) or '–'} |")
    out.append('\n### Every interval above three times the median\n')
    if spikes:
        out.extend(['Frame numbers start at one in each window. Update is part of the interval before draw. '
                    'Draw measures elapsed time between engine callbacks and can include waiting. '
                    'The first appearance of a type in the window does not establish a cause.\n',
                    '| Stop | Job | Wave | Frame | Total ms | Ratio | Update ms | Before draw ms | Draw ms | After draw ms | Traffic | First seen |',
                    '|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|', *spikes])
    else:
        out.append('No such intervals observed in these windows.')
    return '\n'.join(out), bool(hit)


def write(history, folder):
    check(history['format'] == 1 and history['runs'], 'Empty or unknown release bundle')
    parts = ['# High on the hosted Mac • all 16 stops',
             'These are relative checks on virtual Macs. The physical M4 Max result is still due. '
             'Run both tests from Settings on the M4 to check the actual display rate and uncapped headroom.',
             'Each job runs original stops alongside its two later stops. Every later stop must fit the highest '
             'original draw call and primitive counts on that same host. Each ceiling is independent. '
             'Every window, including controls, fails if even one frame exceeds three times its own median. '
             'All checks use unrounded frame times. The last scan comes first. Earlier scans keep their outliers.',
             'The reference order plays at 1× on High with the HUD, shadows and 4× MSAA. The window and world are 1920×1080. '
             'The centred camera uses 35° tilt and 165% zoom. The cap and VSync are off. '
             'One fresh game per stop advances the same purchases from midpoint to finale. Each sample begins '
             '24.1 seconds into the wave and covers eight seconds of simulation. A long frame advances at most 150 ms '
             'of simulation but its full elapsed time counts. Loading and seeks sit outside the windows.',
             'Stops 01–08 dispatch through the campaign desk. Stops 09–16 use the test dispatch into the live regional controller. '
             'The legacy greybox field identifies the dispatch path. The later stops use their current models, lights and traffic.',
             'Recheck every interval offline with `python3 -B tools/highwatch/release.py --verify` from the project root. '
             'The raw [frame records](High.json.gz) store elapsed, update, before draw, draw and after draw in microseconds, '
             'then calls, primitives, live traffic count, newly seen types and node count.']
    last = None
    for run in reversed(history['runs']):
        body, failed = report(run)
        if last is None:
            last = failed
        parts.append(body)
    delta = compare(history['runs'][0],history['runs'][-1])
    if delta:
        parts.insert(2,delta)
    folder.mkdir(parents=True,exist_ok=True)
    blob = json.dumps(history,separators=(',',':'),sort_keys=True).encode()
    (folder/'High.json.gz').write_bytes(gzip.compress(blob,mtime=0))
    (folder/'High.md').write_text('\n\n'.join(parts)+'\n')
    print(parts[-len(history['runs'])].splitlines()[2])
    print(folder/'High.md')
    return int(last)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    action = ap.add_mutually_exclusive_group(required=True)
    action.add_argument('--id',type=int,help='completed hosted-review workflow run')
    action.add_argument('--verify',action='store_true',help='rebuild the report offline from the saved raw intervals')
    ap.add_argument('--output',type=Path,default=ROOT)
    ap.add_argument('--logs',type=Path,help='optional unpacked log artifacts for this exact run instead of notices')
    args = ap.parse_args()
    file = args.output/'High.json.gz'
    history = json.loads(gzip.decompress(file.read_bytes())) if file.exists() else {'format':1,'runs':[]}
    if args.id:
        current = load_run(args.id,args.logs)
        same = [r for r in history['runs'] if (r['id'],r['attempt']) == (current['id'],current['attempt'])]
        if not same:
            history['runs'].append(current)
        else:
            check(same == [current], 'Different evidence for the same workflow attempt')
    return write(history,args.output)


if __name__ == '__main__':
    try:
        sys.exit(main())
    except (ValueError,KeyError,IndexError,TypeError,OSError,EOFError,subprocess.CalledProcessError) as exc:
        print(f'Cannot verify hosted frames. {exc}',file=sys.stderr)
        sys.exit(2)
