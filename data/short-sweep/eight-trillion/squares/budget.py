"""Finite budget stops in the secondary clockwise series. No asymptotic labels here."""

from pathlib import Path
import sys, subprocess
from certify import cyclic
from catalogue import put, rows, data, open_cases

if not __debug__:
    raise RuntimeError("assertions required")


def emit(raw, checkpoints, target):
    records = []
    for line in raw:
        n, p, status, t, a, x, y, d, l, r, b, u, rights = map(int, line.split(","))
        assert n in open_cases() and p == 1 and status == 1
        records.append([n, n - 2, cyclic(n, 2), rights, t, a, x, y, d, l, r, b, u])
    records.sort()
    put(
        target,
        "budget.csv",
        "n K word rights t visited x y d west east south north",
        records,
    )
    groups = []
    for line in checkpoints:
        n, p, rights, t, a, l, r, b, u, x, y, d = map(int, line.split(","))
        assert n == 23 and p == 1
        groups.append((rights, t, a, x, y, d, l, r, b, u))
    put(target, "n23.csv", "rights t visited x y d west east south north", groups)


def verify():
    stops = rows(data / "budget.csv")
    assert {int(q["n"]) for q in stops} == open_cases()
    seq = rows(data / "n23.csv")
    previous = None
    for i, q in enumerate(seq, 1):
        assert int(q["rights"]) == 10**9 * i
        if previous:
            assert int(q["t"]) > int(previous["t"])
            assert all(
                int(q[c]) >= int(previous[c]) for c in ["visited", "east", "north"]
            )
            assert all(int(q[c]) <= int(previous[c]) for c in ["west", "south"])
        previous = q
    assert len(seq) == 180
    for item in stops:
        n = int(item["n"])
        assert item["word"] == cyclic(n, 2) and int(item["K"]) == n - 2
        if n == 23:
            assert all(item[key] == seq[-1][key] for key in seq[-1])
        else:
            assert int(item["rights"]) == 12_000_000_000
    for t in [10**12, 2 * 10**12]:
        pre = max((r for r in seq if int(r["t"]) <= t), key=lambda r: int(r["t"]))
        post = min((r for r in seq if int(r["t"]) >= t), key=lambda r: int(r["t"]))
        for field in ["visited", "east", "north", "west", "south"]:
            assert pre[field] == post[field]
        print(
            "n=23 at",
            t,
            "visited",
            pre["visited"],
            "by bracketing samples",
            pre["t"],
            post["t"],
        )


def rerun(folder):
    out = []
    checkpoints = []
    for row in rows(data / "budget.csv"):
        rec = subprocess.run(
            [folder / "jump", row["n"], "1", "128", row["rights"], "-"],
            text=True,
            capture_output=True,
            check=True,
        )
        out.append(rec.stdout.strip())
        if row["n"] == "23":
            checkpoints = rec.stderr.splitlines()
    emit(out, checkpoints, folder)
    for name in ["budget.csv", "n23.csv"]:
        assert (folder / name).read_bytes() == (data / name).read_bytes()
    print("Full open-case replays agree")


if __name__ == "__main__":
    verify()
    if len(sys.argv) > 1:
        rerun(Path(sys.argv[1]))
