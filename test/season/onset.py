"""Run a short list of alternate purchases in a disposable mounted project.

Input is a JSON list of records with opening, berth (optional), order, and
an optional id. Test the same dispatches and costs as the normal pilot.
"""
import json
from pathlib import Path
import re
import sys

def prepare(site, plans):
    if site not in ('siphon','draw','registry','ferry'):
        raise ValueError(site)
    if not 1 <= len(plans) <= 12:
        raise ValueError('Use one to twelve alternatives')
    if not Path("src/regional").joinpath(site, 'orders.gd').is_file():
        raise ValueError('Mount the field driver in a scratch tree first')
    def valid(word):
        return isinstance(word,str) and re.fullmatch('[a-z][a-z_0-9]{0,20}',word)
    jobs={}
    for i,plan in enumerate(plans):
        key=plan.get('id', 'p'+str(i))
        if not re.fullmatch(r'p[0-9]{1,3}',key) or key in jobs:
            raise ValueError(key)
        opening, order, berth = plan['opening'],plan['order'],plan.get('berth',0)
        if not valid(opening) or type(berth)!=int or not 0<=berth<50 or not 1<=len(order)<=75:
            raise ValueError(key)
        for slot,job in order:
            if type(slot)!=int or not 0<=slot<50 or not (valid(job) or (type(job)==int and job in (0,1))):
                raise ValueError((key,slot,job))
        jobs[key]=plan
    # Only data literals enter the scratch order book. Never interpolate
    # operator input as a command or a resource path.
    dest=Path("src/regional")/site/"orders.gd"
    text=re.sub(r'^const (OPENERS|BERTH):=.*$','',dest.read_text(),flags=re.M)
    text+='\nconst OPENERS:='+json.dumps({k:j['opening'] for k,j in jobs.items()})
    text+='\nconst BERTH:='+json.dumps({k:j.get('berth',0) for k,j in jobs.items()})
    for k,j in jobs.items():
        text+='\nconst '+k.upper()+':='+json.dumps(j['order'])
    dest.write_text(text+'\n')
    gate=Path("test/season/gate.gd")
    text=gate.read_text().replace('const STYLES:=[','const STYLES:=['+','.join(map(json.dumps,jobs))+',')
    gate.write_text(text)
    meter=Path("test/frontier/line/pressure.gd")
    text=meter.read_text().replace('if contact:\n\t\tquiet=0','if contact:\n\t\tif not current.has("first"):current.first=tick*.1\n\t\tquiet=0')
    meter.write_text(text)
    return list(jobs)

def summary(path):
    lines=path.read_text().splitlines()
    record=next((json.loads(x[4:]) for x in lines if x.startswith('REF ')),None)
    if not record:
        print('::notice::'+path.stem+' '+next((x for x in lines if x.startswith('FLAG ')),'failed'))
        return
    line=next(x for x in lines if x.startswith('SUM '))
    first=record['pressure'][0]
    pct=100*first['idle']/record['rows'][0][5]
    print(f"::notice::{line} W1 reach {first['reach']:.1f}% idle {pct:.1f}% first {first.get('first',-1):.1f}s")

if __name__=='__main__':
    if sys.argv[1]=='report':
        for name in sorted(Path('.').glob('p[0-9]*.log')):
            summary(name)
    else:
        print('\n'.join(prepare(sys.argv[1],json.load(sys.stdin))[int(sys.argv[2])::2]))
