"""Place ground dressing from tools/dressing_survey.gd output and write
src/regional/dressing_data.gd.

From the project root, with Godot 4.7.2 on PATH as godot (or GODOT set):
    python3 tools/dressing_pack.py            # survey every stop, then pack
    python3 tools/dressing_pack.py --reuse    # pack existing surveys in /tmp
Placement is deterministic for each stop.
"""
import json
import math
import os
import random
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'src/regional/dressing_data.gd'
WORK = Path(os.environ.get('DRESSING_WORK', '/tmp/dustline-dressing'))
ROCK, PEBBLES, SCRUB, TUFT, STAIN, RUT, CRACK, PLANK, PIPE, TYRE, DRUM, SNOWROCK, OUTCROP, SNOWCROP, BUSHCROP, HEAP = range(16)
STYLE = {'canal': 'desert', 'siphon': 'desert', 'zero': 'desert', 'registry': 'salt',
         'thaw': 'snow', 'gallery': 'snow', 'beds': 'green', 'mill': 'yard',
         'dock': 'yard', 'draw': 'yard', 'ferry': 'yard', 'taps': 'yard'}
# kind: zones -> square metres per item, footprint radius, flat
SPEC = {
    'desert': [(ROCK, {'open': 7, 'verge': 18, 'build': 10}, .5), (SCRUB, {'open': 5, 'verge': 7, 'build': 9}, .32),
               (PEBBLES, {'open': 5, 'verge': 6, 'build': 6}, .3), (TUFT, {'open': 8, 'build': 9}, .14),
               (RUT, {'open': 22, 'build': 18}, 0), (STAIN, {'open': 14, 'build': 12}, 0),
               ('debris', {'open': 40, 'verge': 28}, .3)],
    'salt': [(CRACK, {'open': 2.2, 'build': 2.2, 'verge': 3}, 0), (ROCK, {'open': 10, 'verge': 22, 'build': 14}, .45),
             (SCRUB, {'open': 7, 'verge': 9, 'build': 12}, .3), (PEBBLES, {'open': 6, 'verge': 7, 'build': 8}, .3),
             (RUT, {'open': 20, 'build': 18}, 0), (STAIN, {'open': 16, 'build': 16}, 0),
             ('debris', {'open': 50, 'verge': 36}, .3)],
    'snow': [(SNOWROCK, {'open': 8, 'verge': 18, 'build': 12}, .5), (TUFT, {'open': 4, 'verge': 5, 'build': 6}, .14),
             (PEBBLES, {'open': 10, 'verge': 10, 'build': 14}, .3), (RUT, {'open': 18, 'build': 16}, 0),
             (STAIN, {'open': 20, 'build': 18}, 0), ('debris', {'open': 60, 'verge': 45}, .3)],
    'green': [(TUFT, {'open': 2.2, 'verge': 2.6, 'build': 3}, .12), (ROCK, {'open': 12, 'verge': 24, 'build': 16}, .45),
              (PEBBLES, {'open': 8, 'verge': 8, 'build': 10}, .3), (STAIN, {'open': 14, 'build': 14}, 0),
              (RUT, {'open': 28, 'build': 26}, 0), ('debris', {'open': 70, 'verge': 50}, .3)],
    'yard': [(STAIN, {'open': 7, 'build': 7, 'verge': 10}, 0), (CRACK, {'open': 5, 'build': 5, 'verge': 7}, 0),
             (PEBBLES, {'open': 9, 'verge': 9, 'build': 12}, .3), (TUFT, {'open': 12, 'verge': 10, 'build': 16}, .12),
             ('debris', {'open': 18, 'verge': 16}, .3)],
}
# Outcrops and heaps past the play area: the kind and its stone or paint.
CROP = {'desert': (OUTCROP, 'a8723f'), 'salt': (OUTCROP, '9f9682'), 'snow': (SNOWCROP, '75736d'),
        'green': (BUSHCROP, '77735f'), 'yard': (HEAP, '74452f')}
