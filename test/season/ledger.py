#!/usr/bin/env python3
"""Regional road tests. Usage: python3 ledger.py path/to/REF outdir [--strict].

Reads JSONL emitted by test/season/runs.gd. A "REF " prefix is optional.
Requires six real 1x orders per stop. Matching 2x orders are optional.
No repo, network, display, templates or third-party modules required.
"""
import argparse
from collections import Counter
import hashlib
import json
import math
from pathlib import Path
import sys

SITES={
    "siphon":(9,"The long siphon","Water","Toll collector"),
    "draw":(10,"First draw","Medicine","Ward breaker"),
    "registry":(11,"Wind registry","Water","Kiln rake"),
    "ferry":(12,"Chain ferry","Diesel","Ballast king"),
    "beds":(13,"Filter beds","Water","Rail jack"),
    "gallery":(14,"Snow gallery","Heating oil","Cornice"),
    "zero":(15,"Kilometre zero","Water","Felt press"),
    "taps":(16,"Tap street","Water","Head of line"),
}
PLANS={"good":"GOOD","a":"A","b":"B","weak":"WEAK","spam":"Ratchet only","mortar":"Stovepipe only"}
MAIN=("good","a","b","weak")
NAMES=dict(repeater="Ratchet",comb="Road comb",mortar="Stovepipe",winch="Tow hook",
           sight="Long sight",pitch="Pitch pot",flak="Cloudburst",rack="Bottle rack",
           watch="Night watch",standpipe="Standpipe",gang="Line gang",scale="Checkweigher",
           condenser="Condenser",sorter="Rag picker",decant="Stand scale",capstan="Mooring post",
           grit="Gritter",blade="Blade crew",nest="Gun nest",ball="Wrecking ball",ferry_hand="Quay runner",bore="Bore gun",
           clearing="Clearing train",boiler="Travelling boiler",sled="Ice runner",flush="Service van",
           manifold="Manifold truck",press="Felt press",dray="Covered dray",carrier="Felt carrier",service="Patch balloon",
           bike="Runner",buggy="Buggy",hauler="Bowser",scrapper="Picker",crawler="Auger",
           kite="Glider",chief="Road boss",breaker="Breaker",tipper="Lime tipper",flatbed="Recovery flatbed",
           tender="Tender",shutter="Shutter lorry",raft="Pontoon van",ferry_cart="Ballast cart")
BAND=(60,80)

def check(ok,message):
    if not ok:raise ValueError(message)

def clean(t):
    return " ".join(str(t).split()).replace("|",r"\|").replace("<","&lt;").replace(">","&gt;")

def names(key,site=""):
    if key=="boss":return SITES[site][-1]
    if key=="chain":return "Line boat" if site=="ferry" else "Chain tractor"
    return NAMES.get(key,key.replace("_"," ").capitalize()) or "—"

def mm(seconds):
    m,s=divmod(int(seconds+.5),60)
    return f"{m}:{s:02d}"

def table(head,rows):
    def line(seq):
        check(len(head)==len(seq),"inconsistent Markdown columns")
        return "| "+" | ".join(map(clean,seq))+" |"
    return "\n".join([line(head),line(["---"]*len(head)),*(line(row) for row in rows)])

def writes(folder,file,text):
    dest=folder/file
    tmp=dest.with_suffix(".tmp")
    tmp.write_text(text.strip()+"\n",encoding="utf-8")
    tmp.replace(dest)

def link(site):
    return f"{SITES[site][0]:02d}-{site}.md"

def result(run):
    if run["phase"]=="lost":return f"Lost W{len(run['rows'])}"
    return f"{run['rows'][-1][0]} left · {run['stars']}★"

def sequence(run):
    return zip(run["rows"],run["pressure"])

def composition(run):
    return Counter(row[0] for row in run["work"]["stages"].values())

def fielded(run):
    return ", ".join((str(n)+" × " if n>1 else "")+names(job)
                     for job,n in sorted(composition(run).items(),key=lambda v:(-v[1],names(v[0]))))

def streak(seq):
    current=longest=0
    for flag in seq:
        current=current+1 if flag else 0
        longest=max(current,longest)
    return longest

def chapter(records):
    seen={key[0] for key in records}
    sites=[s for s in SITES if s in seen]
    check(sites in (list(SITES),list(SITES)[:4],list(SITES)[4:]),"Expected a full chapter of stops")
    return sites

