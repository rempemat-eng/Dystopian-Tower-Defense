#!/usr/bin/env python3
"""Read finished stock replay logs. No simulator or project dependency."""
from __future__ import annotations
import argparse
import csv
import json
import re
import statistics
import sys
from collections import Counter
from dataclasses import dataclass
from pathlib import Path

STOPS = ("Deadwater Pass", "Limekiln Cut", "Salt Exchange", "Low Tide Works")
MODES = ("Relief", "Standard", "Drought")
NAMES = dict(repeater="Ratchet", comb="Road comb", mortar="Stovepipe", winch="Tow hook",
             sight="Long sight", pitch="Pitch pot", flak="Cloudburst", rack="Bottle rack",
             watch="Night watch", standpipe="Standpipe")
BOSS = ("Toll collector", "Kiln rake", "Rail jack", "Gate tug")
WAVES=(
    ('First shift', 'Water carriers', 'Hook and haul', 'Crosswinds', 'Loose ground', 'Shoulder run', 'Tailback', 'Breaker yard', 'Dust ceiling', 'The toll road'),
    ('Gate check', 'White load', 'Sling shift', 'High wire', 'Runaway grade', 'Under the belt', 'Scale queue', 'Blind siding', 'Night freight', 'Last firing'),
    ('Third axle', 'Backhaul', 'Cable rights', 'Mirror light', 'Outside rail', 'Crust break', 'Short blocks', 'Sun in the cab', 'Empty return', 'No free track'),
    ('First sounding', 'Washed cargo', 'A line astern', 'Storm petrels', 'Silt trap', 'Dry shoulder', 'The lock queue', 'No moorings', 'Green water', 'The last gate'),
)
# All four final machines consume up to 20 water, capped by remaining reserves.
DAMAGE = dict(bike=1, buggy=2, hauler=3, scrapper=2, kite=1, crawler=3, tipper=3,
              flatbed=2, tender=2, boss=20)
LEAKERS = dict(bike="Runner", buggy="Buggy", hauler="Bowser", scrapper="Picker",
               kite="Glider", crawler="Auger", tipper="Lime tipper",
               flatbed="Recovery flatbed", tender="Amphibious tender", boss="final")
PATCHES = {0:0, 80:1, 205:2, 385:3}
ISSUE = 160

def require(condition, error):
    if not condition:
        raise ValueError(error)

def json_field(value):
    return json.dumps(value, separators=(",", ":"), ensure_ascii=False)

def printed_crew(ids, *, compact=False):
    if compact:
        return ", ".join(NAMES[crew]+(f" ×{n}" if n>1 else "") for crew,n in Counter(ids).items())
    return ", ".join(NAMES[crew] for crew in ids)

def group_list(items):
    if len(items)<2:
        return "".join(items)
    return ", ".join(items[:-1])+" and "+items[-1]

