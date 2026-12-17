"""Audit every sampled High frame against old stops from the same Mac job.

Run from the project root with python3 tools/highwatch/budget.py FILE.json.gz
where FILE is a review pack's High.json.gz. No network or Godot needed.
"""
import gzip
import json
import statistics
import sys
from pathlib import Path

UPPER = ["siphon", "draw", "registry", "ferry"]
RETURN = ["beds", "gallery", "zero", "taps"]
STOCK = "deadwater limekiln salt coast canal mill dock thaw".split()
SETTINGS = dict(platform="macOS", arch="arm64", goal=[1920,1080], window=[1920,1080],
                world=[1920,1080], preset=2, auto=False, msaa=2, shadows=True,
                cap=0, vsync=0, pitch=35, zoom=1.65, renderer="gl_compatibility")


def metrics(scene):
    info = scene["host"]
    for key, value in SETTINGS.items():
        if info[key] != value:
            raise ValueError(f"Wrong High setting {key} in {scene['stop']}")
    frames = scene["samples"]
    times = [row[0] for row in frames]
    if (not scene["valid"] or len(times) != scene["frames"] or min(times)<=0 or
            sum(min(150000, x) for x in times)<8000000):
        raise ValueError("Incomplete frame series")
    med = statistics.median(times)
    calls, prims = [max(row[i] for row in frames) for i in (5,6)]
    if (calls, prims, max(times)) != (scene["peak_calls"],scene["peak_prims"],round(scene["worst_ms"]*1000)):
        raise ValueError("Counter and receipt disagree")
    return calls, prims, med/1000, max(times)/1000, max(times)/med


def rows(batch):
    HERE = RETURN if set(batch) == set(RETURN) else UPPER
    if set(batch) != set(HERE):
        raise ValueError("Missing a candidate job")
    for site in HERE:
        receipt=batch[site]
        scenes=receipt["scenes"]
        controls=set(scenes)-{site}
        if len(controls)<2 or not controls.issubset(STOCK):
            raise ValueError(f"Missing same-host controls for {site}")
        host=set()
        for key, windows in scenes.items():
            waves=windows[0]["host"]["waves"]
            if [c["wave"] for c in windows] != [(waves+1)//2,waves]:
                raise ValueError("Expected midpoint and finale")
            for window in windows:
                if window["stop"]!=key:
                    raise ValueError("Wrong stop")
                host.add(tuple(window["host"][k] for k in ("cpu","gpu","godot","driver","os")))
        if len(host)!=1:
            raise ValueError("Host changed within pair")
        bound=[metrics(r) for key in controls for r in scenes[key]]
        cap, faces = max(r[0] for r in bound), max(r[1] for r in bound)
        for r in scenes[site]:
            calls, prims, med, spike, ratio=metrics(r)
            yield site, r["wave"], cap, faces, calls, prims, med, spike, ratio, calls<=cap and prims<=faces and ratio<=3


if __name__=="__main__":
    runs=json.loads(gzip.decompress(Path(sys.argv[1]).read_bytes()))
    failed=False
    for row in rows(runs[sys.argv[2] if len(sys.argv)>2 else "admission"]):
        print(*[round(x,3) if isinstance(x,float) else x for x in row])
        failed|=not row[-1]
    sys.exit(int(failed))
