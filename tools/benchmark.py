"""Run four live Medium timing samples with a Godot 4.7.2 source checkout."""
import argparse
import csv
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import shutil
from statistics import mean, median
import subprocess
import sys
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
STOPS = {
    # Name, wave and start tick from the signed v1.3 capture windows.
    "Pass": ("Deadwater Pass", 8, 2526),
    "Cut": ("Limekiln Cut", 9, 2025),
    "Exchange": ("Salt Exchange", 10, 4275),
    "Works": ("Low Tide Works", 9, 3582),
}
SAMPLES = 120
HEADER = "stop,wave,tick,vehicles,frame_us,calls,primitives".split(",")
SIZE = [1280, 720]
PREFIX = "DUSTLINE_F3 "


def require(condition, message):
    if not condition:
        raise ValueError(message)


def executable(godot):
    path = godot or os.getenv("GODOT")
    if not path:
        for folder in (Path("/Applications"), Path.home() / "Applications"):
            if (folder / "Godot.app").is_dir():
                path = str(folder / "Godot.app")
                break
    path = path or shutil.which("godot") or shutil.which("godot4")
    require(path, "Install Godot 4.7.2 Standard or set GODOT to the executable")
    path = Path(path).expanduser()
    if path.suffix == ".app":
        path = path / "Contents/MacOS/Godot"
    result = shutil.which(str(path))
    require(result, f"Cannot run Godot at {path}")
    return str(Path(result).resolve())


def run(command):
    result = subprocess.run(command, cwd=ROOT, text=True, errors="replace",
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=1800)
    errors = [line for line in result.stdout.splitlines() if "ERROR:" in line]
    if errors or result.returncode:
        raise RuntimeError("\n".join(errors[:4]) or f"Godot exited with code {result.returncode}")
    return result.stdout


def device(output):
    entries = [json.loads(line[len(PREFIX):]) for line in output.splitlines() if line.startswith(PREFIX)]
    require(len(entries) == len(STOPS), "Expected four completed F3 windows")
    host = None
    for (key, (_, wave, tick)), entry in zip(STOPS.items(), entries):
        require(isinstance(entry, dict), "Malformed F3 receipt")
        receipt = tuple(entry.get(k) for k in ("stop", "wave", "start_tick", "samples"))
        require(receipt == (key, wave, tick, SAMPLES), f"Unexpected or missing window for {key}")
        info = {k: entry[k] for k in ("os", "cpu", "gpu", "renderer", "driver", "engine", "cap",
                                     "zoom", "preset", "adaptive", "window", "world")}
        require(host is None or host == info, "Renderer or settings changed during the run")
        host = info
    require(all(isinstance(host[k], str) and host[k].strip() for k in ("os", "gpu", "driver", "engine")),
            "Missing device information")
    require(host["engine"].startswith("4.7.2") and host["renderer"] == "gl_compatibility"
            and host["driver"].lower() != "dummy", "Expected Godot 4.7.2 on a live Compatibility display")
    require(host["window"] == host["world"] == SIZE, "Native resolution changed")
    require(host["preset"] == "Medium" and host["adaptive"] is False and host["zoom"] == 1.65
            and host["cap"] == 60, "Preset, zoom or frame cap changed")
    return host


def sample_rows(path):
    timings = {}
    with path.open(newline="", encoding="utf-8") as stream:
        reader = csv.reader(stream, strict=True)
        require(next(reader, None) == HEADER, "Missing or malformed Frames.csv header")
        for key, (_, wave, start) in STOPS.items():
            values = []
            peak = 0
            for n in range(1, SAMPLES + 1):
                row = next(reader, [])
                message = f"Incomplete or invalid {key} sample {n}"
                require(len(row) == len(HEADER) and row[0] == key, message)
                actual, tick, vehicles, elapsed, calls, primitives = map(int, row[1:])
                require(actual == wave and tick == start + 3 * n, message)
                require(vehicles >= 0 and min(elapsed, calls, primitives) > 0, message)
                peak = max(peak, vehicles)
                values.append(elapsed)
            require(peak, f"No traffic sampled at {key}")
            timings[key] = values
        require(next(reader, None) is None, "Extra rows after the fourth stop")
    return timings


def describe(times):
    ordered = sorted(times)
    require(len(ordered) == SAMPLES, "Short sample")
    return (median(ordered) / 1000, ordered[113] / 1000, max(ordered) / 1000, mean(ordered) / 1000,
            sum(us > 20000 for us in ordered), sum(30 * us > 1000000 for us in ordered),
            sum(us > 100000 for us in ordered))


def summary(host, timings):
    text = [
        "# Dustline · Medium frame times",
        "",
        f"{host['os']} · {host['cpu']} · {host['gpu']}",
        "",
        f"Godot {host['engine']} · {host['renderer']} / {host['driver']} · {host['cap']} FPS cap",
        "",
        "Window and world at 1280 × 720 · Play 165% · Medium · automatic reductions off",
        "",
        "Each stop contributes 120 F3 frame intervals. Each frame advances three simulation ticks.",
        "The staged orders share the original review windows. These results exclude loading and warm-up.",
        "",
        "| Stop | Wave | Median ms | p95 ms | Max ms | Mean ms | >20 ms | Stutters | >100 ms |",
        "|---|---:|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for key, (title, wave, _) in STOPS.items():
        med, p95, high, avg, slow, stutters, severe = describe(timings[key])
        text.append(f"| {title} | {wave} | {med:.2f} | {p95:.2f} | {high:.2f} | {avg:.2f} | "
                    f"{slow} | {stutters} | {severe} |")
    text += ["", "Stutters exceed two 60 Hz refresh intervals (33⅓ ms). Counts overlap.",
             "The 95th percentile uses nearest rank. Re-run on an idle machine to check an outlier.", ""]
    return "\n".join(text)


def benchmark(editor, destination):
    with TemporaryDirectory(prefix="dustline-") as temp:
        scratch = Path(temp).resolve()
        frames = scratch / "Frames.csv"
        # Keep the editor's log and raw console stream out of the shared report.
        # The harness also creates a fresh in-memory profile before entering the tree.
        def command(*args):
            return run([editor, "--path", str(ROOT), "--log-file", str(scratch / "godot.log"), *args])

        version = command("--headless", "--version")
        require(any(line.startswith("4.7.2.stable.") for line in version.splitlines()),
                "Use the Godot 4.7.2 Standard editor")
        print("Importing project assets…", flush=True)
        command("--headless", "--import")
        print("Sampling four stops. Leave Dustline in front until it closes.", flush=True)
        result = command("--audio-driver", "Dummy", "--resolution", "1280x720",
                         "-s", "test/angle_proof.gd", "--", "--measure", f"--csv={frames}")
        host = device(result)
        report = summary(host, sample_rows(frames))
        # No existing benchmark, release record or player file is used as output.
        folder = destination / datetime.now(timezone.utc).strftime("%Y%m%d-%H%M%S-%fZ")
        folder.mkdir(parents=True)
        shutil.copyfile(frames, folder / "Frames.csv")
        (folder / "Summary.md").write_text(report, encoding="utf-8")
        print(report)
        print(f"Saved {folder}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", help="Godot editor executable or macOS .app")
    parser.add_argument("--output", type=Path, default=ROOT / "exports" / "benchmarks",
                        help="parent directory for a new timestamped report")
    args = parser.parse_args()
    try:
        benchmark(executable(args.godot), args.output.expanduser())
    except (OSError, ValueError, KeyError, TypeError, RuntimeError, csv.Error, subprocess.TimeoutExpired) as exc:
        sys.exit(f"Benchmark incomplete — {exc}")
