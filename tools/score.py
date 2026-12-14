"""Render the Dustline music from the score below.

Optional authoring tool. Use Python 3.10+, numpy, scipy and ffmpeg with
libvorbis on PATH. Run 'python3 tools/score.py', then 'godot --headless --import'.
All instruments are synthesized here. Playing or exporting the game needs
only the committed Ogg files. Match lengths within each map so a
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


def layer(track, at, sound, gain, pan, spread=.06):
    """Pan the part and wrap any overhanging notes into bar one."""
    size = len(track)
    start = round(at * SR) % size
    pan += rng.uniform(-spread, spread)
    stereo = sound[:, None] * gain * np.sqrt([.5 - pan / 2, .5 + pan / 2])
    n = min(size - start, len(sound))
    track[start:start+n] += stereo[:n]
    track[:len(sound)-n] += stereo[n:]


def arrange(wave):
    size = round(len(CHANGES) * 16 * STEP * SR)
    track = np.zeros((size, 2))

    def play(pos, sound, gain, pan=0):
        at = ((bar * 16 + pos) * STEP + .014 * (pos % 2)) + rng.uniform(-.006, .006)
        layer(track, at, sound, gain, pan)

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


# Limekiln Cut. The cart wheels divide each dotted beat into three. The
# rails play across them in twos. A five-bar pause between the two descents
# leaves space for the sound of the kiln drawing. 45 bars of 12/8 at 100.
EIGHTH = 60 / 100 / 3
GRADE = (
    'd d9 g g c b9 gm a7 '
    'd/f c d d/c b f/a g a7 '
    'gm d/f e b9 a '
    'd d9 g gm b9 f/a c dim '
    'd c b9 b a7 gm d/f a '
    'b d/c d d9 g gm a a7'
).split()

# The first three notes are the opening Pass whistle in reverse.
# Here the instrument is a bank of kiln flues. The lower voice answers
# from the other grade. Each event is (eighth, pitch, held eighths).
FLUES = {
    0: [(2, 74, 3), (6, 72, 2), (9, 69, 7)],
    2: [(0, 67, 4), (6, 71, 4), (11, 69, 2)],
    3: [(3, 67, 5)],
    4: [(3, 64, 4), (9, 67, 2)],
    5: [(0, 65, 6), (8, 62, 6)],
    6: [(6, 58, 4), (11, 61, 8)],
    8: [(2, 69, 3), (6, 67, 2), (9, 64, 7)],
    10: [(5, 65, 3), (9, 69, 8)],
    12: [(0, 70, 4), (6, 72, 2), (9, 77, 6)],
    13: [(8, 72, 4)],
    14: [(0, 71, 4), (6, 69, 3), (9, 67, 4)],
    15: [(5, 64, 5)],
    17: [(7, 57, 4), (11, 58, 6)],
    19: [(0, 62, 4), (5, 65, 4), (9, 64, 7)],
    21: [(0, 74, 4), (5, 72, 2), (9, 69, 7)],
    23: [(0, 67, 3), (4, 71, 5), (9, 70, 7)],
    24: [(6, 67, 2), (9, 65, 4)],
    26: [(5, 69, 3), (9, 67, 8)],
    28: [(2, 64, 3), (6, 61, 6)],
    30: [(2, 67, 4), (8, 64, 3)],
    31: [(0, 62, 7), (9, 65, 5)],
    33: [(0, 69, 6), (8, 67, 4)],
    34: [(4, 62, 8)],
    35: [(0, 65, 7), (9, 64, 9)],
    37: [(3, 62, 4), (9, 65, 2)],
    38: [(1, 69, 3), (5, 72, 3), (9, 74, 9)],
    40: [(0, 69, 3), (5, 65, 3), (9, 64, 3)],
    41: [(0, 62, 7)],
    42: [(2, 58, 4), (8, 62, 3)],
    43: [(3, 61, 7), (11, 57, 6)],
}


def rail(note):
    """Strike a suspended rail. The inharmonic modes damp before the pitch."""
    t = clock(1.55)
    p = TAU * (440 * 2 ** ((note - 69) / 12)) * t
    x = .53 * np.sin(p) * np.exp(-3.5 * t)
    x += .31 * np.sin(1.004 * p) * np.exp(-4.2 * t)
    for ratio, amp, decay in ((2.76, .17, 9), (5.4, .06, 22), (8.93, .05, 37)):
        x += amp * np.sin(p * ratio) * np.exp(-decay * t)
    x += .075 * noise(t, 310, 3400) * np.exp(-75 * t)
    return x * envelope(t, .002, .15)


def flue(note, beats):
    """Blown pipe, with a breath before the fundamental speaks."""
    t = clock(beats * EIGHTH)
    f = 440 * 2 ** ((note - 69) / 12)
    p = TAU * f * (t + .00081 * np.exp(-19 * t) + .000055 * np.sin(24 * t))
    air = filter_band(noise(t, 210, 5000), f * .8, f * 2.2)
    x = np.sin(p) + .13 * np.sin(2 * p) + .23 * np.sin(3.001 * p)
    x *= .89 + .11 * np.sin(TAU * (t * 3.9 + rng.uniform()))
    x += air * (.9 * np.exp(-19 * t) + .14)
    return x * envelope(t, .106, .19)


def quarry(wave):
    size = round(len(GRADE) * 12 * EIGHTH * SR)
    track = np.zeros((size, 2))

    def play(pos, sound, gain, pan=0):
        at = (bar * 12 + pos) * EIGHTH + rng.uniform(-.004, .004)
        layer(track, at, sound, gain, pan, .05)

    for bar, name in enumerate(GRADE):
        bass, low, mid, top, high = CHORD[name]
        # Two wheelsets travel out of step until the last eight bars.
        crossing = 16 <= bar <= 20
        together = bar >= 37
        if bar in (0, 8, 16, 21, 29, 37, 43):
            t = clock(5.2)
            draft = noise(t, 150, 500) + .38 * noise(t, 580, 2700)
            play(-4, draft * envelope(t, 1.7, 3.1), .024, .36 * (-1)**bar)
        for at, pitch, length in FLUES.get(bar, []):
            if not wave or bar < 4 or crossing or bar in (10, 12, 14, 21, 23, 24, 28, 33, 38, 40, 43):
                play(at, flue(pitch - 12 * wave, length), .165 if wave else .115, .27)
        # One rail sounds from each bank. A gap opens in the fifth bar
        # of the middle passage to let the drums pick up the second descent.
        if crossing:
            pins = [(0, low), (7, top)] if bar != 20 else []
        elif together or bar in (6, 12, 14, 22, 32, 34):
            pins = [(0, low), (2, mid), (4, top), (6, high), (8, top), (10, mid)]
        elif bar % 2:
            pins = [(2, top), (5, mid), (9, high)]
        else:
            pins = [(0, low), (3, mid), (5, top), (8, high)]
        for i, (pos, note) in enumerate(pins):
            play(pos, rail(note), .24 if not wave else .178, (-1)**i * .51)
        if not wave:
            play(0, string(bass, 'bass'), .32)
            play(6, string(mid, 'open'), .16, -.31)
            for pitch, pan in [(mid, -.56), (low, .45)]:
                t = clock(3.9)
                p = TAU * (440 * 2 ** ((pitch - 69) / 12)) * t
                drone = np.sin(.998 * p) + .63 * np.sin(1.002 * p) + .28 * np.sin(3 * p)
                play(-2, drone * envelope(t, .9, 1.5), .067, pan)
            if 8 <= bar < 16 or 25 <= bar < 42:
                play(0, percussion('boot'), .18)
                play(5, percussion('rim'), .057, -.25)
                play(8, percussion('drum'), .12, .3)
            continue

        # Short-long pairs are axles crossing joints, one on each side.
        if not crossing:
            for at in ([0, 3, 6, 9] if together else [0, 6]):
                play(at, percussion('rim'), .20 if at % 2 == 0 else .36, -.11)
                play(at + .37, percussion('rim'), .105, .44)
            for at in range(12):
                if at % 3 != 1:
                    play(at, percussion('chain'), .036 if at % 3 == 0 else .05, -.54)
        pulse = (0,) if crossing else ((0, 5, 6, 8, 11) if bar % 2 else (0, 2, 6, 9))
        for at in pulse:
            play(at, percussion('boot'), .47 if at == 0 else .3)
            play(at, string(bass, 'bass'), .41 if at == 0 else .275)
            play(at, string(low, 'drive' if at in (0, 6) else 'muted'), .22, -.41)
            if at in (0, 6) and not crossing:
                play(at + .05, string(mid, 'muted'), .16, .44)
        if bar in (7, 15, 20, 28, 36, 44):
            for at in (6, 7, 8, 10, 10.5, 11):
                play(at, percussion('drum'), .18 + .021 * (at - 6), .24 * (at - 8))
        elif not crossing:
            play(3, percussion('drum'), .22, .36)
            play(9, percussion('drum'), .27, .12)
    return track


# Salt Exchange, 36 bars of 5/4. Three bogies then two, with a short
# interruption at the points. The axle pairs come back in reverse order.
BEAT = 60 / 108
SIDING = (
    'd9 d/c b9 f/a gm c e a7 '
    'd d/f g gm b f/a gm a '
    'd9 d/c b9 a7 '
    'd f c g b9 gm e a7 '
    'd9 d/c g gm b f/a dim a7'
).split()

# Shift the Pass whistle one note round. The signal now falls a fourth
# before it rises a third. Entries are (beat, MIDI note, held beats).
SIGNAL = {
    0: [(1.5, 74, 1), (3, 69, .7), (4, 72, 2.5)],
    1: [(3, 69, 1.5)],
    2: [(0, 70, 1.75), (2, 65, .75), (3, 62, 2)],
    3: [(1, 60, .8), (2, 65, 2.5)],
    4: [(1.5, 67, 1), (3, 62, .75), (4, 65, 1.5)],
    5: [(1, 64, 1.5), (3, 67, 2.25)],
    6: [(1, 70, 1.25), (2.5, 67, 1.5), (4, 64, 1.3)],
    7: [(1, 61, 2.25)],
    8: [(0, 62, 3), (4, 69, 1.5)],
    9: [(1, 72, 1), (2.5, 74, 2.75)],
    10: [(2, 71, 2), (4, 69, 1)],
    11: [(0, 70, 2.75), (3.5, 67, .75)],
    12: [(0, 65, 1), (1.5, 70, 1.5), (3, 74, 3)],
    13: [(1.5, 72, 1), (3, 69, 2.5)],
    14: [(2, 67, 1.5), (4, 62, 1.75)],
    15: [(1, 61, 2)],
    17: [(1.5, 74, 1), (3, 69, .75), (4, 72, 2)],
    18: [(2, 70, 1.5), (4, 65, 1.5)],
    19: [(1, 64, 1), (2, 61, 1.5)],
    20: [(0, 62, 2.5), (3, 65, 1.5)],
    21: [(0, 69, 2), (2.5, 72, 1), (4, 69, .8)],
    22: [(0, 67, 2.75), (3, 64, 1.25)],
    23: [(1, 62, 2), (3, 59, 1.5)],
    24: [(1, 58, 1), (2, 62, 1.75), (4, 65, 1.75)],
    25: [(1, 67, 1.5), (3, 70, 1)],
    26: [(0, 67, .8), (1, 64, 1), (2.5, 62, 2)],
    27: [(0, 61, 2), (3, 69, 1)],
    28: [(1, 74, 1.75), (3, 69, .75), (4, 72, 3.5)],
    30: [(1, 71, 1), (2, 67, .8), (3, 62, 2)],
    31: [(1, 58, .75), (2, 62, 1), (3, 65, 2)],
    32: [(0, 70, 2), (2.5, 74, 1), (4, 72, 2.5)],
    33: [(3, 69, 2)],
    34: [(1, 64, .75), (2, 67, 1.5), (4, 61, 2)],
    35: [(1.5, 57, 2.75)],
}


def glass(note):
    """A buoy tapped with felt. The brine rocks out of phase with the glass."""
    t = clock(2.8)
    p = TAU * (440 * 2 ** ((note - 69) / 12)) * t
    x = np.sin(p + .13 * np.sin(TAU * 2.3 * t))
    x += .51 * np.sin(p * 1.0035)
    x = x * np.exp(-1.9 * t) + .17 * np.sin(2.69 * p) * np.exp(-6 * t)
    x += .08 * noise(t, 290, 1200) * np.exp(-42 * t)
    return x * envelope(t, .008, .26)


def reed(note, beats, loaded):
    """Two beating reeds, a late intake of air in the lower rank."""
    t = clock((beats + .16) * BEAT)
    f = 440 * 2 ** ((note - 69) / 12)
    # The note settles as the bellows open.
    p = TAU * f * (t + .0014 * np.exp(-23 * t) + .000063 * np.sin(31 * t))
    x = np.zeros_like(t)
    for rank, amp in enumerate((1, .5, .2, .14, .13, .035), 1):
        x += amp * np.sin(rank * p) * np.exp(-rank * t * .31)
        x += .72 * amp * np.sin(rank * p * .994) * envelope(t, .16, .09)
    x += .048 * noise(t, 260, 1480) * np.exp(-4.5 * t)
    return np.tanh(x * (1 if loaded else .62)) * envelope(t, .063, .18)


def joint():
    """Dull impact of a wheel through a frog. A second axle follows."""
    t = clock(.69)
    x = np.sin(TAU * (94 * t - .65 * np.exp(-62*t))) * np.exp(-22*t)
    x += .52 * np.sin(TAU * 256 * t) * np.exp(-12*t)
    x += .21 * noise(t, 480, 2400) * np.exp(-33*t)
    return x * envelope(t, .0017, .065)


def exchange(wave):
    track = np.zeros((round(len(SIDING) * 5 * BEAT * SR), 2))

    def play(pos, sound, gain, pan=0):
        at = (bar * 5 + pos) * BEAT + rng.uniform(-.005, .005)
        layer(track, at, sound, gain, pan)

    for bar, name in enumerate(SIDING):
        bass, low, mid, top, high = CHORD[name]
        pause = 16 <= bar < 20
        short_first = 20 <= bar < 28 or bar in (3, 7, 11, 15, 31, 33, 35)
        split = 2 if short_first else 3
        if bar in (0, 7, 14, 16, 19, 27, 34):
            # The wind crosses the pans. At the turnout it is almost alone.
            t = clock(6.6)
            gust = noise(t, 98, 238) + .17 * noise(t, 1550, 6800)
            for pan in (-.68, .68):
                play(-2 + pan, gust * envelope(t, 2.1, 4.15), .036, pan)
        if not wave or bar < 5 or pause or 8 <= bar < 13 or 20 <= bar < 24 or bar >= 28:
            for at, note, held in SIGNAL.get(bar, []):
                play(at, reed(note - 12 * wave, held, wave), .173 if wave else .135, .22)
        if not wave or pause:
            # Two suspended wires, struck on opposite ends of the bridge.
            play(0, string(bass, 'bass'), .27)
            for pos, note, pan in ((-.5, low, .6), (split - .5, mid, -.6)):
                t = clock(3.7)
                p = TAU * (440 * 2 ** ((note - 69) / 12)) * t
                wire = np.sin(p) + .57 * np.sin(2.006 * p) + .33 * np.sin(3.001 * p)
                play(pos, wire * envelope(t, .88, 1.44), .064, pan)
            if bar != 16:
                play(.5, glass(top), .167, -.41)
                play(split, glass(high), .108, .45)
            if (bar % 2 == 0 or bar >= 28) and not pause:
                play(split + .5, string(mid, 'open'), .21, -.34)
                play(4.5, glass(low), .1, -.48)
            if pause and bar != 19:
                continue
        if not wave:
            if 8 <= bar < 15 or 20 <= bar < 34:
                play(0, joint(), .12, -.08)
                play(split, percussion('boot'), .19)
                play(split + .34, joint(), .083, .15)
            continue

        # One pair of wheels at each joint. Sliding the second pair
        # ahead a beat trades the short and long sides of the pattern.
        for pos in (0, split):
            play(pos, joint(), .29, -.26)
            play(pos + .34, joint(), .235, .24)
            play(pos, string(bass, 'bass'), .39)
            play(pos, percussion('boot'), .44)
            play(pos + .5, string(low, 'muted'), .21, -.39)
            play(pos + 1, percussion('rim'), .23, .1)
            play(pos + 1, string(mid, 'drive'), .185, .47)
        if bar in (7, 15, 19, 27, 35):
            for pos in (3, 3.5, 4.25, 4.5, 4.75):
                play(pos, percussion('drum'), .24, .44 * (pos - 4))
        elif bar % 2 == 0:
            play(4.5, glass(high), .145, -.37)
        else:
            play(4.25, percussion('boot'), .29)
            play(4.25, string(bass, 'bass'), .28)
        if 8 <= bar < 16 or 20 <= bar < 35:
            for step in range(10):
                play(step / 2, percussion('chain'), .033 if step % 2 else .052, -.56)
            play(split - .5, string(low, 'drive'), .165, -.5)
    return track


# Breakers and Slack water. The winch turns in three, then the drums
# pull against it in two. Let the gears fall silent in the eye of the storm.
SWELL = 60 / 90
TIDAL_CHANGES = (
    'd d9 d/c gm b9 f/a csus c '
    'd d/f gm b9 d/c e a7 a '
    'gm d/f e d9 b f/a gm c '
    'd d/c b b9 f/a c d9 a7 '
    'b9 c gm d/f gm e dim a7 '
    'd c gm b9 d/f e a7 a'
).split()
# Bar -> pickup, MIDI pitch, length (beats), scoop in semitones.
SOUNDINGS = {
    1: [(1, 74, 3, -2)], 2: [(1, 72, 1, 0), (2, 69, 1.5, 2)],
    3: [(1, 67, 1, 0), (2, 65, 4, 2)],
    5: [(2.5, 69, .5, -1)], 6: [(0, 67, 3.5, 2)],
    8: [(1, 62, 1, -2), (2, 65, 1.5, -1)],
    9: [(1, 69, 1, 0), (2, 72, 1, -2)], 10: [(0, 70, 3.5, 2)],
    12: [(0, 69, 1.5, 1), (1.5, 65, 1.5, 0)],
    13: [(0, 62, 2.5, 3)], 14: [(0, 61, 3.5, 1)],
    17: [(0, 69, 2, -1), (2, 65, 2, 0)], 18: [(1, 64, 4.5, 1)],
    21: [(0, 65, 1, -1), (1, 69, 1, -2), (2, 72, 2, -2)],
    22: [(1, 70, 2, 2)], 23: [(0, 67, 1, 0), (1, 64, 1.5, 3)],
    24: [(0, 62, 3.5, 2)], 25: [(1, 65, 1.5, -1)],
    26: [(0, 69, 1.5, -2), (1.5, 70, 1.5, 0)], 27: [(0, 72, 3.5, -2)],
    29: [(1, 67, 1, 2), (2, 72, 1, -2)], 30: [(0, 69, 3, 3)],
    32: [(0, 77, 2.5, -2)], 33: [(0, 76, 2.5, 1)],
    34: [(0, 74, 4, 2)], 35: [(1.5, 69, 1.5, -2)],
    36: [(0, 70, 1.5, 0), (1.5, 67, 1.5, 2)], 37: [(0, 64, 3, 1)],
    38: [(1, 61, 2, -1)], 39: [(0, 57, 2, 2)],
    41: [(1, 72, 1, -1), (2, 69, 1, 0)], 42: [(0, 67, 4, 2)],
    44: [(0, 65, 2.5, 2)], 45: [(0, 64, 4, 1)],
}


def reeds(note):
    """Double reed in a steel pipe, with the air supply drifting out of tune."""
    t = clock(2.52)
    phase = TAU * 440 * 2 ** ((note - 69) / 12) * t
    phase += .18 * np.sin(TAU * 3.4 * t) * t
    x = np.sin(phase) + .66 * np.sin(.996 * phase)
    x += .28 * np.sin(phase * 2) + .25 * np.sin(phase * 3.002)
    x += .061 * noise(t, 310, 1430)
    return x * envelope(t, .51, .8)


def wash(track, at, pan, gain):
    t = clock(4.3)
    ground = noise(t, 80, 302) * envelope(t, .73, 3.5)
    foam = noise(t, 385, 3630) * envelope(t, 1.54, 2.73)
    layer(track, at, ground + .45 * foam, gain, pan)


def coast(wave):
    track = np.zeros((len(TIDAL_CHANGES) * 2 * SR, 2))

    def play(pos, sound, gain, pan=0):
        at = 2 * bar + pos * SWELL + rng.uniform(-.009, .009)
        layer(track, at, sound, gain, pan)

    for bar, name in enumerate(TIDAL_CHANGES):
        bass, low, middle, top, high = CHORD[name]
        eye = 16 <= bar <= 19 or bar >= 46
        turning = bar % 8 == 7
        pull = wave and not eye
        if bar % 2 == 0:
            wash(track, bar * 2 - .8, .76 if bar % 4 else -.72, .024 if pull else .016)
        for i, note in enumerate([middle, top, high if not pull else low]):
            play(-.3, reeds(note), .04 if pull else .049, (-1) ** (i + bar) * .54)
        for pos, note, length, slide in SOUNDINGS.get(bar, []):
            play(pos, steel(note - 12 * pull, length * SWELL / STEP, slide),
                 .213 if pull else .146, .16)
        play(0, string(bass, 'bass'), .39 if pull else .26)
        if not pull:
            if not eye:
                play(.55, string(low, 'open'), .194, -.43)
                play(1, string(top if bar % 4 else high, 'open'), .17, -.31)
                play(2.07, string(middle, 'open'), .15, -.39)
            if bar % 8 in (0, 1, 3, 6):
                play(1.56, percussion('chain'), .04, .69)
                play(2, percussion('drum'), .132, .31)
            continue
        # The heaviest stroke lands halfway through a bar while the
        # hanging chain marks all three clicks of the ratchet.
        for pos in (0, 1, 2):
            play(pos + .048, percussion('chain'), .099 if pos == 0 else .066, -.61)
            play(pos + .518, string(middle, 'muted'), .127, -.33)
        for pos in (0, 1.5):
            play(pos, percussion('boot'), .48, .07)
            play(pos, string(low, 'drive'), .262, .47)
        play(1.5, string(bass, 'bass'), .294)
        play(1.5, percussion('rim'), .196, -.27)
        if turning:
            for pos in (1, 1.25, 2, 2.5, 2.75):
                play(pos, percussion('drum'), .253, (pos - 2) * .57)
        elif bar % 2:
            play(2.25, percussion('drum'), .246, .31)
            play(2.5, string(bass + 12, 'drive'), .18, .47)
        else:
            play(.75, percussion('drum'), .216, -.31)
    return track


def outfall(_wave):
    """From D minor to D major. Take away the drums and let the surf return."""
    tonic = (38, 50, 57, 66, 69)
    ninth = (38, 50, 57, 64, 66)
    changes = [CHORD[s] for s in 'd b9 f/a c gm a7'.split()]
    changes += [tonic, ninth, CHORD['g'], CHORD['gm'], tonic, ninth]
    # Pump whistle completes its ascent in the second phrase.
    tune = {
        0: [(1, 69, 1, -1), (2, 72, 1, -2)], 1: [(0, 74, 3, -2)],
        2: [(0, 72, 1.5, 0), (1.5, 69, 1.5, 2)], 3: [(0, 67, 2.5, 2)],
        4: [(0, 65, 1, 0), (1, 67, 1, -1), (2, 70, 1, -2)],
        5: [(0, 69, 1, 0), (1, 73, 1, -2), (2, 76, 1, -2)],
        6: [(0, 78, 3, -1)], 7: [(0, 76, 1, 0), (1, 74, 3, 2)],
        8: [(1, 71, 2, 0)], 9: [(0, 70, 2.5, 1)], 10: [(0, 69, 3.5, 0)],
    }
    track = np.zeros((24 * SR, 2))
    for bar, (bass, low, middle, top, high) in enumerate(changes):
        start = 2 * bar
        if bar % 2 == 0:
            wash(track, start - 1, -.68 if bar % 4 else .68, .021)
        for i, note in enumerate((low, middle, top, high)):
            layer(track, start - .13, reeds(note), .051, .51 * (-1) ** i)
        layer(track, start, string(bass, 'bass'), .264, .03)
        for pos, note, dur, slide in tune.get(bar, []):
            layer(track, start + pos * SWELL, steel(note, dur * SWELL / STEP, slide), .128, .14)
        if bar < 10:
            for i, note in enumerate((low, middle, top, high)):
                layer(track, start + .35 * i, string(note, 'open'), .196, -.41)
        elif bar == 10:
            for i, note in enumerate((low, middle, top, high, 74)):
                layer(track, start + .069 * i, string(note, 'open'), .231, -.36)
    return track


def master(track, wave, echo=STEP * 3):
    # Circular echoes and room tails wrap into bar one.
    size = len(track)
    t = clock(1.6)
    for side in range(2):
        impulse = .004 * noise(t, 166, 4200) * np.exp(-4.3 * t)
        impulse[:500] = 0
        for k in range(1, 4):
            impulse[round(k * echo * SR) + side * 351] += .31 ** k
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
    songs = [('Windlass', arrange, False), ('Cut loose', arrange, True),
             ('First draw', quarry, False), ('Wheel slip', quarry, True),
             ('Glass float', exchange, False), ('Points locked', exchange, True),
             ('Slack water', coast, False), ('Breakers', coast, True),
             ('Outfall', outfall, False)]
    echoes = {arrange: STEP * 3, quarry: EIGHTH * 2, exchange: BEAT * .75,
              coast: SWELL * .75, outfall: SWELL * .75}
    for title, session, wave in songs:
        pcm = master(session(wave), wave, echo=echoes[session])
        subprocess.run([
            'ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '2',
            '-i', '-', '-c:a', 'libvorbis', '-q:a', '4', '-fflags', '+bitexact',
            '-metadata', f'title={title}', '-metadata', 'album=Dustline',
            str(ROOT / (title.replace(' ', '_').lower() + '.ogg')),
        ], input=pcm.astype('<f4').tobytes(), check=True)
