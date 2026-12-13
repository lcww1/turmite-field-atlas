"""Portable audit of published observations. No network, Metal or simulator required."""

import csv
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path
from zipfile import ZipFile

from tabulate import get, need
from transfer import D

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"


def check_windows(src, roster, cutoff):
    # Reconstruct movement from CPU reads without using the C++ heading encoding.
    count = 0
    for row in roster:
        w = row["atlas"]
        with (src / (w + ".events")).open() as f:
            events = list(csv.reader(f))
        need([int(q[0]) for q in events] == list(range(2, len(events) + 2)), w)
        for i, q in enumerate(events):
            s, t, x, y, h, l, r, b, u, _sites = map(int, q[:10])
            if s < 21 or s % 2 == 0 or t <= cutoff:
                continue
            count += 1
            nxt = list(map(int, events[i + 1][:9])) if i + 1 < len(events) else None
            reached = False
            for j, c in enumerate(q[10], 1):
                h = (h + (1 if w[int(c)] == "R" else -1)) % 4
                x += D[h][0]
                y += D[h][1]
                l, r, b, u = min(l, x), max(r, x), min(b, y), max(u, y)
                if max(r - l, u - b) + 1 > s:
                    need(nxt == [s + 1, t + j, x, y, h, l, r, b, u], (w, s, "first expansion"))
                    reached = True
                    break
            need(reached or not nxt or nxt[1] > t + len(q[10]), (w, s, "missing expansion"))
    return count


def run():
    with tempfile.TemporaryDirectory() as tmp:
        target = Path(tmp)
        with ZipFile(DATA / "observations.zip") as z:
            z.extractall(tmp)
        (target / "data").mkdir()
        for name in ["roster.csv", "blank-gpu.csv"]:
            shutil.copy(DATA / name, target / "data" / name)

        def call(script, *args):
            subprocess.run(
                [sys.executable, ROOT / "code" / script, *args],
                cwd=target,
                check=True,
                stdout=subprocess.DEVNULL,
            )

        call("tabulate.py", "raw", "--recorded")
        (target / "plan").mkdir()
        call("long.py", "plan", "--select")
        need(
            (target / "plan/selection.csv").read_bytes()
            == (target / "long/selection.csv").read_bytes(),
            "rule selection or carry-forward value",
        )
        call("score_long.py", "long", "raw")
        call("fields.py", "raw", "long")
        for path in sorted(DATA.glob("*.csv")):
            need(path.read_bytes() == (target / "data" / path.name).read_bytes(), path.name)
        count = check_windows(target / "raw", get(DATA / "roster.csv"), 0)
        follow = check_windows(target / "long", get(DATA / "later.csv"), 10**10)
        need((count, follow) == (7016, 113), "arrival counts")
        print(
            f"{count} main and {follow} new first-passage windows checked against the recorded reads."
        )
    rules = [r for r in get(DATA / "rules.csv") if r["role"] == "comparison"]
    for col, total, words in [
        ("time_match", 102, 21),
        ("strict_turns", 2, 2),
        ("raw_and_two", 1, 1),
        ("family", 619, 39),
        ("family_two_writes", 277, 25),
    ]:
        values = [int(r[col]) for r in rules]
        need((sum(values), sum(v > 0 for v in values)) == (total, words), col)
    need(sum(int(r["family_longest_streak"]) >= 2 for r in rules) == 20, "consecutive")
    need(sum(int(r["family_longest_streak"]) >= 3 for r in rules) == 18, "three consecutive")
    fam = [r for r in get(DATA / "family.csv") if r["atlas"] != "LRRRRLLLL"]
    need(sum(int(r["family_raw"]) for r in fam) == 286, "family raw")
    need(all(int(r["second"]) == int(r["side"]) // 2 - 1 for r in fam), "down leg")
    need(all(r["family_raw"] == "1" for r in fam if r["two_write"] == "1"), "two writes and reads")
    need(sum(int(r["entry_shift"]) for r in fam if r["two_write"] == "1") == 274, "shift")
    links = [r for r in get(DATA / "fields.csv") if r["atlas"] != "LRRRRLLLL" and int(r["linked"])]
    for early, n, k in [(True, 211, 20), (False, 48, 5)]:
        sample = [r for r in links if (int(r["start"]) <= 10**10) == early]
        need(len(sample) == n and len({r["atlas"] for r in sample}) == k, "links")
    for d, total, hits in [(True, 48, 48), (False, 64, 0)]:
        subset = [r for r in get(DATA / "later.csv") if (r["inset"] != "4") == d]
        need(
            sum(int(r["complete"]) for r in subset) == total
            and sum(int(r["joint"]) for r in subset) == hits,
            "later",
        )
    print(
        "Reconstructed the comparison tables. Recorded Metal results, seven extensions and published counts agree."
    )
    print(
        "This checks logged observations. Rerun the simulators to regenerate the reads and write counts."
    )


if __name__ == "__main__":
    run()
