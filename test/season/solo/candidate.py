"""Recalculate candidate ledgers from the checked-in receipts. Run from the repo root."""
import csv
import gzip
import json
from pathlib import Path
import book_report as stats

ROOT = Path("review/pass/2.0.1")
SITES, NAMES = stats.SITES, stats.TITLES
PLAYERS = ("good", "weak", "a", "b")


def read_shifts(root):
    index = {}
    for filename in ("Pressure/Shifts.jsonl.gz", "LastEight.jsonl.gz"):
        for row in stats.raw(root / filename):
            key = row["site"], row.get("player", row.get("order")), row.get("speed", 1)
            assert key not in index
            assert len(row["pressure"]) == len(row["rows"]) > 0
            assert row["stars"] == sum(row["rows"][-1][0] >= x for x in (1, 12, 18))
            index[key] = row
    assert len(index) == 128
    for site in SITES[8:]:
        for pilot in PLAYERS + ("spam", "mortar"):
            assert index[site, pilot, 1]["rows"] == index[site, pilot, 2]["rows"]
    return index


def finish(run):
    if run["phase"] == "won":
        return f'{run["rows"][-1][0]} · {run["stars"]}★'
    return f'Lost W{len(run["rows"])}'


def interval(p):
    return sum(60 <= x["reach"] <= 80 for x in p["pressure"])


def jobs(run):
    return {v[0] for v in run["work"]["stages"].values()}


def describe(line):
    crew, _, rank = line.partition(" ")
    return stats.LABEL[crew] + " " + rank.replace("Q", "L").replace("E", "R")


def pressure():
    old = read_shifts(stats.BASE)
    new = read_shifts(ROOT)
    msg = ["# Campaign comparison", "",
           "GOOD, WEAK, A and B use the same pilots and purchase priorities as the 2.0.0 release. "
           "The optional suggestions in Crew order have their own trial receipts. "
           "The numbers below are reserve left and stars, or the wave of defeat. Changes run from 2.0.0 to the candidate.", "",
           "Each stop links to four wave ledgers. Pressure means the furthest vehicle reached 60–80% of the route. "
           "Quiet time counts traffic ticks without a legal target. Times are at 1× and exclude menus, building and pauses.", "",
           "| Stop | GOOD | WEAK | A | B | GOOD minutes | In band | Quiet | Scrap |",
           "|---|---:|---:|---:|---:|---:|---:|---:|---:|"]
    changed = []
    with (ROOT / "Pressure/Waves.csv").open("w", newline="") as out:
        csvout = csv.writer(out, lineterminator="\n")
        csvout.writerow("site order wave name reach_percent closest_m leaks reserve_loss reserve scrap quiet_s traffic_s choices".split())
        for i, site in enumerate(SITES):
            filename = f"{i+1:02}-{site}.md"
            title = f"{i+1:02} · {NAMES[i]}"
            book = [f"# {title}", "", "[All stops](../Pressure.md) · [All waves](Waves.csv)", "",
                    "Reach is the lead vehicle's progress. Closest is metres left to the gate. "
                    "Loss is reserve taken, including any ram. Prices in parentheses are scrap. "
                    "The opening post is already on the road at the start of the purchase log.", ""]
            summary = [f"[{title}](Pressure/{filename})"]
            for pilot in PLAYERS:
                r = new[site, pilot, 1]
                b = old[site, pilot, 1]
                assert pilot == "weak" or r["phase"] == "won"
                if r["rows"] != b["rows"]:
                    changed.append(f"{NAMES[i]} {pilot.upper()}")
                summary.append(("" if finish(b) == finish(r) else finish(b) + " → ") + finish(r))
                book.extend([f"## {pilot.upper()} · {finish(r)}", "",
                             "| Wave | Reach | Closest | Leaks | Loss | Left | Scrap | Quiet | Orders |",
                             "|---|---:|---:|---:|---:|---:|---:|---:|---|"])
                previous = 20
                for wave, (cols, p) in enumerate(zip(r["rows"], r["pressure"]), 1):
                    reserve, scrap, _, _, leaks, ticks = cols
                    lost, previous = previous - reserve, reserve
                    assert 0 <= lost <= 6
                    buys = ", ".join(f"{describe(job)} ({receipt[-1]})" for job, receipt in
                                     zip(p["purchases"], p["receipts"], strict=True))
                    count = sum(leaks.values())
                    quiet = p["idle"] / 10
                    book.append(f'| {wave} · {p["name"]} | {p["reach"]:.1f}% | {p["left"]:.1f} | {count} | '
                                f'{lost} | {reserve} | {scrap} | {quiet:.1f}s | {buys or "—"} |')
                    csvout.writerow([site, pilot, wave, p["name"], p["reach"], p["left"], count, lost,
                                     reserve, scrap, quiet, ticks / 10, buys])
                book.append("")
            (ROOT / "Pressure" / filename).write_text("\n".join(book))
            g = new[site, "good", 1]
            idle = sum(x["idle"] for x in g["pressure"]) / sum(x[5] for x in g["rows"])
            summary.extend([f'{g["seconds"]/60:.1f}', f'{interval(g)}/{len(g["rows"])}',
                            f'{idle:.1%}', str(g["rows"][-1][1])])
            msg.append("| " + " | ".join(summary) + " |")
    msg.extend(["", "**Wave receipts that changed**", "", ", ".join(changed) + ".",
                "", "The other reference orders had identical per-wave closing reserve, scrap, post counts, leaks and traffic ticks. "
                "All 48 upper-line 2× repetitions matched their 1× closing rows, including the two one-crew controls per stop.",
                "", "[01–08 receipts](Pressure/Shifts.jsonl.gz) · [09–16 receipts](LastEight.jsonl.gz) · [All waves](Pressure/Waves.csv)"])
    (ROOT / "Pressure.md").write_text("\n".join(msg) + "\n")
    return new


