"""Render the two original Deadwater Pass music beds from the score below.

Optional authoring tool. Use Python 3.10+, numpy, scipy and ffmpeg with
libvorbis on PATH. Run 'python3 tools/score.py', then 'godot --headless --import'.
All instruments are synthesized here. Playing or exporting the game needs
only the committed Ogg files. Keep both arrangements the same length so a
player calling a wave at any point hears a change on the current beat.
"""
from functools import lru_cache
from pathlib import Path
import subprocess

import numpy as np
from scipy import signal


ROOT = Path(__file__).resolve().parent.parent / 'art/music'
SR = 32000
STEP = 60 / 96 / 4  # Sixteenth at 96 BPM
TAU = np.pi * 2
rng = np.random.default_rng(9172)

# Two open strings under a moving top voice. First number is the bass,
# followed by four notes for the resonator and organ. MIDI 38 is low D.
CHORD = {
    'd': (38, 50, 57, 65, 69), 'd9': (38, 50, 57, 64, 65),
    'd/c': (36, 48, 57, 62, 65), 'd/f': (41, 53, 57, 62, 69),
    'c': (36, 48, 55, 64, 67), 'csus': (36, 48, 55, 62, 67),
    'g': (31, 50, 55, 59, 67), 'gm': (31, 50, 55, 58, 65),
    'b': (34, 53, 58, 62, 65), 'b9': (34, 53, 58, 60, 65),
    'f': (41, 53, 57, 60, 65), 'f/a': (33, 53, 57, 60, 65),
    'a': (33, 52, 57, 61, 69), 'a7': (33, 52, 57, 61, 67),
    'e': (40, 52, 55, 58, 62), 'dim': (37, 49, 55, 58, 64),
}
CHANGES = (
    'd d9 csus c g gm b9 a7 '
    'd d f f g b d a '
    'b f/a c d b e gm a7 '
    'd d/c b b gm c a a7 '
    'd g d/f b c dim d a7'
).split()

# The pump whistle. Each phrase is a set of (start, note, duration, slide)
# values in sixteenths and semitones. Leave the head of bar one open for
# the freight horn. The wave arrangement answers an octave below.
CALLS = {
    1: [(6, 69, 4, 0), (11, 72, 2, -1), (14, 74, 8, -2)],
    2: [(9, 72, 3, 0), (12, 67, 12, 2)],
    4: [(4, 67, 3, -2), (9, 71, 5, 0), (15, 70, 8, 1)],
    6: [(0, 65, 6, 2), (8, 62, 4, 0), (14, 61, 11, 1)],
    8: [(0, 62, 10, -1), (12, 65, 3, 0), (15, 69, 9, -2)],
    10: [(6, 72, 4, 0), (10, 74, 2, 0), (12, 72, 7, 2)],
    12: [(2, 71, 5, -2), (10, 67, 4, 0)],
    13: [(1, 65, 2, 0), (4, 62, 7, 3)],
    15: [(6, 61, 3, 0), (10, 64, 4, -1), (14, 65, 12, -1)],
    17: [(0, 69, 8, 2), (9, 72, 4, 0), (14, 67, 9, 2)],
    19: [(4, 65, 4, 2), (10, 62, 15, -1)],
    21: [(3, 64, 3, 0), (8, 67, 6, -2), (15, 70, 8, -1)],
    22: [(10, 67, 5, 0), (15, 61, 8, 1)],
    25: [(0, 69, 6, -2), (8, 72, 2, 0), (11, 74, 9, -2)],
    26: [(6, 77, 3, 0), (10, 74, 10, 3)],
    28: [(0, 70, 5, 2), (7, 67, 5, 0), (14, 64, 6, 1)],
    30: [(2, 64, 3, 0), (6, 61, 6, 3), (14, 57, 12, 0)],
    32: [(0, 62, 6, -2), (9, 65, 2, 0), (12, 69, 4, -2)],
    33: [(1, 71, 6, -2), (9, 67, 4, 0), (15, 65, 7, 2)],
    35: [(5, 62, 9, -2)],
    36: [(10, 67, 2, -2), (13, 64, 5, 0)],
    37: [(5, 61, 6, 0), (12, 58, 4, 0)],
    38: [(0, 57, 11, -1), (14, 52, 9, 1)],
}


def clock(seconds):
    return np.arange(round(SR * seconds)) / SR


def filter_band(x, lo, hi):
    return signal.sosfilt(signal.butter(2, [lo, hi], fs=SR, btype='bandpass', output='sos'), x)


def noise(t, lo, hi):
    x = filter_band(rng.normal(size=len(t)), lo, hi)
    return x / np.std(x)


def envelope(t, attack, release):
    return np.clip(t / attack, 0, 1) * np.clip((t[-1] - t) / release, 0, 1)


