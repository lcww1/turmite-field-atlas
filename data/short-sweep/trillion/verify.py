"""Verify the portable results. Full blank replays are documented separately."""

import csv
import hashlib
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def verify(test, label):
    if not test:
        raise ValueError(label)


def read(name):
    with (ROOT / name).open() as f:
        return list(csv.DictReader(f))


def run(*args):
    subprocess.run([sys.executable, "-B", *args], cwd=ROOT, check=True)


def trace(folder, word, p, dx, dy):
    cells = {}
    rows = read(folder + "/" + word + ".csv")
    verify(len(rows) == p, word)
    first = rows[0]
    headings = []
    for i, row in enumerate(rows):
        phase, x, y, d, c = map(int, row.values())
        verify(phase == i and 0 <= c < len(word) and 0 <= d < 4, word)
        verify(cells.get((x, y), c) == c, word + " repeated read")
        cells[x, y] = (c + 1) % len(word)
        headings.append(d)
        heading = (d + (1 if word[c] == "R" else -1)) % 4
        following = rows[i + 1] if i + 1 < p else first
        east, north = (0, 0) if i + 1 < p else (dx, dy)
        verify(
            (x + (0, 1, 0, -1)[heading], y + (1, 0, -1, 0)[heading], heading)
            == (int(following["x"]) + east, int(following["y"]) + north,
                int(following["incoming_heading"])),
            word + " edge " + str(i),
        )
    for q in range(1, p):
        if not p % q:
            verify(headings[:q] * (p // q) != headings, word + " period")


def main():
    for line in (ROOT / "SHA256SUMS").read_text().splitlines():
        digest, path = line.split("  ", 1)
        verify(hashlib.sha256((ROOT / path).read_bytes()).hexdigest() == digest, path)
    reports = read("highways/verified.csv")
    targets = {r["word"]: r for r in read("highways/targets.csv")}
    checks = {r["word"]: r for r in read("second/independent.csv")}
    verify(len(reports) == 24 and sum(r["role"] == "report" for r in reports) == 22, "reports")
    verify(set(targets) == set(checks) == {r["word"] for r in reports} and len(targets) == 24, "coverage")
    for item in reports:
        w = item["word"]
        expected = targets[w]
        verify(all(item[k] == expected[k] for k in ("role", "period", "east", "north")), w)
        verify(item["path"] == expected["path_hint"] and item["comparison"] == "match", w)
        verify(checks[w]["verdict"] == "pass" and checks[w]["period"] == item["period"], w)
        trace("highways/traces", w, int(item["period"]), int(item["east"]), int(item["north"]))
    for item in read("late/highways.csv"):
        trace("late", item["rule"], int(item["period"]), int(item["east"]), int(item["north"]))
    run("depth/verify_estimates.py")
    with tempfile.TemporaryDirectory() as tmp:
        run("late/analysis.py", tmp)
        for name in ("highways.csv", "comparison.csv", "sensitivity.csv", "last-decade.csv"):
            actual = list(csv.reader((Path(tmp) / name).read_text().splitlines()))
            expected = list(csv.reader((ROOT / "late" / name).read_text().splitlines()))
            verify(len(actual) == len(expected), name)
            for a, b in zip(actual, expected, strict=True):
                for x, y in zip(a, b, strict=True):
                    if x != y:
                        verify(abs(float(x) - float(y)) < 2e-12, name)
    run("square/check.py", "square/rim.bin.gz")
    print("Checked 22 reports, two controls, three later exits, 95 walks and the square certificate.")


if __name__ == "__main__":
    main()