def read(path):
    records={}
    digest=hashlib.sha256()
    with path.open("rb") as source:
        for n,raw in enumerate(source,1):
            digest.update(raw)
            if not raw.strip():continue
            try:
                run=json.loads(raw.decode("utf-8-sig").strip().removeprefix("REF "))
                site,style,speed=run["site"],run["player"],run["speed"]
                check(site in SITES and style in PLANS and speed in (1,2),"unknown run")
                check((site,style,speed) not in records,"duplicate order "+str((site,style,speed)))
                check(run["mode"]==1 and run["contract"]==0 and not run["spells"],"nonstandard contract or spells")
                check(run["phase"] in ("won","lost") and run["stock"]==20,"partial run or starting reserve")
                rows=run["rows"]
                ps=run["pressure"]
                check(len(rows)==len(ps)>0,"wave data incomplete")
                check(run["seconds"]>0 and abs(run["seconds"]-run["frames"]*speed/60)<.001 and
                      abs(run["frames"]/60-run["play_seconds"])<.001,"clock mismatch")
                check(abs(sum(row[5]*.1 for row in rows)-run["seconds"])<=len(rows)*.1+.001,"wave clock mismatch")
                # The survey issued a prebuilt starter at no charge. Real dispatches
                # buy one crew before the first timed row. Old files without the
                # separate opening receipt can use only those two exact prices.
                price={"repeater":70,"mortar":130,"nest":96,"sight":115,"pitch":95}.get(run.get("opener","repeater"),run.get("opening_price"))
                opening=run["spent"]-sum(p["spent"] for p in ps)
                if "starter_paid" in run:
                    check(run["starter_paid"]==price==opening,"first post price")
                else:
                    check(opening in (0,price),"investment ledger")
                check(sum(BAND[0]<=p["reach"]<=BAND[1] for p in ps)==run["band"],"reach count")
                check(streak(p["reach"]<60 for p in ps)==run["easy"],"easy streak")
                check(abs(sum(p["idle"]*10 for p in ps)/run["seconds"]-run["quiet"])<.002,"quiet total")
                check(len(run["thirds"])==3,"missing thirds")
                check(len(run["work"]["stages"])==rows[-1][2],"crew count")
                check(run["phase"]==("won" if rows[-1][0]>0 else "lost"),"inconsistent reserve")
                for i,(row,p) in enumerate(sequence(run)):
                    assert_at=f" W{i+1}"
                    check(len(row)==6 and row[5]>0 and row[1]>=0,"invalid row"+assert_at)
                    check(0<=p["reach"]<=100 and p["left"]>=0 and 0<=p["empty"]<=p["idle"]<=row[5] and
                          0<=p["longest"]<=p["idle"],"bad pressure"+assert_at)
                    check(p["cash_in"]+p["received"]-p["spent"]==row[1] and (not i or p["cash_in"]==rows[i-1][1]),"cash mismatch"+assert_at)
                    check(len(p["receipts"])==len(p["purchases"]) and sum(x[4] for x in p["receipts"])==p["spent"],"receipt mismatch"+assert_at)
                    check((rows[i-1][0] if i else 20)-row[0]<=6,"wave cap exceeded"+assert_at)
                records[site,style,speed]=run
            except (ValueError,KeyError,IndexError,TypeError) as e:
                raise ValueError(f"{path.name} line {n} · {e}") from e
    sites=chapter(records)
    missing=[f"{s}/{p}" for s in sites for p in PLANS if (s,p,1) not in records]
    check(not missing,"missing 1× orders · "+", ".join(missing))
    for site in sites:
        suite=[r for (s,p,k),r in records.items() if s==site]
        full=max(suite,key=lambda r:len(r["rows"]))
        for r in suite:
            check(r["phase"]!="won" or len(r["rows"])==len(full["rows"]),site+" shortened win")
            for p,other in zip(r["pressure"],full["pressure"]):
                check((p["name"],p["brief"])==(other["name"],other["brief"]),site+" order versions differ")
    return records,digest.hexdigest()

