"""Synthetic checks. No editor, display, player profile or real timing runs."""
import contextlib
import io
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

import benchmark as bench


def fixture():
    records = []
    rows = [",".join(bench.HEADER)]
    for key, (_, wave, tick) in bench.STOPS.items():
        records.append(bench.PREFIX + json.dumps({
            "stop": key, "wave": wave, "start_tick": tick, "samples": 120,
            "cpu": "Example processor", "gpu": "Example GPU", "os": "macOS",
            "engine": "4.7.2-stable (official)", "renderer": "gl_compatibility", "driver": "opengl3",
            "window": [1280, 720], "world": [1280, 720], "cap": 60, "zoom": 1.65,
            "preset": "Medium", "adaptive": False,
        }))
        rows.extend(f"{key},{wave},{tick+n*3},21,{1000*n},300,800" for n in range(1, 121))
    return records, rows


class Verification(unittest.TestCase):
    def test_full_run(self):
        records, rows = fixture()

        def response(args):
            self.assertIn("--log-file", args)
            if "--version" in args:
                return "4.7.2.stable.official.fixture"
            if "--import" in args:
                return ""
            self.assertNotIn("--headless", args)
            self.assertIn("--measure", args)
            csv = Path(args[-1].split("=", 1)[1])
            self.assertFalse(csv.exists())
            csv.write_text("\n".join(rows))
            return "\n".join(records)

        with TemporaryDirectory() as temp, patch.object(bench, "run", response):
            with contextlib.redirect_stdout(io.StringIO()):
                bench.benchmark("Godot", Path(temp))
            folder, = Path(temp).iterdir()
            text = (folder / "Summary.md").read_text(encoding="utf-8")
            for stop, _, _ in bench.STOPS.values():
                self.assertIn(stop, text)
            self.assertEqual(text.count("| 60.50 | 114.00 | 120.00 | 60.50 | 100 | 87 | 20 |"), 4)
            self.assertEqual((folder / "Frames.csv").read_text().splitlines(), rows)

    def test_reject_missing_or_wrong_receipt(self):
        records, _ = fixture()
        bad_runs = [records[:-1], records[1:], records + records[:1],
                    records[:2] + records[1:2] + records[-1:]]
        for old, new in (("1280", "640"), ("Medium", "Low"), ("1.65", "1.58"),
                         ("opengl3", "dummy"), ("false", "true"), ("2526", "2527")):
            bad_runs.append([r.replace(old, new) for r in records])
        for run in bad_runs:
            with self.assertRaises(ValueError):
                bench.device("\n".join(run))

    def test_reject_bad_samples(self):
        _, rows = fixture()
        with TemporaryDirectory() as temp:
            path = Path(temp) / "Frames.csv"
            for invalid in (rows[:-120], rows[120:], rows[:-1], rows + rows[-1:],
                            rows[:1] + rows[121:241] + rows[121:], [*rows[:1], rows[2], *rows[2:]]):
                path.write_text("\n".join(invalid))
                with self.assertRaises(ValueError):
                    bench.sample_rows(path)
            for column in (1, 2, 4, 5, 6):
                first = rows[1].split(",")
                first[column] = "0"
                path.write_text("\n".join([rows[0], ",".join(first)] + rows[2:]))
                with self.assertRaises(ValueError):
                    bench.sample_rows(path)

    def test_reported_script_error_even_on_exit_zero(self):
        with patch("benchmark.subprocess.run") as run:
            run.return_value.returncode = 0
            run.return_value.stdout = "SCRIPT ERROR: fixture"
            with self.assertRaises(RuntimeError):
                bench.run(["Godot"])


if __name__ == "__main__":
    unittest.main()