@dataclass
class Run:
    stop: int
    mode: int
    name: str
    active: bool
    result: str
    waves: list
    ledger: dict
    spills: int
    loads: dict
    reels: int
    swept: int
    lifts: int
    slots: list
    transfer: bool
    stars: int
    final: list
    unfilled: list

    def __post_init__(self):
        self.water, self.scrap = self.waves[-1][1:3]
        self.start = (20,20,15)[self.mode]
        self.paid = self.spills-int(self.mode==0 and self.spills>0)
        self.fixed = PATCHES[self.ledger["repairs"]]
        self.lost = self.start+self.fixed-self.water-self.paid
        self.won = self.result=="won"
        self.duration = sum(w[7] for w in self.waves)
        self.order = self.name + ("†" if self.transfer else "")
        self.earned = sum(self.ledger[k] for k in ("bounty","salvage","tags","waves"))
        key=f"{STOPS[self.stop]} / {MODES[self.mode]} / {self.name}"
        require(self.result in ("won","lost") and self.won==(self.water>0),key+" bad outcome")
        require((len(self.waves)==10 or not self.won) and 1<=len(self.waves)<=10,key+" missing waves")
        require(self.won==(1<=self.stars<=3),key+" bad stars")
        require(len(self.slots)==(5 if self.stop<2 else 6) and len(set(self.slots))==len(self.slots),key+" bad slots")
        require(self.transfer==(self.name=="Plate" and self.stop==0),key+" unexpected transfer")
        if self.transfer:
            require("flak" in self.slots,key+" missing Cloudburst")
        require(self.earned+ISSUE+self.ledger["sales"]-self.ledger["spent"]-self.ledger["repairs"]==self.scrap,key+" scrap failed to reconcile")
        self.wave_rows = []
        prev, paid_left = self.start,self.paid
        for i,(n,water,scrap,opening,count,leaks,spent,clock) in enumerate(self.waves,1):
            require(n==i and 0<clock<150,key+" invalid wave")
            last = n==len(self.waves)
            # The stock pilot repairs only after second 55 of wave ten.
            fixed = self.fixed if n==10 else 0
            raw = sum(DAMAGE[t]*q for t,q in leaks.items())
            # A lethal strike can claim more water than remains. The run total
            # disambiguates a spill in that final wave. No surge is scripted.
            paid = prev+fixed-water-raw if water else paid_left
            debit = min(raw,prev+fixed-paid)
            require(paid in (0,1) and 0<=paid<=paid_left and prev+fixed-paid-debit==water,
                    f"{key} W{n} water failed to reconcile")
            row=dict(stop_no=self.stop+1,stop=STOPS[self.stop],mode=MODES[self.mode],line=self.name,
                     policy="Active" if self.active else "Passive",transfer=int(self.transfer),
                     loadout_in_slot_order=printed_crew(self.slots),wave=n,wave_title=WAVES[self.stop][n-1],final_machine=BOSS[self.stop],seconds=clock,
                     water_open=prev,water_spill_paid=paid,water_leaked=debit,
                     water_repaired=fixed,water_close=water,scrap_at_launch=opening,
                     scrap_close=scrap,crew_count_close=count,crew_spend_by_launch=spent,
                     arrivals=sum(leaks.values()),nominal_water_damage=raw,leak_types=json_field(leaks))
            row.update({"arrivals_"+title.lower().replace(" ","_"):leaks.get(code,0)
                        for code,title in LEAKERS.items()})
            if last:
                row.update(result=self.result,stars=self.stars,run_seconds=self.duration,
                           run_water_open=self.start,run_water_spill_paid=self.paid,run_water_leaked=self.lost,
                           run_water_repaired=self.fixed,run_water_close=self.water,run_spills=self.spills,
                           run_scrap_open=ISSUE,run_scrap_close=self.scrap)
                row.update({"run_scrap_"+k:self.ledger[k] for k in ("bounty","tags","waves","salvage","sales","spent","repairs")})
                row.update({"run_wrecks_"+k:self.loads[k] for k in ("saved","stolen","crushed","rebuilt","discarded")})
                row.update(run_reels=self.reels,run_auto_sweeps=self.swept,run_deck_lifts=self.lifts,
                           final_crews=printed_crew(self.final),loadout_ids=json_field(self.slots),
                           final_crew_ids=json_field(self.final),unfilled_orders=json_field(self.unfilled))
            self.wave_rows.append(row)
            prev=water
            paid_left-=paid
        require(not paid_left and self.lost==sum(w["water_leaked"] for w in self.wave_rows),key+" water accounting error")

def load_logs(path,preview):
    groups={}
    for stop in range(4):
        for mode in range(3):
            file=path/f"{stop}{mode}"
            source=file.read_text() if file.exists() else ""
            done=re.search(r"^Balance matrix: [1-9]\d* checks, 0 failed\s*$",source,re.M)
            if not done or "ERROR:" in source:
                if preview:
                    print("Pending",file,file=sys.stderr)
                    continue
                raise ValueError(f"{file} missing a successful complete matrix")
            runs=[Run(*json.loads(line[4:])) for line in source.splitlines() if line.startswith("RUN ")]
            require(len(runs)==10 and len({r.name for r in runs})==10 and sum(r.active for r in runs)==6,
                    f"{file} expected six active and four passive lines")
            require(all((r.stop,r.mode)==(stop,mode) for r in runs),f"{file} mismatched stop or mode")
            groups[stop,mode]=runs
        rosters=[[(r.name,r.active,r.slots,r.transfer) for r in groups[stop,m]] for m in range(3) if (stop,m) in groups]
        require(all(r==rosters[0] for r in rosters),f"{STOPS[stop]} different slots across modes")
    require(groups,"No complete matrices yet")
    return groups

