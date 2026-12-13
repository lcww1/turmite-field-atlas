"""Verify the portable evidence from the root of this study. Python 3.11+."""

from pathlib import Path
from fractions import Fraction
from decimal import Decimal, localcontext
import math, json, hashlib
import evaluate as ev
import positions
from statistics import fmean
from collections import Counter

if not __debug__:
    raise ValueError("Do not disable assertions")


def digest(z):
    return hashlib.sha256(
        (
            json.dumps(z, sort_keys=True, separators=(",", ":"), ensure_ascii=True)
            + "\n"
        ).encode()
    ).hexdigest()


def read_hashes(p):
    for row in Path(p).read_text().splitlines():
        val, n = row.split("  ", 1)
        assert hashlib.sha256(Path(n).read_bytes()).hexdigest() == val, n


def check_seeds():
    count = 0
    for p in sorted(Path("analysis/golly").rglob("matches.csv")):
        seed = json.loads((p.parent / "seed.json").read_text())
        checks = {int(k["offset"]): k for k in ev.load(p)}
        w = seed["rule"]
        x, y, d, i = seed["head"]
        assert i == 1
        top = seed["step"]
        assert top in [10**12, 2 * 10**12]
        key = next(
            a for a in ev.samples(Path("depth/records", w + ".samples")) if a[0] == top
        )
        assert key[4:7] == [x, y, d]
        board = {(u, v): c for u, v, c in seed["cells"]}
        for j in range(max(checks) + 1):
            if j in checks:
                row = checks[j]
                assert (
                    row["rule"] == w
                    and int(row["clock"]) == top + j
                    and (x, y, d)
                    == tuple(int(row[k]) for k in ("east", "north", "heading"))
                )
                c = sorted(
                    ([u, v, a] for (u, v), a in board.items() if a),
                    key=lambda q: (q[1], q[0]),
                )
                z = dict(
                    format=seed["format"],
                    rule=w,
                    step=top + j,
                    head=[x, y, d, 1],
                    cells=c,
                )
                assert digest(z) == row["sha256"]
                count += 1
            s = board.get((x, y), 0)
            board[x, y] = (s + 1) % len(w)
            d = (d + (-1 if w[s] == "L" else 1)) % 4
            x += (0, 1, 0, -1)[d]
            y += (1, 0, -1, 0)[d]
    assert count == 96
    print("Checked", count, "archived Golly hashes on the three remaining LLRLR starts")


def equal(a, b):
    if str(a) == str(b):
        return True
    try:
        return math.isclose(float(a), float(b), abs_tol=5e-11, rel_tol=1e-12)
    except (ValueError, TypeError):
        return False


def table(name, rows):
    saved = ev.load(Path("analysis/tables", name + ".csv"))
    assert len(rows) == len(saved)
    for x, y in zip(saved, rows):
        assert x.keys() == y.keys()
        for k in y:
            assert equal(x[k], y[k]), (name, k, x[k], y[k])


def check():
    if Path("SHA256SUMS").exists():
        read_hashes("SHA256SUMS")
    read_hashes("depth/freeze.sha256")
    F = ev.forecasts()
    joined = {
        s.split()[0]: list(map(int, s.split()[1:]))
        for s in Path("depth/join.txt").read_text().splitlines()
    }
    assert len(joined) == 92
    for q in F:
        w = q["rule"]
        assert joined[w][0] == int(q["A12"]) and joined[w][4] == 10**12 + 250000
        rows = ev.samples(Path("depth/records", w + ".samples"))
        assert all(
            a[0] < b[0]
            and 0 <= b[1] - a[1] <= b[0] - a[0]
            and a[7] >= b[7]
            and a[8] <= b[8]
            and a[9] >= b[9]
            and a[10] <= b[10]
            for a, b in zip(rows, rows[1:])
        )
        assert all(
            (q[4] + q[5] - q[0]) % 2 == 0 and (q[6] - q[0]) % 2 == 0 for q in rows
        )
        with localcontext() as ctx:
            ctx.prec = 42
            v = rows[64:73]
            x = [Decimal(a[0]).ln() for a in v]
            y = [Decimal(a[1]).ln() for a in v]
            b = (9 * sum(i * j for i, j in zip(x, y)) - sum(x) * sum(y)) / (
                9 * sum(i * i for i in x) - sum(x) ** 2
            )
            assert abs(b - Decimal(q["own"])) < Decimal("2e-12")
    check_seeds()
    for item in Path("analysis/late").glob("*.row"):
        positions.evidence(item.stem, item.parent)
    results, series, stops, exits = ev.ends(F)
    table("endpoint", results)
    table("samples", series)
    table("stops", stops)
    if exits:
        table("exits", exits)
    print("Stop counts", dict(Counter(z["status"] for z in stops)))
    groups = {
        "compact": [z for z in results if z["regime"] == "compact"],
        "direct": [z for z in results if z["status"] == "complete"],
    }
    if len(results) == 92:
        groups["all"] = results
    scores = []
    growth = []
    for name, records in groups.items():
        if not records:
            continue
        scores.extend(ev.scores(name, records))
        growth.extend(ev.growth(name, records))
    table("scores", scores)
    table("growth", growth)
    for s in scores:
        if s["unit"] != "word":
            continue
        errs = []
        for q in groups[s["cohort"]]:
            subset = [float(r["own"]) for r in F if r["orbit"] != q["orbit"]]
            slope = {
                "fixed": 2 / 3,
                "own": float(q["prior_decade"]),
                "pooled": sum(subset) / len(subset),
            }[s["method"]]
            errs.append(
                100
                * abs(1 - math.exp2(slope) * float(Fraction(q["old_area"], q["area"])))
            )
        assert abs(s["mean_abs_pct"] - fmean(errs)) < 1e-9
    print(
        "Verified the frozen forecasts, prior slopes, phase records and score tables."
    )


if __name__ == "__main__":
    check()