OUTSIDE = ('Outside the roadworks', 'Outside the cut')
CROP_RADIUS = .9
EDGE_RADIUS = 1.2
SCRUB_TONE = {'desert': '57503a', 'salt': '5a5039', 'snow': '54493a', 'green': '4c5a2e', 'yard': '4e5636'}
TUFT_TONE = {'desert': '8a7448', 'salt': '7f6f4c', 'snow': '6d5c42', 'green': '4f6a2c', 'yard': '4d5c33'}
DEBRIS = [(PLANK, '6b5541'), (PIPE, '5d6366'), (TYRE, '2b2826'), (DRUM, '74452f'), (DRUM, '41595a'), (PLANK, '7a6047')]


def rgb(h):
    return [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]


def shade(c, k):
    return [max(0., min(1., v * (1 - k))) for v in c]


def lighten(c, k):
    return [min(1., v + (1 - v) * k) for v in c]


def survey(site):
    WORK.mkdir(parents=True, exist_ok=True)
    out = WORK / f'{site}.json'
    godot = os.environ.get('GODOT', 'godot')
    subprocess.run([godot, '--headless', '-s', 'tools/dressing_survey.gd', '--', site, str(out)],
                   cwd=ROOT, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=300)
    return json.loads(out.read_text().replace('inf', '1e9'))