def ranges(seq):
    return f"{min(seq)}–{max(seq)}" if min(seq)!=max(seq) else str(seq[0])

def count_wins(runs,active):
    group=[r for r in runs if r.active==active]
    return f"{sum(r.won for r in group)}/{len(group)}"

def med(runs,key):
    return f"{statistics.median(getattr(r,key) for r in runs):g}"

def row(items):
    return "| "+" | ".join(map(str,items))+" |"

def grid(title_rows,body,text=1):
    return [row(title_rows),row(["---"]*text+["---:"]*(len(title_rows)-text)),*map(row,body),""]

def name_cell(run):
    return f"**{run.order}**" if run.active else run.order

def describe(stop,groups):
    if (stop,1) not in groups:
        return ""
    runs=groups[stop,1]
    clears=[r for r in runs if r.active and r.won]
    unstaffed=[len(r.waves) for r in runs if not r.active and not r.won]
    active=[r for r in runs if r.active]
    no_blast=[r.order for r in clears if "mortar" not in r.final]
    if stop==0:
        local=[r for r in clears if not r.transfer]
        note=f"Crews issued at the Pass accounted for {len(local)} of the six Standard clears. Plate† sold the gate Ratchet and brought Cloudburst back from Limekiln Cut."
    elif stop==1:
        note="Prism sells the gate Ratchet and puts Cloudburst over the scale. The two approaches still matter on the last wave, when a second pair of Gliders follows the Kiln rake."
    elif stop==2:
        note="Compare Cargo with Mirror and Points with Turnout. Each pair buys in the same order. The active order calls the crane, collects wrecks by hand and opens the Spillway."
    else:
        note="Active shifts pump the first bank where a Tender goes afloat. Standpipe crews use their ordinary pulses. No order spends reserve water on a surge."
    if no_blast:
        note+=f" {group_list(no_blast)} cleared Standard without Stovepipe."
    if unstaffed:
        note+=f" Passive orders fell in waves {ranges(unstaffed)}." if min(unstaffed)!=max(unstaffed) else f" Passive orders fell in wave {unstaffed[0]}."
    breaches=[sum(bool(w[5]) for r in active for w in r.waves if lo<=w[0]<=hi) for lo,hi in [(5,7),(8,10)]]
    note+=f"\n\nAcross the six active Standard runs, vehicles got through in **{breaches[0]}** of 18 waves in the middle stretch (5–7) and **{breaches[1]}** of 18 in the last stretch (8–10)."
    if (stop,2) in groups:
        winners=[f"{r.order} ({r.water} water)" for r in groups[stop,2] if r.won and r.active]
        if winners:
            note+=f" {group_list(winners)} cleared Drought."
    return note

