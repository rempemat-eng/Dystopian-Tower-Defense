"""Select one continuous minute and three stills from paid, full-speed runs."""
from pathlib import Path
import argparse
import json
import re

SITES = "deadwater limekiln salt coast canal mill dock thaw siphon draw registry ferry beds gallery zero taps".split()
STILLS = ("Opening", "Midpoint", "Final")


def plan(site, path, commit):
    assert site in SITES and (commit == 'local' or re.fullmatch('[a-f0-9]{40}',commit))
    rows = json.loads(Path(path).read_text())["encounters"]
    legs = sorted((s for s in rows if s["stop"] == site), key=lambda s: s['leg'])
    assert len(legs)==3 and all(s['held'][-1]>0 and s['speed']==1 for s in legs)
    kit = legs[0]["kit"]
    waves = []
    records=[]
    for leg,s in enumerate(legs,1):
        assert s['leg']==leg and len(s["pressure"])==4 and s["kit"]==kit
        clock=0
        water=20
        spans=[0]
        for j,row in enumerate(s["pressure"]):
            ticks=round(s["times"][j]*60)
            loss=water-s['held'][j]
            assert 0<=loss<=6 and ticks>0
            water=s['held'][j]
            waves.append(dict(leg=leg,wave=j+1,name=row['name'],loss=loss,reach=row['reach'],
                              line=row['peak'],busy=round(1-6*row["idle"]/ticks,4),start=clock,end=clock+ticks))
            clock+=ticks
            spans.append(clock)
        assert clock==round(s["seconds"]*60) and clock>3600+30
        records.append(dict(spans=spans,held=s['held'],scrap=s['scrap']))
    def priority(w):
        return (w['loss'],w['reach'],w['line'],w['busy'],w['leg'],w['wave'])
    peak=max(waves,key=priority)
    # Include the last half-second of traffic only if the first wave alone
    # runs shorter than 60.5 s. Never leave a terminal result on screen.
    start=max(0,peak['end']-30-3600)
    if peak['end']-peak['start']>3600+30:
        start=peak["start"]+(peak["end"]-peak["start"]-3600)//2
    assert start+3600<=records[peak['leg']-1]["spans"][-1]-30
    middle=max(waves[4:8],key=priority)["wave"]
    return dict(site=site,index=SITES.index(site),commit=commit,kit=kit,legs=records,waves=waves,
                peak=peak,start=start,tilt=35,zoom=165,preset="Medium",fps=12,frames=720,
                snapshots=[1,middle,4],duration=60)


if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument('site',choices=SITES+['all'])
    p.add_argument('folder',type=Path)
    p.add_argument('--book',default='review/pass/2.0.0/Ultra/Receipts.json')
    p.add_argument('--commit',default='local')
    args=p.parse_args()
    for name in SITES if args.site=='all' else [args.site]:
        entry=plan(name,args.book,args.commit)
        folder=args.folder/name
        folder.mkdir(parents=True,exist_ok=True)
        (folder/'Plan.json').write_text(json.dumps(entry,indent=2)+'\n')
        best=entry['peak']
        print(f"{name}  E{best['leg']} W{best['wave']} {best['name']} {best['loss']} lost, {best['reach']}% reach, from {(entry['start']-best['start'])/60:.1f} s")