def gates(runs):
    g=runs["good"]
    w=len(g["rows"])
    first,middle,last=g["thirds"]
    mixed={tuple(sorted(composition(r).items())) for k,r in runs.items() if k in MAIN[:3] and r["phase"]=="won" and len(composition(r))>1}
    # Compare the crews actually fielded, ignoring the sequence and sites.
    teams=[composition(runs[k]) for k in MAIN[:3]]
    overlap={frozenset(c) for c in teams}
    openers={runs[k].get("opener","repeater") for k in MAIN[:3]}
    gateset={
        "three mixed wins":len(mixed)==3,
        "three distinct crew lists":len(overlap)==3,
        "alternative starters":len(openers)>1,
        "two orders without Long sight":sum("sight" not in c for c in teams)>=2,
        "Ratchet spam stopped":runs["spam"]["phase"]=="lost" and set(composition(runs["spam"]))=={"repeater"},
        "Stovepipe spam stopped":runs["mortar"]["phase"]=="lost" and set(composition(runs["mortar"]))=={"mortar"},
        "first contact by 4.5 s":all(runs[k]["pressure"][0].get("first",math.inf)<=4.5 for k in MAIN[:3]),
        "target available for half the opening":all(runs[k]["pressure"][0]["idle"]*2<=runs[k]["rows"][0][5] for k in MAIN[:3]),
        "alternatives ≥ 50% in band":all(runs[k]["band"]*2>=w for k in ("a","b")),
        "under 150 scrap":all(runs[k]["rows"][-1][1]<150 for k in MAIN[:3]),
        "25+ waves":w>=25,
        "26–30 min":1560<=g["seconds"]<=1800,
        "60% in band":g["band"]>=math.ceil(w*.6),
        "quiet below 30%":g["quiet"]<30,
        "easy streak ≤ 2":g["easy"]<=2,
        "toughest final third":last>max(first,middle),
        "12–17 reserve":12<=g["rows"][-1][0]<=17,
        "decision every wave":all(p["brief"].strip() for p in g["pressure"]),
        "WEAK stays small":runs["weak"]["rows"][-1][2]<=4 and runs["weak"]["rows"][-1][3]<=12 and
             runs["weak"]["work"]["branches"]+runs["weak"]["work"]["signatures"]<=4,
    }
    if g["site"] in ("ferry","taps"):
        # Same risk measure as the field film. Also count very short waves
        # that cannot yield a continuous minute of footage.
        def risk(i):
            row,p=g["rows"][i],g["pressure"][i]
            debit=(g["rows"][i-1][0] if i else g["stock"])-row[0]
            return p["reach"]+3*debit+1.5*p["peak"]+15*(1-p["idle"]/row[5])
        gateset["peak in last three"]=max(range(w),key=risk)>=w-3
    return gateset

def purchases(p):
    out=[]
    for item,(tick,post,stage,branch,price) in zip(p["purchases"],p["receipts"]):
        job,step=item.rsplit(" ",1)
        if step.startswith(("Q","E")):step=("L" if step[0]=="Q" else "R")+step[1:]
        out.append(f"{names(job)} {step} ({price})")
    return ", ".join(out) or "—"

def weak_spots(runs):
    g=runs["good"]
    ticks=[(p["idle"]*100/w[5],i+1,p["longest"]*.1) for i,(w,p) in enumerate(sequence(g))]
    worst,at,_=max(ticks)
    gap,wi=max((secs,i) for _,i,secs in ticks)
    drop,wave=max(((g["rows"][i-1][0] if i else 20)-w[0],i+1) for i,w in enumerate(g["rows"]))
    cash,where=max((w[1],i+1) for i,w in enumerate(g["rows"]))
    pause=streak(not p["purchases"] for p in g["pressure"])
    text=[f"GOOD had no legal target for {worst:.1f}% of W{at}. Its longest uninterrupted wait was {gap:.1f} s on W{wi}.",
          f"The largest loss was {drop} on W{wave}. The highest closing balance was {cash} scrap on W{where}. The longest gap between purchases was {pause} wave{'s' if pause!=1 else ''}."]
    for code in ("a","b"):
        r=runs[code]
        problems=[]
        if r["quiet"]>=30:problems.append(f"{r['quiet']:.1f}% quiet")
        if r["band"]<math.ceil(.6*len(r["rows"])):problems.append(f"{r['band']}/{len(r['rows'])} waves in band")
        if r["rows"][-1][0]<=5:problems.append(f"{r['rows'][-1][0]} reserve left")
        if r["phase"]=="lost":text.append(f"Order {code.upper()} failed on W{len(r['rows'])}.")
        elif problems:text.append(f"Order {code.upper()} cleared with "+", ".join(problems)+".")
        if r["pressure"][-1].get("boss_hp",0)>0:
            final=r["pressure"][-1]
            text.append(f"In order {code.upper()}, the final machine reached the gate with {final['boss_hp']} of {final['boss_full']} health.")
    for k in ("spam","mortar"):
        test=runs[k]
        if len(test["rows"])>=len(g["rows"])*.8:
            text.append(f"The {PLANS[k].replace(' ', '-')} order reached W{len(test['rows'])}. Try other placements before ruling it out.")
    return text