def report(groups):
    records=[r for runs in groups.values() for r in runs]
    count=sum(len(r.waves) for r in records)
    lines=["# Main 06 · Balance ledger",""]
    if len(groups)<12:
        lines.extend([f"**Partial review copy · {len(groups)} of 12 matrices complete.** Missing modes have no results yet.",""])
    lines.extend([f"[Wave ledger and run totals (CSV)](Balance.csv) · {len(records)} scripted runs · {count:,} waves played","",
                  "Each stop has six active orders and four passive ones. The same ten orders run on every difficulty with stock fittings. The clear rates describe these strategies. Human play may differ.","",
                  "## Clear rates","",
                  "Each mode shows **active clears out of six** followed by **passive clears out of four**. Water and spare scrap are medians across active Standard wins. Salvage is the share of scrap that came from wrecks across those wins. The total includes opening stock and excludes sale refunds.",""])
    summary=[]
    for stop in range(4):
        cells=[STOPS[stop]]
        for mode in range(3):
            runs=groups.get((stop,mode))
            cells.append(f"{count_wins(runs,True)} · {count_wins(runs,False)}" if runs else "—")
        wins=[r for r in groups.get((stop,1),[]) if r.active and r.won]
        if wins:
            cells.extend([med(wins,'water'),med(wins,'scrap'),f"{sum(r.ledger['salvage'] for r in wins)/sum(r.earned+ISSUE for r in wins):.1%}"])
        else:
            cells.extend(["—"]*3)
        summary.append(cells)
    lines+=grid(["Stop",*MODES,"Water","Spare scrap","Salvage"],summary)
    lines.extend(["## Reading a shift","",
                  "- **Bold orders** make decisions during waves, including salvage, Spillway calls, local equipment, late purchases and depot repairs. Passive orders shop only between waves. Relief starts the road crew automatically. Salt’s freight guard can clear loose loads even on passive orders.",
                  "- **† Plate is a replay transfer.** All other loadouts are available on a first visit. A signed-out crew may stay unused. The gate Ratchet starts on the road even without a slot.",
                  "- Each wave cell gives **water / scrap** at the end of that wave, after any clear bonus and collections. A loss includes the last partial wave. A dash marks a wave the run never reached. Stars show the final rating.",
                  "- **Paid** is water spent on the Spillway. **Leaked** is water actually lost to vehicles, capped at the amount remaining. **Fixed** is water bought back at the depot. Opening water − paid − leaked + fixed gives the final reserve.",
                  "- Relief and Standard start with 20 water, Drought with 15. Relief gives one free spill per run. Every order starts with 160 scrap. Each repair restores one water and costs 80, then 125, then 180 scrap.",
                  "- The CSV has one row per wave played. Run totals appear once on the final row of each order. It also records wave names, vehicles that reached the depot, elapsed time, final crews, unfilled orders and every scrap source. Challenge runs are separate.",""])
    for stop in range(4):
        modes=[m for m in range(3) if (stop,m) in groups]
        if not modes:continue
        lines.extend([f"## {stop+1:02} · {STOPS[stop]}",""])
        note=describe(stop,groups)
        if note:lines.extend([note,""])
        m=1 if 1 in modes else modes[0]
        table=[[name_cell(r),printed_crew(r.slots),printed_crew(r.final,compact=True)] for r in groups[stop,m]]
        lines+=grid(["Order","Crew slots in dock order",f"Crews at the end of {MODES[m]}"],table,3)
        for mode in modes:
            lines.extend([f"### {STOPS[stop]} · {MODES[mode]}",""])
            body=[]
            for r in groups[stop,mode]:
                close=[f"{w[1]}/{w[2]}" for w in r.waves]+["—"]*(10-len(r.waves))
                result=f"{r.stars}★" if r.won else f"Out W{len(r.waves)}"
                body.append([name_cell(r),result,*close,r.paid,r.lost,r.fixed])
            lines+=grid(["Order","Result",*[f"W{n}" for n in range(1,11)],"Paid","Leaked","Fixed"],body,2)
    return "\n".join(lines).rstrip()+"\n"

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--logs",type=Path,required=True)
    parser.add_argument("--out",type=Path,required=True)
    parser.add_argument("--preview",action="store_true",help="Include only completed modes and mark the output as a partial review copy.")
    args=parser.parse_args()
    groups=load_logs(args.logs,args.preview)
    md=report(groups)
    rows=[row for runs in groups.values() for r in runs for row in r.wave_rows]
    keys=list(dict.fromkeys(key for row in rows for key in row))
    args.out.mkdir(parents=True,exist_ok=True)
    with (args.out/"Balance.csv").open("w",encoding="utf-8",newline="") as out:
        writer=csv.DictWriter(out,fieldnames=keys,lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)
    (args.out/"Balance.md").write_text(md,encoding="utf-8")
    print(f"{len(groups)} modes, {len(groups)*10} orders, {len(rows)} reconciled waves in {args.out}")
if __name__=="__main__":
    main()
