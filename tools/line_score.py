"""Additional original district music. Run python3 tools/line_score.py. See score.py."""
from pathlib import Path
import sys
import subprocess
import numpy as np
import score as s

# Each line is eight bars. The third phrase cuts the traffic rhythm for the
# reply, then the last eight bars pick it up with the answer above the bass.
# Root, third above root, tune (relative to the home key, - marks rests).
LINES = {
    'north': (88, 5, 38, [
        (0,3,(19,22,21,17)), (-2,4,(19,17,14,None)), (-5,3,(12,14,17,19)), (0,3,(15,14,12,None)),
        (3,4,(22,24,22,19)), (-2,4,(17,19,17,14)), (-5,3,(12,None,10,12)), (-2,4,(14,17,19,None))]),
    'town': (100, 4, 40, [
        (0,3,(12,15,19,22)), (7,3,(19,15,None,14)), (5,4,(17,19,21,19)), (3,4,(15,10,None,12)),
        (0,3,(7,10,12,15)), (-2,4,(17,14,10,None)), (3,4,(19,15,10,12)), (5,4,(14,17,14,None))]),
    'marsh': (80, 3, 36, [
        (0,3,(15,14,None,12)), (5,4,(9,12,17,None)), (0,3,(19,None,15,12)), (3,4,(14,10,None,7)),
        (-2,4,(14,17,19,None)), (0,3,(24,None,22,19)), (5,4,(17,14,12,None)), (-2,4,(10,17,None,14))]),
}
PULSE = {
    'north': ((0,3,6,8), (0,4,6), (2,8)),
    'town': ((0,2,3,6), (0,3,6), (2,5)),
    'marsh': ((0,2,3,5), (0,3), (2,5))
}


def arrange(place, wave):
    bpm, meter, home, changes = LINES[place]
    half = 30 / bpm
    sound = np.zeros((round(s.SR * half * 2 * meter * 32), 2))
    notes, drum, back = PULSE[place]
    for bar in range(32):
        phrase, cell = divmod(bar, 8)
        offset = 2 * meter * bar
        root, third, theme = changes[(cell + (4 if phrase == 2 else 0)) % 8]
        root += home
        def put(n, instrument, gain, pan):
            s.layer(sound, (offset + n) * half, instrument, gain, pan)
        put(0, s.string(root, 'bass'), .39, -.04)
        put(.035, s.string(root + 12 + third, 'open'), .16, .31)
        put(meter-.03, s.string(root + 7, 'muted' if wave else 'open'), .24, -.41)
        if cell%4 == 3:
            put(2*meter-1.5, s.steel(root+19, 5, -1), .115, .45)
        for i, d in enumerate(theme):
            if d is None or (phrase == 2 and i == 1): continue
            pos = notes[i] + (.08 if place == 'town' and i%2 else 0)
            note = home + d
            if place == 'north':
                put(pos, s.glass(note + 12), .19, .44)
                if i%2 == 0: put(pos, s.flue(note, 3), .13, -.28)
            elif place == 'town':
                put(pos, s.rail(note), .19, -.32)
                if i%2 == 0: put(pos+.04, s.reed(note, 1.2, wave), .085, .28)
            else:
                put(pos, s.string(note, 'open'), .23, -.46)
                if i in (0,3): put(pos+.1, s.flue(note+12, 2.8), .082, .29)
            if phrase == 3 and i == 0:
                put(pos+.12, s.steel(note+7, 6, -2), .071, -.13)
        if phrase == 2 and cell < 4:
            put(1, s.steel(root+12, 10, 1), .13, -.18)
            continue
        if wave:
            for beat in drum:
                put(beat, s.percussion('boot'), .74, 0)
                put(beat+.018, s.string(root, 'drive'), .27, -.16)
            for beat in back:
                put(beat+.025, s.percussion('rim'), .27, .11)
                put(beat-.09, s.percussion('chain'), .076, .33)
            if cell in (3,7):
                for k in range(3):
                    put(2*meter-1+k/3., s.percussion('drum'), .18+.045*k, .4-.3*k)
        elif cell%2 == 0:
            put(meter, s.percussion('chain'), .044, .35)
    return s.master(sound, wave, echo=(1.0 if place=="marsh" else 1.5)*half)


if __name__ == '__main__':
    directory = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1]/'src/music'
    directory.mkdir(exist_ok=True, parents=True)
    for place,(tempo,meter,*_) in LINES.items():
        for index in range(2):
            stem = place+('_run' if index else '_rest')
            data = arrange(place, bool(index))
            print(stem, tempo, 32*meter, meter, len(data)/s.SR, flush=True)
            subprocess.run(['ffmpeg','-v','error','-y','-f','f32le','-ar',str(s.SR),'-ac','2','-i','-',
                            '-c:a','libvorbis','-q:a','4','-fflags','+bitexact',
                            '-metadata', 'title='+stem.replace('_',' '),'-metadata','album=Dustline',
                            str(directory/(stem+'.ogg'))],input=data.astype('<f4').tobytes(),check=True)
