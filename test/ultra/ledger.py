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
    data = json.loads(Path(payload).read_text())
    assert len(data)==48 and all(s['speed']==1 for s in data)
    lookup={(s['stop'],s['leg']): s for s in data}
    summary=['# Ultra Challenge', '', '[View the stop cards, contract preview, checkpoint and Ledger seal](Ultra/)', '', 'Each contract uses the same six crews across three fresh encounters. Meet the site closure, then a locked targeting order, then a new escort for the final machine. A seal records the best combined reserve out of 60. It never earns stars or stamps.', '',
        'The player starts with 20 reserve in each encounter. Four short waves allow an unattended defence to lose even with the six-unit cap. The first two wins save the next encounter and the six crews. A loss ends the contract. A previous seal remains safe.', '',
        '## Paid reference runs', '', 'The default six travel together. The first two stops fill the sixth slot from the unlocked roster. The reference order pays for every post and refit and moves a planned footing to the nearest available survey position when necessary. It banks threatened scrap during the wave. No spells, training, bonus currency, restarts or extra reserve. Time counts traffic at 1×, excluding building and menus.', '',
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
                buy=', '.join((f'{n} × ' if n>1 else '')+act for act,n in choices.items()) or 'Hold for the next order'
                details.append(f'| {j+1} · {row["name"]} | {row["reach"]:.0f}% | {row["left"]:.1f} m | {last-left} | {left} | {s["scrap"][j]} | {buy} |')
                last=left
    summary += ['', '### Scope and limits', '', 'Each row is one complete untrained route through a single contract with legal scrap purchases. These runs prove that the displayed crew choices work. They do not establish that every team can clear the same contract. The first-encounter closure also blocks free placement between chalk strokes. The second encounter fixes only adjustable dials. A trip strip, winch or other automatic mechanism keeps its physical trigger.', '',
        'Checks cover each closed area, both ends of each sampled placement stroke, the grade and escort order of every vehicle, a sold and replaced crew, and refits under a locked firing order. Separate UI and save checks exercise checkpoints, full retries and the seal.', '',
        '### Wave ledger', '', 'The next tables show the lead vehicle’s maximum reach, the nearest approach to a gate, reserve loss, reserve and scrap left. At a merge, the most advanced vehicle by percentage can differ from the closest one by distance.']
    Path(dest).write_text('\n'.join(summary+details)+'\n')
if __name__=='__main__':
    render(*sys.argv[1:])
