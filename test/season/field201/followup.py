"""Repeat selected candidates, keep all other purchases available when withholding the new role."""
from pathlib import Path
import json,sys
site,wing=sys.argv[1:]
orders=json.loads(Path(__file__).with_name("selected.json").read_text())
for i,row in enumerate(orders[site]):
    if i%2!=int(wing):continue
    seed,variant=row
    print(seed,variant,'full')
    if 8<=variant<24:print(seed,variant,'omit')