def per_site(site,runs):
    number,name,resource,boss=SITES[site]
    full=max(runs.values(),key=lambda r:len(r["rows"]))
    fail=[gate for gate,ok in gates(runs).items() if not ok]
    out=[f"# {number} · {name}",f"[Overview](README.md) · {resource} · {len(full['rows'])} waves · {boss}",
         "**Review** · "+", ".join(fail) if fail else "GOOD passed the pressure checks. Three mixed orders won. The Ratchet and Stovepipe controls lost. Check the [full single-crew sweep](Solo.md) separately.",
         table(["Order","Opener","First contact","Outcome","Traffic 1×","In band","Quiet","Scrap left","Final posts"],
               [[PLANS[k],names(r.get("opener","repeater")),str(r["pressure"][0]["first"])+" s" if "first" in r["pressure"][0] else "—",result(r),mm(r["seconds"]),f"{r['band']}/{len(r['rows'])}",f"{r['quiet']:.1f}%",r["rows"][-1][1],fielded(r)] for k,r in runs.items()]),
         "## What to watch","\n".join("- "+s for s in weak_spots(runs)),
         "## Decisions and reserve",
         "All four orders face this same dispatch. Reserve is measured after each wave. A dash means the order already lost.",
         table(["Wave","Decision",*map(PLANS.get,MAIN)],[[f"{i+1} · {p['name']}",p["brief"],*[r["rows"][i][0] if i<len(r["rows"]) else "—" for r in [runs[k] for k in MAIN]]] for i,p in enumerate(full["pressure"])]),
         "## Reading the orders",
         "Reach is the furthest progress along any entry route. Nearest is the shortest distance remaining on the road, with the leading vehicle. A leak or cutoff sets reach to 100% and distance to zero. Branch lengths differ, so the nearest vehicle need not have the largest percentage.",
         "Quiet shows the share of the wave without a legal target, then the total and longest gap in seconds. Empty counts the subset with no vehicles. Peak counts simultaneous vehicles. Scrap shows receipts, spending and closing balance. The first paid crew is already in place when wave one opens. Purchases use shield labels L and R for the two refit paths. Each price pays for one step. A dash here means no purchase."]
    for key in MAIN:
        r=runs[key]
        detail=[]
        for i,(row,p) in enumerate(sequence(r)):
            stock,cash,posts,upgrades,leaks,ticks=row
            near=f"{names(p['lead'],site)} · {p['left']:.2f} m"
            through=", ".join(f"{n} × {names(k,site)}" for k,n in sorted(leaks.items())) or "—"
            detail.append([i+1,mm(ticks/10),f"{p['reach']:.1f}%",near,stock,through,
                           f"{100*p['idle']/ticks:.0f}% · {p['idle']/10:.1f} / {p['longest']/10:.1f}",f"{p['empty']/10:.1f}",p["peak"],
                           f"{p['received']} / {p['spent']} / {cash}",purchases(p)])
        out.extend([f"### {PLANS[key]}",table(["W","1×","Reach","Nearest",resource,"Leaks","Quiet s","Empty s","Peak","Scrap","Fitted"],detail)])
    return "\n\n".join(out)