@lru_cache(maxsize=None)
def string(note, style):
    """Stretched steel partials with pick and bridge nodes, then a cabinet."""
    lengths = {'open': 2.3, 'muted': .32, 'drive': 1.4, 'bass': 1.9}
    t = clock(lengths[style])
    f = 440 * 2 ** ((note - 69) / 12)
    phase = TAU * f * (t - .00032 * np.exp(-31 * t))
    damping = {'open': 1.9, 'muted': 14, 'drive': 2.7, 'bass': 1.5}[style]
    x = np.zeros_like(t)
    for i in range(1, 16):
        pick = np.sin(.23 * np.pi * i) * np.sin(.37 * np.pi * i)
        x += (pick / i ** 1.26) * np.exp(-(damping + .12 * i ** 1.55) * t) * np.sin(
            i * phase * (1 + 1.8e-5 * i * i))
    x += .035 * np.exp(-98 * t) * noise(t, 480, 4800)
    if style == 'open':
        # Resonator plate and a second string beating slightly flat.
        x += .17 * np.exp(-3 * t) * np.sin(phase * .996)
        x += .08 * np.exp(-44 * t) * np.sin(TAU * t * 226)
        x = filter_band(x, 112, 4800)
    elif style == 'bass':
        x = filter_band(np.tanh(x * 2), 37, 510)
    else:
        x = filter_band(np.tanh(x * 5.6 + .12), 117, 2900)
    return x * envelope(t, .002, .052)


def steel(note, duration, slide):
    """Slide into the note, add vibrato as the player settles on pitch."""
    t = clock(duration * STEP)
    f = 440 * 2 ** ((note - 69) / 12)
    pitch = f * 2 ** (slide * np.exp(-22 * t) / 12)
    pitch *= 1 + .0038 * np.sin(TAU * 4.76 * t) * np.minimum(t * 2, 1)
    p = TAU * np.cumsum(pitch) / SR
    x = np.sin(p) + .35 * np.sin(2 * p + .2) + .19 * np.sin(3 * p)
    x += .35 * np.sin(p * 1.003) + .18 * np.sin(p * 4.002)
    return (np.tanh(.85 * x) + .03 * noise(t, 430, 2800)) * envelope(t, .073, .18)


def percussion(part):
    t = clock(.68)
    if part == 'boot':
        x = np.sin(TAU * (54 * t - 1.35 * np.exp(-54 * t))) * np.exp(-10 * t)
        x += .18 * np.exp(-105 * t) * noise(t, 380, 2300)
    elif part == 'rim':
        x = .38 * np.exp(-16 * t) * noise(t, 810, 6400)
        x += .26 * np.exp(-24 * t) * noise(t, 125, 354)
        for f in (173, 288, 451):
            x += .36 * np.exp(-20 * t) * np.sin(TAU * f * t)
    elif part == 'drum':
        hz = rng.choice([89, 109, 146])
        x = np.sin(TAU * (hz * t - .9 * np.exp(-28 * t))) * np.exp(-8 * t)
        x += .2 * np.exp(-48 * t) * noise(t, 210, 1350)
    else:
        # Three links rattle after the main hit.
        x = noise(t, 3300, 9600) * np.exp(-54 * t)
        x += .35 * noise(t, 1600, 7400) * np.exp(-32 * np.abs(t - .04))
    return x * envelope(t, .0014, .06)


PICKING = [
    [(0, 1), (3, 3), (6, 2), (10, 4), (12, 3)],
    [(0, 1), (4, 2), (7, 3), (12, 2), (15, 4)],
    [(0, 1), (2, 2), (6, 4), (9, 3), (12, 2), (14, 3)],
    [(0, 1), (3, 2), (6, 3), (11, 2)],
]
BOOT = [(0, 6, 10), (0, 3, 9, 14), (0, 6, 8, 11), (0, 7, 10, 14)]
RIFF = [(0, 3, 6, 7, 10, 14), (0, 1, 6, 8, 11), (0, 3, 8, 10, 12, 15), (0, 6, 7, 10)]