def place(site, d):
    style = STYLE[site]
    rng = random.Random(f'dustline-{site}')
    cell = d['cell']
    ox, oz = d['origin']
    grid = {}
    for entry in d['cells']:
        zone, x, y, z, road, tone = entry[:6]
        rule = entry[6] if len(entry) > 6 else None
        grid[(round((x - ox) / cell - .5), round((z - oz) / cell - .5))] = (zone, x, y, z, road, tone, rule)
    # The survey reads the top mesh's own colour. Under a shader or a decal
    # that can be far from what shows, so each cell takes the median of the
    # ground around it, and a cell that disagrees with its surroundings
    # takes nothing at all.
    blocks = {}
    for (cx, cz), cell_data in grid.items():
        blocks.setdefault((cx // 4, cz // 4), []).append(rgb(cell_data[5]))
    def median(values):
        values = sorted(values)
        return values[len(values) // 2]
    near = {}
    for (bx, bz) in blocks:
        pool = [c for i in (-1, 0, 1) for j in (-1, 0, 1) for c in blocks.get((bx + i, bz + j), ())]
        near[(bx, bz)] = [median([c[k] for c in pool]) for k in range(3)]
    def luma(c):
        return .3 * c[0] + .59 * c[1] + .11 * c[2]
    keys = sorted(grid)
    rng.shuffle(keys)
    taken = set()
    flat_taken = set()
    items = []

    def foot(cx, cz, radius):
        r = int(math.ceil(radius / cell))
        return [(cx + i, cz + j) for i in range(-r, r + 1) for j in range(-r, r + 1)
                if (i * i + j * j) * cell * cell <= radius * radius + 1e-9]

    def free(cells, zones, flat):
        for c in cells:
            if c not in grid or grid[c][0] not in zones:
                return False
            if (c in flat_taken) if flat else (c in taken):
                return False
        return True

    piles = []
    kind, stone = CROP[style]
    sites = [tuple(q) for q in d.get('sites', [])]
    x0, z0, x1, z1 = d.get('bounds', [-1e9, -1e9, 1e9, 1e9])
    build_area = sum(1 for v in grid.values() if v[0] == 'build') * cell * cell
    edge_area = sum(1 for v in grid.values() if v[6] in OUTSIDE) * cell * cell
    # Buildable ground stays as designed: a stop's pads and fittings are not
    # all numbered plots, so outcrops keep to the ground past the play area.
    caps = {'build': 0, 'edge': min(14, round(edge_area / 40))}
    used = {'build': 0, 'edge': 0}
    crop_rng = random.Random(f'dustline-{site}-crops')
    order = sorted(grid)
    crop_rng.shuffle(order)

    def outside(key):
        # Edge ground nearest the play area shows most, so it goes first.
        _, x, _, z, *_ = grid[key]
        return max(x0 - x, x - x1, z0 - z, z - z1, 0.)
    order.sort(key=lambda k: (0 if grid[k][6] == '' else 1, round(outside(k))))
    for key in order:
        zone, x, y, z, road, tone, cell_rule = grid[key]
        if cell_rule is None:
            break
        if cell_rule == '':
            group = 'build'
            if road < 4.6 or any(math.hypot(x - a, z - b) < 3.2 for a, b in sites):
                continue
        elif cell_rule in OUTSIDE:
            group = 'edge'
            # Wholly past the edge, so no crew ever stands against one.
            if road < 2.6 or outside(key) < EDGE_RADIUS + .6 or not (x0 - 7 <= x <= x1 + 7 and z0 - 7 <= z <= z1 + 7):
                continue
        else:
            continue
        if used[group] >= caps[group] or any(math.hypot(x - a, z - b) < 6. for a, b in piles):
            continue
        radius = CROP_RADIUS if group == 'build' else EDGE_RADIUS
        cells = foot(*key, radius * 1.15)
        if any(c not in grid or grid[c][6] not in ('',) + OUTSIDE or abs(grid[c][2] - y) > .05 for c in cells):
            continue
        ground = near[(key[0] // 4, key[1] // 4)]
        gpack = int(''.join('%02x' % round(c * 255) for c in ground), 16)
        paint = shade(rgb(stone), crop_rng.uniform(-.06, .1))
        snag = crop_rng.uniform(1.05, 1.6) if kind in (OUTCROP, SNOWCROP) and crop_rng.random() < .55 else 0.
        items.append([kind, x, y, z, radius * crop_rng.uniform(.88, 1.05), snag, crop_rng.uniform(-math.pi, math.pi), *paint, gpack])
        piles.append((x, z))
        used[group] += 1
        taken.update(foot(*key, radius * 1.25))
        flat_taken.update(foot(*key, radius * 1.25))
    for kind, zones, radius in SPEC[style]:
        for key in keys:
            zone, x, y, z, road, tone = grid[key][:6]
            area = zones.get(zone)
            if not area or rng.random() > cell * cell / area:
                continue
            ground = near[(key[0] // 4, key[1] // 4)]
            if abs(luma(rgb(tone)) - luma(ground)) > .12:
                continue
            gpack = int(''.join('%02x' % round(c * 255) for c in ground), 16)
            luma_ground = luma(ground)
            if style == 'salt' and kind == CRACK and luma_ground < .6:
                continue
            if style == 'salt' and kind in (ROCK, SCRUB, PEBBLES) and luma_ground > .66:
                continue
            build = zone == 'build'
            yaw = rng.uniform(-math.pi, math.pi)
            if kind == RUT:
                length = rng.uniform(4., 7.5)
                cells = []
                for k in range(9):
                    u = k / 8 - .5
                    cells += foot(key[0] + round(math.cos(yaw) * u * length / cell),
                                  key[1] + round(math.sin(yaw) * u * length / cell), .3)
                if not free(cells, ('open', 'build', 'verge'), True):
                    continue
                flat_taken.update(cells)
                track = lighten(ground, .14) if style in ('desert', 'salt') else shade(ground, .18)
                items.append([RUT, x, y, z, length, rng.uniform(-.3, .3), yaw, *track, gpack])
                continue
            if kind in (STAIN, CRACK):
                r = rng.uniform(.5, 1.4) if kind == STAIN else rng.uniform(.5, 1.3)
                cells = foot(*key, r * .8)
                if not free(cells, tuple(zones), True):
                    continue
                flat_taken.update(cells)
                if kind == CRACK:
                    tint = shade(ground, .42)
                elif style == 'yard':
                    tint = shade(ground, rng.uniform(.22, .38))
                else:
                    tint = shade(ground, rng.uniform(.1, .18)) if rng.random() < .7 else lighten(ground, rng.uniform(.05, .09))
                items.append([kind, x, y, z, r, 0, yaw, *tint, gpack])
                continue
            cells = foot(*key, radius)
            if not free(cells, tuple(zones), False):
                continue
            taken.update(foot(*key, radius + .25))
            if kind in (ROCK, SNOWROCK):
                cap = {'open': .42, 'verge': .18, 'build': .09}[zone]
                if zone == 'open' and rng.random() < .12:
                    cap = .75
                for n in range(rng.choice((1, 2, 3, 4)) if zone == 'open' else rng.choice((1, 1, 2))):
                    r = rng.uniform(.08, cap) if n == 0 else rng.uniform(.05, cap * .6)
                    dx, dz = (0, 0) if n == 0 else (rng.uniform(-.3, .3), rng.uniform(-.3, .3))
                    rock = lighten(ground, .08) if style != 'snow' else shade([.52, .5, .48], rng.uniform(0, .15))
                    rock = shade(rock, rng.uniform(-.05, .12))
                    tall = r * rng.uniform(.45, .8) if zone != 'build' else min(.06, r * rng.uniform(.4, .65))
                    items.append([kind, x + dx, y, z + dz, r, tall, rng.uniform(-3, 3), *rock, gpack])
            elif kind == PEBBLES:
                items.append([PEBBLES, x, y, z, rng.uniform(.18, .32), 0, 0, *lighten(ground, .06), gpack])
            elif kind == SCRUB:
                h = rng.uniform(.06, .12) if build else rng.uniform(.08, .17 if zone == 'verge' else .2)
                items.append([SCRUB, x, y, z, rng.uniform(.12, .25), h, 0, *rgb(SCRUB_TONE[style]), gpack])
            elif kind == TUFT:
                h = rng.uniform(.04, .08) if build else rng.uniform(.05, .1)
                items.append([TUFT, x, y, z, rng.uniform(.05, .11), h, 0, *rgb(TUFT_TONE[style]), gpack])
            elif kind == 'debris':
                what, tone_hex = rng.choice(DEBRIS)
                paint = shade(rgb(tone_hex), rng.uniform(-.05, .15))
                if what == PLANK:
                    items.append([PLANK, x, y, z, rng.uniform(.3, .6), 0, yaw, *paint, gpack])
                elif what == PIPE:
                    items.append([PIPE, x, y, z, rng.uniform(.25, .5), rng.uniform(.03, .05), yaw, *paint, gpack])
                elif what == TYRE:
                    items.append([TYRE, x, y, z, rng.uniform(.13, .18), 0, 0, *paint, gpack])
                else:
                    items.append([DRUM, x, y, z, .1, 0, yaw, *paint, gpack])
    return items, piles


def main():
    reuse = '--reuse' in sys.argv
    lines = ['extends RefCounted', '## Generated by tools/dressing_pack.py from tools/dressing_survey.gd. Do not edit.',
             '## Per item: kind, x, y, z, size, height or bend, yaw, r, g, b, ground RGB.',
             ]
    sites_lines = ['static var SITES:={']
    for site in STYLE:
        path = WORK / f'{site}.json'
        d = json.loads(path.read_text().replace('inf', '1e9')) if reuse and path.exists() else survey(site)
        items, piles = place(site, d)
        flat = ','.join(f'{v:.4g}' if isinstance(v, float) else str(v) for item in items for v in item)
        sites_lines.append(f'\t"{site}":PackedFloat32Array([{flat}]),')

        counts = {}
        for it in items:
            counts[it[0]] = counts.get(it[0], 0) + 1
        print(site, len(items), 'items', dict(sorted(counts.items())), len(piles), 'piles')
    sites_lines.append('}')
    OUT.write_text('\n'.join(lines + sites_lines) + '\n')


if __name__ == '__main__':
    main()
