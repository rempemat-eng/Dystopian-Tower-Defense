"""Make the release film index from the exact Ultra run ledger."""
from pathlib import Path
from plan import SITES, STILLS, plan
import argparse

NAMES=("Deadwater Pass|Limekiln Cut|Salt Exchange|Low Tide Works|Ropewalk|Rag mill|Dry Dock 12|The thaw line|"
       "The long siphon|First draw|Wind registry|Chain ferry|Filter beds|Snow gallery|Kilometre zero|Tap street").split('|')
URL='https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v2.0.0/Ultra-'

def index(directory):
    lines=['# Ultra Challenge in motion', '',
           'Each stop has three native 1920 × 1080 stills and a continuous minute at normal speed with game sound. The stills show the first wave under the ground restriction, the hardest wave with locked targeting, and the last machine with its new escort. The crews, spending and checkpoint reserves follow the [full contract ledger](Ultra.md).',
           '', 'The movie follows the wave that cost the most reserve across all three encounters. Ties go to the furthest reach, then the larger convoy, then the most time under fire. The camera follows traffic at 165% and Standard tilt. Recording uses Medium at 12 frames per second with stereo sound. Each displayed frame covers five 60 Hz game ticks.',
           '', 'Times are relative to the chosen wave. A negative time includes the previous wave’s tail. At The long siphon, the first wave starts the film and the second fills out the minute. The ZIP includes the original stills and a timing record. Video and ZIP links become public with the Mac release.',
           '', '| Stop | Encounter and wave | Lost | Start | Stills | Footage |','|---|---|---:|---:|---|---|']
    for i,(site,title) in enumerate(zip(SITES,NAMES),1):
        data=plan(site,directory/'Ultra'/'Receipts.json','local')
        peak=data['peak']
        delta=(data['start']-peak['start'])/60
        offset=f'{abs(delta):.1f} s'
        if delta<0:offset='−'+offset
        base=URL+f'{i:02}-{site}-'
        if site=='taps':base+='Dusk-'
        stills=' · '.join(f'[{s}](frames/{site}/{s}.png)' for s in STILLS)
        phase=['Ground','Targeting','Escort'][peak['leg']-1]
        lines.append(f"| {i:02} · {title} | {phase} · {peak['wave']} · {peak['name']} | {peak['loss']} | {offset} | {stills} | [Play]({base}Play.mp4) · [ZIP]({base}Frames.zip) |")
    lines.extend(['', 'The first 15 films show the initial 2.0 Ultra build. Tap street uses the revised town lighting. [Earlier Tap street film](%s16-taps-Play.mp4) · [Earlier stills](%s16-taps-Frames.zip) · [Matched lighting comparison](Dusk/README.md)'%(URL,URL)])
    (directory/'Motion.md').write_text('\n'.join(lines)+'\n')

if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('folder',type=Path,nargs='?',default=Path('review/pass/2.0.0'))
    index(p.parse_args().folder)
