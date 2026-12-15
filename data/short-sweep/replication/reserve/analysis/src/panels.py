"""Post hoc sensitivity to the representative phase, conditional on compact survival.
Count all one-per-cycle panels by combining two partial lists. No random sample."""

import csv
import io
import math
import sys
from collections import defaultdict
from fractions import Fraction as F
from pathlib import Path

import numpy as np

root = Path("analysis")
scale = 10**17


def read(p):
    with open(p, newline="") as f:
        return list(csv.DictReader(f))


def save(file, rows, create):
    buf = io.StringIO()
    out = csv.DictWriter(buf, fieldnames=rows[0], lineterminator="\n")
    out.writeheader()
    out.writerows(rows)
    p = root / "explore" / file
    if create:
        with p.open("x") as f:
            f.write(buf.getvalue())
    else:
        assert p.read_text() == buf.getvalue()


def add(t, where, source):
    pred = {v["rule"]: v for v in read(where / "predictions.csv")}
    start = {
        v["rule"]
        for v in read(source)
        if v["horizon"] == "4" and v["regime"] == "compact"
    }
    for r in read(source):
        w, c = r["rule"], r["orbit"]
        if w not in start or r["horizon"] != "8" or r["regime"] != "compact":
            continue
        n = int(r["area"])
        # Use the decimal forecasts exactly as recorded, including their rounding.
        gap = (
            100
            * (abs(F(pred[w]["pooled_8T"]) - n) - abs(F(pred[w]["fixed_8T"]) - n))
            / n
        )
        assert (
            abs(
                float(gap)
                - (abs(float(r["error_pooled"])) - abs(float(r["error_fixed"])))
            )
            < 1e-9
        )
        assert w not in t[c]
        t[c][w] = gap


class Half:
    def __init__(self):
        self.terms = []
        self.sums = np.array([0], dtype=np.int64)

    def extend(self, terms):
        self.terms.append(terms)
        v = np.array([round(x * scale) for x in terms], dtype=np.int64)
        self.sums = (self.sums[:, None] + v).ravel()

    def sort(self):
        self.order = self.sums.argsort()
        self.sums = self.sums[self.order]

    def exact(self, i):
        idx = int(self.order[i])
        v = F(0)
        for ts in reversed(self.terms):
            idx, rem = divmod(idx, len(ts))
            v += ts[rem]
        assert idx == 0
        return v


def count(a, b, target):
    """Classify all sums strictly above, equal to or strictly below target."""
    # Rounding a sum of q terms and one threshold costs at most (q+1)/2
    # scaled units. Recompute every potentially ambiguous pair as a rational.
    bound = (len(a.terms) + len(b.terms) + 2) // 2
    k = round(target * scale) - a.sums
    l = np.searchsorted(b.sums, k - bound)
    r = np.searchsorted(b.sums, k + bound, side="right")
    below = int(l.sum())
    above = len(a.sums) * len(b.sums) - int(r.sum())
    tied = 0
    for i in np.flatnonzero(l < r):
        x = a.exact(i)
        for j in range(l[i], r[i]):
            comparison = x + b.exact(j) - target
            below += int(comparison < 0)
            above += int(comparison > 0)
            tied += int(comparison == 0)
    assert below + tied + above == len(a.sums) * len(b.sums)
    return below, tied, above


def control():
    import itertools

    groups = [[F(1, 10**19), F(-1, 10**20), F(0)], [F(1, 3), F(1, 2)], [F(-1, 3), F(0)]]
    truth = [sum(z) for z in itertools.product(*groups)]
    a, b = Half(), Half()
    a.extend(groups[0])
    b.extend(groups[1])
    b.extend(groups[2])
    a.sort()
    b.sort()
    for val in truth:
        assert count(a, b, val) == (
            sum(x < val for x in truth),
            truth.count(val),
            sum(x > val for x in truth),
        )


def run(create):
    control()
    ref, res = defaultdict(dict), defaultdict(dict)
    add(ref, root / "primary", root / "primary/endpoint.csv")
    add(res, Path("freeze"), root / "tables/endpoint.csv")
    assert len(ref) == 22 and len(res) == 21 and sum(map(len, res.values())) == 67
    assert set(ref) - set(res) == {"LLLLRRLR"}
    q = len(res)
    original = F()
    expectation = F()
    groups = []
    rows = []
    for c in sorted(res):
        ((w, first),) = ref[c].items()
        assert w not in res[c]
        v = [first] + list(res[c].values())
        groups.append(v)
        original += first
        expectation += sum(v) / len(v)
        rows.append(
            {
                "cycle": c,
                "original": w,
                "phases": len(v),
                "original_gap": f"{float(first):.12g}",
                "minimum": f"{float(min(v)):.12g}",
                "maximum": f"{float(max(v)):.12g}",
                "mean": f"{float(sum(v) / len(v)):.12g}",
                "positive": sum(x > 0 for x in v),
                "negative": sum(x < 0 for x in v),
            }
        )
    check = next(r for r in read(root / "tables/panels.csv") if r["horizon"] == "8")
    assert abs(float(original / q) - float(check["original_on_shared"])) < 1e-9
    assert (
        abs(float(expectation / q) - float(check["combined_all_phases_shared"])) < 1e-9
    )
    margin = F(3, 100) * q
    # Thus a mean above 0.03 still has positive sum after dropping any term.
    # This bound also controls int64 overflow here and in the search queries.
    assert max(abs(x) for v in groups for x in v) < margin
    assert q * 3 * scale * margin < 2**63
    a, b = Half(), Half()
    for group in sorted(groups, key=len, reverse=True):
        (a if len(a.sums) <= len(b.sums) else b).extend(group)
    a.sort()
    b.sort()
    total = math.prod(len(v) for v in groups)
    assert total == len(a.sums) * len(b.sums)
    print(
        "Panels",
        total,
        "expected gap",
        float(expectation / q),
        "range",
        float(sum(map(min, groups)) / q),
        float(sum(map(max, groups)) / q),
    )
    results = []
    for name, x in [
        ("zero", F()),
        ("strong", margin),
        ("original_shared", original),
        ("reverse_margin", -margin),
    ]:
        below, tied, above = count(a, b, x)
        rec = {
            "target": name,
            "gap": f"{float(x / q):.12g}",
            "total": total,
            "below": below,
            "tied": tied,
            "above": above,
        }
        if name == "original_shared":
            assert tied > 0
        print(rec, "fraction above", above / total)
        results.append(rec)
    save("panel_members.csv", rows, create)
    save("panel_count.csv", results, create)


if __name__ == "__main__":
    assert __debug__ and len(sys.argv) == 2 and sys.argv[1] in ("--write", "--check")
    run(sys.argv[1] == "--write")