def arrange(wave):
    size = round(len(CHANGES) * 16 * STEP * SR)
    track = np.zeros((size, 2))

    def play(pos, sound, gain, pan=0):
        at = ((bar * 16 + pos) * STEP + .014 * (pos % 2)) + rng.uniform(-.006, .006)
        start = round(at * SR) % size
        pan += rng.uniform(-.06, .06)
        stereo = sound[:, None] * gain * np.sqrt([.5 - pan / 2, .5 + pan / 2])
        n = min(size - start, len(sound))
        track[start:start+n] += stereo[:n]
        track[:len(sound)-n] += stereo[n:]

    for bar, name in enumerate(CHANGES):
        notes = CHORD[name]
        bass = notes[0]
        bridge = 16 <= bar <= 19
        ending = bar in (7, 15, 23, 31, 39)
        turn = (bar + bar // 8) % 4
        # A wheezing organ under the acoustic parts, a narrower interval
        # of saturated fifths underneath the louder rhythm section.
        if not wave or 16 <= bar <= 23:
            for i, note in enumerate(notes[1:]):
                t = clock(3.3)
                p = TAU * (440 * 2 ** ((note - 69) / 12)) * t
                x = np.sin(.998 * p) + .66 * np.sin(1.002 * p) + .23 * np.sin(2 * p)
                play(-1, x * envelope(t, .71, .72), .066, (-1) ** i * .61)
        for pos, note, length, slide in CALLS.get(bar, []):
            if not wave or bar in (1, 6, 8, 10, 13, 17, 21, 22, 25, 26, 32, 33, 37, 38):
                play(pos, steel(note - 12 * wave, length, slide), .25 if wave else .17, .22)
        if not wave:
            for pos, voice in PICKING[turn]:
                play(pos, string(notes[voice], 'open'), .29 if voice == 1 else .23, -.39)
            for pos in ([0, 10] if not ending else [0, 6]):
                play(pos, string(bass, 'bass'), .33 if not pos else .18)
            if 8 <= bar <= 15 or 24 <= bar <= 37:
                play(0, percussion('boot'), .24)
                play(8, percussion('rim'), .095, .34)
                for pos in (3, 6, 10, 13):
                    play(pos, percussion('chain'), rng.uniform(.022, .044), -.46)
            if ending:
                play(12, percussion('drum'), .14, .18)
                play(14, percussion('drum'), .09, -.18)
            continue

        for pos in ([0] if bridge else BOOT[turn]):
            play(pos, percussion('boot'), .49 if not pos else .33)
            play(pos, string(bass, 'bass'), .43 if not pos else .31)
        # Pairs of sixteenths alternate with held fifths and low interval slides.
        for pos in ([0, 10] if bridge else RIFF[turn]):
            held = pos == 0 or (pos in (6, 10) and bar % 3 == 1)
            tone = 'drive' if held else 'muted'
            play(pos, string(bass + 12, tone), .29, -.52)
            if held:
                play(pos + .06, string(bass + (18 if name in ('dim', 'e') else 19), tone), .24, .46)
        if not bridge:
            for pos in ([8] if bar < 8 or bar >= 32 else [4, 12]):
                play(pos, percussion('rim'), .43, .08)
                play(pos - .17, percussion('rim'), .12, -.38)
            for pos in (0, 2, 4, 6, 8, 10, 12, 14):
                play(pos, percussion('chain'), .047 if pos % 4 == 0 else .081, -.47)
        if ending or bridge or bar % 4 == 2:
            for pos in ([6, 10, 11, 14, 15] if ending else [8, 11, 14]):
                play(pos, percussion('drum'), .22 + .01 * pos, (pos - 10) * .1)
    return track


def master(track, wave):
    # Circular echoes and room tails wrap into bar one.
    size = len(track)
    t = clock(1.6)
    for side in range(2):
        impulse = .004 * noise(t, 166, 4200) * np.exp(-4.3 * t)
        impulse[:500] = 0
        for k in range(1, 4):
            impulse[round(k * STEP * 3 * SR) + side * 351] += .31 ** k
        tail = signal.oaconvolve(track[:, side], impulse)
        track[:, side] += tail[:size] * (.45 if wave else .84)
        track[:len(tail)-size, side] += tail[size:] * (.45 if wave else .84)
    # Preserve the pick attack on small speakers. Below the kick, roll off
    # both arrangements. Pad the filter with audio from the previous bar.
    for side in range(2):
        dry = np.concatenate((track[-SR:, side], track[:, side]))
        low_cut = signal.butter(2, 58 if wave else 48, fs=SR, btype='highpass', output='sos')
        body = signal.sosfilt(low_cut, dry)
        bite = filter_band(dry, 570, 2300)
        track[:, side] = (body + bite * (1.3 if wave else .75))[SR:]
    # Back away in the bridge and let the drums build into the last call.
    gain = np.interp(np.arange(size) / size * 40,
                     [0, 8, 12, 15.8, 16.1, 19, 22, 24, 31, 36, 39, 40],
                     [.94, 1.1, 1, .88, .68, .71, .88, 1.22, 1.11, 1, .77, .94])
    track *= gain[:, None]
    track -= track.mean(axis=0)
    return .81 * np.tanh(track * .19 / np.sqrt(np.mean(track ** 2)))


if __name__ == '__main__':
    ROOT.mkdir(parents=True, exist_ok=True)
    for title, wave in [('Windlass', False), ('Cut loose', True)]:
        pcm = master(arrange(wave), wave)
        subprocess.run([
            'ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '2',
            '-i', '-', '-c:a', 'libvorbis', '-q:a', '4', '-fflags', '+bitexact',
            '-metadata', f'title={title}', '-metadata', 'album=Dustline',
            str(ROOT / (title.replace(' ', '_').lower() + '.ogg')),
        ], input=pcm.astype('<f4').tobytes(), check=True)