def controls(runs):
    base = stats.check(stats.raw(stats.DATA / "Solo.jsonl.gz"))
    trial = stats.check(stats.raw(ROOT / "Solo.jsonl.gz"))
    assert set(base) == set(trial)
    msg = ["# Crew controls", "",
           "A pick counts an installed post at the end of the shift. These are appearances in fixed scripts, not player preferences. "
           "Solo tests try both branches across all issued stops, plus replay hires and eight mixed Ratchet runs on the first half. "
           "Debut rules apply in the first-visit column. Every script pays ordinary prices.", "",
           "| Crew | Fixed wins with crew | 09–16 | Solo wins before | Solo wins now | First visit now |",
           "|---|---:|---:|---:|---:|---:|"]
    for job, debut in stats.ISSUE.items():
        active = [k for k in trial if k[1] == job]
        legal = [k for k in active if SITES.index(k[0]) >= debut]
        count = lambda results, keys: sum(results[k]["phase"] == "won" for k in keys)
        def picked(start):
            return sum(job in jobs(runs[site,p,1]) for site in SITES[start:] for p in ("good","a","b"))
        late = max(8, debut)
        msg.append(f"| {stats.LABEL[job]} | {picked(debut)}/{(16-debut)*3} | {picked(late)}/{(16-late)*3} | "
                   f"{count(base,active)}/{len(active)} | {count(trial,active)}/{len(active)} | "
                   f"{count(trial,legal)}/{len(legal)} |")
    msg += ["", "## Changes in solo outcomes", ""]
    differences = 0
    for key, r in trial.items():
        def value(x):
            return f'{x["water"]} left' if x["water"] else f'lost W{x["wave"]}'
        if value(base[key]) != value(r):
            differences += 1
            msg.append(f'- {NAMES[SITES.index(key[0])]} · {stats.LABEL[key[1]]} {key[2]} · {value(base[key])} → {value(r)}')
    msg.extend(["", f"{differences} of {len(trial)} orders changed final reserve or defeat wave. "
                "A single paid build on a fixed set of plots cannot rule out a stronger strategy elsewhere.",
                "", "[Full solo records](Solo.jsonl.gz) · [Original controls](../2.0.0/Roster.md)"])
    (ROOT / "Controls.md").write_text("\n".join(msg) + "\n")


if __name__ == "__main__":
    controls(pressure())