def generate(path,destination):
    data,digest=read(path)
    dest=Path(destination)
    dest.mkdir(exist_ok=True,parents=True)
    pressure,orders,times,watch,flags,checks=[],[],[],[],[],[]
    sites=chapter(data)
    for site in sites:
        idx,title,resource,boss=SITES[site]
        group={p:data[site,p,1] for p in PLANS}
        g=group["good"]
        n=len(g["rows"])
        wins=sum(group[p]["phase"]=="won" for p in MAIN[:3])
        stop=f"[{idx} · {title}]({link(site)})"
        orders.append([stop,resource,*map(result,group.values())])
        t=g["seconds"]
        extra=30+(n-1)*15
        faster=data.get((site,"good",2))
        other=faster["play_seconds"] if faster else t/2
        times.append([stop,n,mm(t),mm(other)+(" measured" if faster else " est."),mm(t+extra),mm(other+extra)])
        for p in PLANS:
            candidate=data.get((site,p,2))
            if candidate:
                base=group[p]
                if any(candidate[field]!=base[field] for field in ["phase","stars","rows","work"]):
                    flags.append(f"{title} · {PLANS[p]} changes result, spending or timing at 2×.")
        passed=gates(group)
        fails=[what for what,ok in passed.items() if not ok]
        if fails:flags.append(f"{title} · "+", ".join(fails)+".")
        pressure.append([stop,f"{wins}/3",f"{g['band']}/{n} · {100*g['band']/n:.0f}%",f"{g['quiet']:.1f}%",g["easy"],
                          " / ".join(f"{pct:.1f}%" for pct in g["thirds"]),g["rows"][-1][1],"Review" if fails else "Pass"])
        watch.append(f"- **{title}.** "+" ".join(weak_spots(group)))
        writes(dest,link(site),per_site(site,group))
    count=sum(max(len(data[s,k,1]["rows"]) for k in PLANS) for s in sites)
    sample=sum(len(data[s,p,1]["rows"]) for s in sites for p in MAIN)
    checks.append(f"{len(data)} reference runs, including {sum(k[2]==2 for k in data)} at 2×. The {len(sites)} ledgers cover {count} dispatches and {sample} wave outcomes across GOOD, A, B and WEAK. The two single-crew orders appear as controls.")
    text=[f"# Regional Line · {SITES[sites[0]][0]:02d} to {SITES[sites[-1]][0]:02d}",
          "The test driver commissions each stop through the campaign book, pays for a first placement and leaves the player’s save untouched. Each order begins with 20 reserve. Different starters draw their actual price from the same budget. Orders spend the initial allowance and earned scrap. Training, spells, repairs and wave retries are off.",
          " ".join(checks),
          "## Findings","\n".join("- "+x for x in flags) if flags else f"All {len(sites)} GOOD builds met the timing and pressure thresholds. {len(sites)*3} mixed orders won. The {len(sites)*2} Ratchet-only and Stovepipe-only controls lost.",
          table(["Stop","Mixed wins","60–80% reach","Quiet","Easy streak","Reach by third","GOOD scrap left","Gate"],pressure),
          "GOOD must clear at least 25 waves in 26–30 minutes of traffic, retain 12–17 reserve, keep at least 60% of waves in the 60–80% reach band, have less than 30% quiet time, and avoid more than two consecutive waves below 60% reach. Average reach must be greatest in the last third. GOOD, A and B must win with three different sets of fielded crews, at least two opening choices and at least two wins without Long sight. Chain ferry and Tap street must each peak in the final three waves. A wave can take at most six reserve. All three winning orders must find a target by 4.5 seconds, have a legal target for at least half the opening wave and close with less than 150 scrap. Each alternative must have at least half its waves in the 60–80% band.",
          "## Outcomes",table(["Stop","Store",*PLANS.values()],orders),
          "GOOD, A and B reinvest between waves and during traffic. They collect valuable or contested wrecks. WEAK builds at most four posts, buys only between waves and leaves surviving wrecks to wave-end collection. The Stovepipe control sells its opening Ratchet before wave one. The single-crew tests buy along GOOD’s route first and then try remaining sites. The [single-crew sweep](Solo.md) tests both branches separately. Neither test searches for optimal sites.",
          "## Time at normal and double speed",table(["Stop","Waves","Traffic 1×","Traffic 2×","Sitting 1×","Sitting 2×"],times),
          "Traffic uses the exact combat clock excluding build breaks, reading and pauses. The wave ledgers round individual 0.1-second samples. A 2× estimate halves the measured 1× clock. Measured 2× times use their own playback frames. Both sitting estimates add 30 seconds to open and 15 seconds for each later build break.",
          "## Limits and review points","\n".join(watch),
          "Pressure samples every 0.1 s. Quiet measures time without a legal target, including empty approaches. It does not measure how often the player clicks. A cutoff can register zero remaining metres without a reserve loss. The reinforced cab is scheduled at the midpoint of each shift. Verify the formation check with the strict runner because REF carries the dispatch description but omits the foreman code. These tests measure scripted feasibility and provide no frame time or human playtest evidence.",
          "## Reproduction",
          "`godot --headless -s test/season/runs.gd -- all all 1,2 strict` runs all orders on the eight upper stops. Save the REF lines, with or without their prefix, then run `python3 test/season/ledger.py REF output-folder --strict`. Strict mode returns a failing status for a missed gate. The input checksum identifies the underlying run.",
          f"SHA-256 `{digest}`"]
    writes(dest,"README.md","\n\n".join(text))
    return flags

def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("ref",type=Path)
    cli.add_argument("destination",type=Path)
    cli.add_argument("--strict",action="store_true")
    args=cli.parse_args()
    try:
        flags=generate(args.ref,args.destination)
    except (ValueError,KeyError,IndexError,TypeError,OSError) as err:
        cli.error(str(err))
    print(f"{args.destination} · ledgers and README · {len(flags)} flags")
    for flag in flags:print(flag)
    return int(bool(flags) and args.strict)

if __name__=="__main__":
    sys.exit(main())
