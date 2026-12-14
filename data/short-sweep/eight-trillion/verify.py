"""Portable checks of tables, cross-study joins, hashes, local dynamics and data products."""

from pathlib import Path
import sys, csv, hashlib, subprocess as sp, tempfile
from collections import Counter

base = Path(__file__).resolve().parent


def manifest():
    tracked = set()
    for row in (base / "SHA256SUMS").read_text().splitlines():
        digest, path = row.split("  ", 1)
        assert path not in tracked
        tracked.add(path)
        assert hashlib.sha256((base / path).read_bytes()).hexdigest() == digest, path
    print(len(tracked), "file digests confirmed", flush=True)


def run(where, *args):
    print("Checking", where, *args, flush=True)
    sp.run(args, cwd=base / where, check=True)


def py(where, script, *a):
    run(where, sys.executable, "-B", script, *a)


def table(p):
    with p.open() as f:
        return list(csv.DictReader(f))


def census(root):
    data = root / "derived"
    c = table(data / "census.csv")
    assert len(c) == len({r["rule"] for r in c}) == 115
    assert len({(r["length"], r["minority_gap"], r["K"]) for r in c}) == 115
    from math import log10

    for r in c:
        if r["label"] == "highway":
            assert int(r["measured_period"]) > 0
            continue
        v = int(r["side11"]) / int(r["side10"])
        assert abs(log10(v) - float(r["slope"])) < 1e-9
        assert r["label"] == ("slow" if v**5 < 10 else "growing")
    assert Counter(r["label"] for r in c) == dict(slow=61, growing=43, highway=11)
    assert Counter(r["label"] for r in c if r["in_138"] == "0") == dict(
        slow=29, growing=33, highway=7
    )
    for p, n, h, eligible in [(data, 17, 2, 51), (root / "replication", 4, 1, 22)]:
        foo = [r for r in table(p / "rules.csv") if r.get("control", "0") == "0"]
        assert len(foo) == n and sum(int(r["eligible"]) for r in foo) == eligible
        tests = [
            r
            for r in table(p / "later-tests.csv")
            if r.get("control", "0") == "0" and r["forecast_d"]
        ]
        assert (
            len(tests) == eligible
            and len({(r["rule"], r["side"]) for r in tests}) == eligible
        )
        for r in tests:
            assert (
                int(r["predicted"]) == 4 * (int(r["side"]) - int(r["forecast_d"])) - 2
            )
        assert sum(int(r["hit"]) for r in tests) == h
    print(
        "All census labels, selection counts and both forecast denominators agree.",
        flush=True,
    )


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    manifest()
    py("theory", "check.py")
    py("highway", "verify.py")
    py("competitor", "verify.py")
    py("entry", "src/verify.py")
    py("entry", "long-period/verify.py")
    py(".", "joins.py")
    py("census", "verify.py")
    census(base / "census")
    for p in ("twelve", "sixteen"):
        py(p, "check_tables.py", "../squares")
    with tempfile.TemporaryDirectory() as folder:
        run("squares", "bash", "rebuild.sh", str(Path(folder) / "scratch"), "quick")
    py("depth", "analysis/src/review.py")
    py(".", "score_check.py")
    py("depth", "analysis/reserve/forecasts.py")
    manifest()
    print(
        "All portable checks passed. Lean builds and full long-run replication are separate."
    )
