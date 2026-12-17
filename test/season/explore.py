"""Create candidate orders in a disposable field project. Print the winning receipts only."""
from pathlib import Path
import re, json, sys

# Substitute the actual gun and its supply cost. Each run still uses a fresh
# six-slot kit, the same 70-scrap opening allowance and the normal buyer.
def read(path):
    return {k:json.loads(v) for k,v in re.findall(r'const (\w+):=(\[.*?\])(?=\nconst|\s*$)',path.read_text(),re.S)}

def candidates(site,source):
    seen=set()
    issued=["repeater","nest","flak","mortar"]
    if site=="ferry": issued=["repeater","nest","ferry_hand","flak"]
    swap=["nest","flak","rack","watch","mortar","winch","pitch","decant"]
    if site=="ferry":swap=["nest","ferry_hand","rack","watch","flak","winch","mortar","capstan"]
    for base in ("GOOD","A","B"):
        for index,job in enumerate(swap):
            # One opening with normal guns, another without either gun.
            for start in ["repeater",issued[1+index%3]]:
                plan=[]
                for slot,job_or_branch in source[base]:
                    value=job_or_branch
                    if value=="sight":value=job
                    if start!="repeater" and value=="repeater":value=start
                    plan.append([slot,value])
                key=str((start,plan))
                if key not in seen:
                    seen.add(key)
                    yield {"base":base,"opening":start,"replace":job,"order":plan}
    for start in issued[1:]:
        for base in ("B","A","GOOD"):
            yield {"base":base,"opening":start,"replace":"sight","order":[[slot,start if v=="repeater" else v] for slot,v in source[base]]}

def crossings(source):
    # Reverse the two slips and try buying the other gun first. Keep late
    # hires independent of the starter, including the two reserve Ratchets.
    for base in ["B","GOOD"]:
        for start in ["nest","mortar","sight","ferry_hand"]:
            for other in ["repeater","nest"]:
                for counter in ["sight","mortar","rack","winch"]:
                    plan=[[slot,other if slot==1 and type(v)==str else counter if v=="sight" else v] for slot,v in source[base]]
                    if len({start}|{v for _,v in plan if type(v)==str})>6:continue
                    yield {"base":base,"opening":start,"replace":counter,"order":plan}

def landing(source):
    # Try an outer and inner screen backed by a long-range second row.
    for start in ("nest","sight","mortar","repeater"):
        for inner in ("repeater","nest"):
            for counter in ("winch","mortar","rack","sight"):
                for side in (0,1):
                    hires={1:inner,2:counter,4:"winch",5:"mortar",6:"repeater",3:"pitch",8:"mortar",9:counter}
                    plan=[[slot,hires[slot] if type(v)==str else side if slot==0 else v] for slot,v in source["A"]]
                    if len({start}|set(hires.values()))<=6:
                        yield {"base":"A","opening":start,"replace":counter,"order":plan}

def rafts(source):
    # A mooring crew on the diesel berth folds the floats that protect
    # the inbound convoy. Compare a berth-first buy to hiring after the tow.
    for key in "AB":
        for start in ("nest","mortar","sight","repeater"):
            for counter in ("winch","mortar","rack","sight"):
                for front in (False,True):
                    plan=[[slot,({2:counter,6:"capstan",9:counter if key=="A" else "mortar"}.get(slot,v) if type(v)==str else 1 if slot==6 else v)] for slot,v in source[key]]
                    if front:plan=[i for i in plan[:8] if i[0]!=6]+[i for i in plan if i[0]==6]+[i for i in plan[8:] if i[0]!=6]
                    if len({start}|{v for slot,v in plan if type(v)==str})<=6:
                        yield {"base":key,"opening":start,"replace":counter,"order":plan}

def mount(site):
    dest=Path("src/regional")/site/"orders.gd"
    source=read(dest)
    plans=list(rafts(source) if site=="ferry" else candidates(site,source))
    dest.write_text(re.sub(r'^const OPENERS:=.*$','',dest.read_text(),flags=re.M))
    with dest.open("a") as f:
        print('',file=f)
        print('const OPENERS:='+json.dumps({f'p{i}':r['opening'] for i,r in enumerate(plans)}),file=f)
        for i,r in enumerate(plans):print(f"const P{i}:="+json.dumps(r["order"]),file=f)
    gate=Path("test/season/gate.gd")
    gate.write_text(gate.read_text().replace("style not in STYLES","style not in STYLES and not style.begins_with('p')"))
    p=Path("test/season/runs.gd")
    s=p.read_text().replace("style not in Gate.STYLES","(style not in Gate.STYLES and not style.begins_with('p'))")
    p.write_text(s)
    print(len(plans))
if __name__=="__main__":mount(sys.argv[1])
