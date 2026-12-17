"""Repeat selected candidates, keep all other purchases available when withholding the new role."""
from pathlib import Path
import json,sys
site,wing=sys.argv[1:3]
if len(sys.argv)==4:
    for raw in Path(sys.argv[3]).read_text().splitlines():
        r=json.loads(raw.split(" ",1)[1])
        if r["phase"]=="won" and r["paid"] and sum(t[3] for t in r["installed"] if t[0]=="ball")>0:
            print(r["policy"],r["variant"],"omit")
    raise SystemExit

orders=json.loads(Path(__file__).with_name("selected.json").read_text())
for i,row in enumerate(orders[site]):
    if i%2!=int(wing):continue
    seed,variant=row
    print(seed,variant,'full')
    if 8<=variant<24:print(seed,variant,'omit')
