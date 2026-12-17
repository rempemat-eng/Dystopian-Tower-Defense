"""Turn actual, completed Godot run receipts into the review ledger."""
from pathlib import Path
from collections import Counter
import json
import sys

IDS = "deadwater limekiln salt coast canal mill dock thaw siphon draw registry ferry beds gallery zero taps".split()
TITLES = ("Deadwater Pass|Limekiln Cut|Salt Exchange|Low Tide Works|Ropewalk|Rag mill|Dry Dock 12|The thaw line|"
          "The long siphon|First draw|Wind registry|Chain ferry|Filter beds|Snow gallery|Kilometre zero|Tap street").split('|')
CREWS = dict(zip("repeater comb mortar winch pitch flak sight rack watch standpipe gang decant sorter scale capstan condenser grit blade nest ball ferry_hand bore".split(),
    "Ratchet|Road comb|Stovepipe|Tow hook|Pitch pot|Cloudburst|Long sight|Bottle rack|Night watch|Standpipe|Line gang|Stand scale|Rag picker|Checkweigher|Mooring post|Condenser|Gritter|Blade crew|Gun nest|Wrecking ball|Quay runner|Bore gun".split('|')))

def length(seconds):
    mins,secs = divmod(round(seconds),60)
    return f"{mins}:{secs:02}"

def name(order):
    job,_,step = order.partition(' ')
    if step[0] in 'QE':step = ('L' if step[0]=='Q' else 'R') + step[1:]
    return CREWS[job] + ' ' + step

def render(payload,dest):
    pack = json.loads(Path(payload).read_text())
    if isinstance(pack, list):
        pack = {"encounters": pack}
    data = pack["encounters"]
    assert len(data)==48 and all(s['speed']==1 for s in data)
    lookup={(s['stop'],s['leg']): s for s in data}
    summary=['# Ultra Challenge', '', '[Route](Ultra/01-Route.png) · [Three encounters](Ultra/02-Preview.png) · [Opening](Ultra/03-Opening.png) · [Checkpoint](Ultra/04-Checkpoint.png) · [Seal](Ultra/05-Seal.png)', '', 'Clear Tap street to open one contract per stop. Bring the same six crews into three fresh encounters. First, find positions outside a closed yard. Second, build around a locked targeting order. Third, face a new escort ahead of the final machine. A seal records the best combined reserve out of 60. It never earns stars or stamps.', '',
        'Each encounter starts with 20 reserve and four short waves. The three starting budgets are 460, 515 and 615 scrap. Four waves allow an unattended defence to lose even with the six-unit loss cap. The first two wins save the next encounter and the six crews. A loss ends the contract. A previous seal remains safe.', '',
        '## Reference runs', '', 'The default six travel together. The first two stops fill the sixth slot from the unlocked roster. The reference player pays for every post and refit and moves a planned footing to the nearest available survey position when necessary. It banks threatened scrap during the wave. No spells, training, bonus currency, restarts or extra reserve. Time counts traffic at 1×, excluding building and menus.', '',
        '| Stop | Ground | Targeting | Escort | Seal | Time |', '|---|---:|---:|---:|---:|---:|']
    details=[]
    for no,(key,title) in enumerate(zip(IDS,TITLES),1):
        legs=[lookup[key,i] for i in (1,2,3)]
        assert all(len(s['held'])==4 and s['held'][-1]>0 for s in legs)
        assert all(len(s['kit'])==6 and s['kit']==legs[0]['kit'] for s in legs)
        scores=[s['held'][-1] for s in legs]
        summary.append(f'| {no:02} · {title} | '+ ' | '.join(map(str,scores))+f' | {sum(scores)}/60 | {length(sum(s["seconds"] for s in legs))} |')
        details += ['', f'## {no:02} · {title}', '', ' · '.join(CREWS[j] for j in legs[0]['kit'])]
        for i,s in enumerate(legs):
            rows=s['pressure']
            details += ['',f'**{i+1}** · {rows[0]["brief"]} · {length(s["seconds"])}', '',
                '| Wave | Reach | Nearest | Loss | Left | Scrap | Decisions |','|---|---:|---:|---:|---:|---:|---|']
            last=20
            for j,row in enumerate(rows):
                left=s['held'][j]
                assert 0<=last-left<=6
                choices=Counter(name(action) for action in row['purchases'])
                buy=', '.join((f'{n} × ' if n>1 else '')+act for act,n in choices.items()) or ('No purchase' if j==3 else 'Hold for the next order')
                details.append(f'| {j+1} · {row["name"]} | {row["reach"]:.0f}% | {row["left"]:.1f} m | {last-left} | {left} | {s["scrap"][j]} | {buy} |')
                last=left
    waves=[r for s in data for r in s['pressure']]
    assert len(waves)==192
    seconds=sum(s['seconds'] for s in data)
    quiet=sum(r['idle'] for r in waves)/10
    summary += ['', '### Findings', '']
    if 'findings' in pack:
        summary += [pack["findings"], '']
    summary += [
        f'Across {length(seconds)} of traffic, {sum(r["reach"]>=60 for r in waves)} of 192 waves reached at least 60% of the route. A crew had a legal target for {100*(1-quiet/seconds):.1f}% of the sampled time. {sum(s["held"][-1]==20 for s in data)} of 48 encounters had no losses. The largest final scrap balance was {max(s["scrap"][-1] for s in data)}.', '',
        '### Scope and limits', '', 'Each row is one complete untrained route through a single contract with legal scrap purchases. These runs prove that the displayed crew choices work. They do not establish that every team can clear the same contract or that a first-time player will match these results. The first-encounter closure also blocks free placement between chalk strokes. The second encounter fixes only adjustable dials. A trip strip, winch or other automatic mechanism keeps its physical trigger.', '',
    ]
    if 'run' in pack:
        summary += [f'The [strict 1× run](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/{pack["run"]}) produced these [wave receipts](Ultra/Receipts.json).', '']
    if 'checks' in pack:
        summary += [f'The separate rules test passed {pack["checks"]:,} checks covering closed areas, both ends of each sampled placement stroke, grade and escort order, a sold and replaced crew, refits under a locked firing order and isolation from campaign stars. UI and save checks exercise checkpoints, full retries and the seal.', '']
    summary += [
        '### Wave ledger', '', 'The next tables show the lead vehicle’s maximum reach, the nearest approach to a gate, reserve loss, reserve and scrap left. At a merge, the most advanced vehicle by percentage can differ from the closest one by distance.']
    Path(dest).write_text('\n'.join(summary+details)+'\n')
if __name__=='__main__':
    render(*sys.argv[1:])
