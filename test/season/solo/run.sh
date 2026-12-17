#!/usr/bin/env bash
# Run from a campaign tree, after Godot import.
# With no shard argument, run all legal jobs at this stop on one fork.
set -euo pipefail
SITE=${1:?a site on stops 09 to 16}
FORK=${2:?Q or E}
SHARD=${3:-all}
case "$FORK" in Q|E) ;; *) exit 2 ;; esac
case "$SHARD" in 0|1|all) ;; *) exit 2 ;; esac
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(pwd)
if [[ -z "${GODOT:-}" ]]; then
    if [[ -x "$ROOT/godot" ]]; then GODOT="$ROOT/godot"; else GODOT=godot; fi
fi
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
cp "$HERE/prepare.py" "$WORK/"
cp "$HERE/solo.gd.in" "$WORK/solo.gd"
python3 "$WORK/prepare.py" "$ROOT"
export WORK ROOT GODOT SITE FORK SHARD
timeout 120 "$GODOT" --headless --path "$ROOT" -s "$WORK/solo.gd" -- "$SITE" list > "$WORK/roster" 2>&1 || { head -12 "$WORK/roster"; exit 1; }
python3 - <<'PY'
from pathlib import Path
import os
root=Path(os.environ['WORK'])
stamp=[s.split()[1:] for s in (root/'roster').read_text().splitlines() if s.startswith("JOBS ")]
assert len(stamp)==1, (root/'roster').read_text()[:500]
keys=stamp[0]
count={'siphon':19,'draw':20,'registry':20,'ferry':21,'beds':21,'gallery':22,'zero':22,'taps':22}[os.environ['SITE']]
assert len(keys)==len(set(keys))==count
shard=os.environ['SHARD']
if shard!='all':keys=keys[int(shard)::2]
(root/'expected').write_text(' '.join(keys))
(root/'chunks').write_text(''.join(str(i)+' '+','.join(keys[i::3])+'\n' for i in range(3)))
PY
# Each process reuses the same Godot imports, but every order has a fresh game.
xargs -n2 -P3 bash -c '
    log="$WORK/$1.log"
    timeout 590 "$GODOT" --headless --path "$ROOT" -s "$WORK/solo.gd" -- "$SITE" "$FORK" "$2" > "$log" 2>&1 || {
        grep -A3 -E "ERROR|SCRIPT|Invalid|Parse" "$log" |head -15 || true
        echo "::error::$SITE $FORK worker $1 failed on $2"
        exit 1
    }
    if grep -qE "ERROR|SCRIPT" "$log"; then grep -A2 -E "ERROR|SCRIPT" "$log" |head -10; exit 1; fi
' _ < "$WORK/chunks"
python3 - <<'PY'
from pathlib import Path
import base64,gzip,os,json
root=Path(os.environ['WORK'])
site,fork=os.environ['SITE'],os.environ['FORK']
keys=(root/'expected').read_text().split()
rows=[json.loads(s[4:]) for f in sorted(root.glob('*.log')) for s in f.read_text().splitlines() if s.startswith('REF ')]
assert all(r["paid_opener"] and not r["sales"] and r["opening"]+r["income"]==r["spent"]+r["scrap"] for r in rows)
assert sorted(keys)==sorted(r['job'] for r in rows), (keys,[r['job'] for r in rows])
raw=[]
for row in sorted(rows,key=lambda r:keys.index(r['job'])):
    assert (row['site'],row['policy'])==(site,fork) and row['phase'] in ('won','lost')
    line=f"SUM {site} {row['job']} {fork} {row['phase']} W{row['wave']} {row['water']} left {len(row['installed'])} posts {row['spent']} spent {row['scrap']} unspent {row['moved']} moved"
    print(line)
    raw.extend([line,'REF '+json.dumps(row,separators=(',',':'),sort_keys=True)])
ledger=('\n'.join(raw)+'\n').encode()
if os.environ.get('LEDGER'):Path(os.environ['LEDGER']).write_bytes(ledger)
data=base64.b64encode(gzip.compress(ledger,mtime=0)).decode()
for i in range(0,len(data),3400):print(f'::notice::DATA {i:05d} {data[i:i+3400]}')
PY
