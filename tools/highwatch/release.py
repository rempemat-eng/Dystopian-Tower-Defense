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
    return results, limits, machines

def report(run):
    rows, limits, machines = analyze(run)
    out = []
    url = f"https://github.com/{REPO}/actions/runs/{run['id']}"
    out.append(f"## [{run['sha'][:9]}]({url}) • attempt {run['attempt']}")
    hit = [r for r in rows if r[-1]]
    total = sum(r[1]['frames'] for r in rows)
    out.append(f"{len(rows)-len(hit)} of {len(rows)} windows pass across {total:,} measured frames. "
               f"{sum('spike' in r[-1] for r in rows)} windows contain a spike over three times their median.")
    old = [r for r in rows if r[0] in STOCK]
    for i, label in [(3,'draw calls'), (4,'primitives')]:
        road,w,group,*_ = row = max(old,key=lambda r:r[i])
        out.append(f"The highest original count is {row[i]:,} {label} in {NAMES[road]}, wave {w['wave']} on {group}.")
    out.extend(['| Host job | Original controls | Call ceiling | Primitive ceiling |',
                '|---|---|---:|---:|'])
    for key, (calls, prims) in limits.items():
        controls = ', '.join(NAMES[n] for n in GROUPS[key] if n in STOCK)
        jid = run['jobs'][key]['job']
        out.append(f'| [{key}]({url}/job/{jid}) | {controls} | {calls:,} | {prims:,} |')
    for spec in sorted(set(machines.values())):
        jobs = ', '.join(k for k in machines if machines[k]==spec)
        cpu, gpu, os, engine, driver = spec
        out.append(f"\n{jobs} • macOS {os} • {cpu} • {gpu} • Godot {engine} • {driver}")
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
    folder.mkdir(parents=True,exist_ok=True)
    blob = json.dumps(history,separators=(',',':'),sort_keys=True).encode()
    (folder/'High.json.gz').write_bytes(gzip.compress(blob,mtime=0))
    (folder/'High.md').write_text('\n\n'.join(parts)+'\n')
    print(parts[6].splitlines()[1])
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
