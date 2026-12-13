"""Check a common finite entrance for any continuation of each forced prefix."""

from collections import Counter
from pathlib import Path
import csv
import json
import sys

root = Path(__file__).resolve().parents[1]


def rows(f):
    with f.open() as v:
        return list(csv.DictReader(v))


def check(path):
    w = path.stem
    trace = rows(path)
    x0, y0, h0 = (int(trace[0][t]) for t in ("x", "y", "incoming_heading"))
    last = trace[-1]
    d = (int(last["incoming_heading"]) + (1 if w[int(last["read"])] == "R" else -1)) % 4
    dx = int(last["x"]) - x0 + (0, 1, 0, -1)[d]
    dy = int(last["y"]) - y0 + (1, 0, -1, 0)[d]
    assert dx != 0 and dy != 0

    def shift(pos, k):
        return pos[0] + k * dx, pos[1] + k * dy

    departures = Counter((int(s["x"]) - x0, int(s["y"]) - y0) for s in trace)
    span = (max(x for x, y in departures) - min(x for x, y in departures)) // abs(dx)
    # Indices too far apart in x cannot overlap, so all dependencies fit in this strip.
    future = {shift(p, k) for p in departures for k in range(span + 1)}
    before = Counter()
    for p, v in departures.items():
        for k in range(1, span + 1):
            z = shift(p, -k)
            if z in future:
                before[z] += v
    after = before.copy()
    pos = (0, 0)
    heading = h0
    turns = "".join(w[int(r["read"])] for r in trace)
    assert turns not in (turns + turns)[1:-1]
    indices = []
    for r in trace:
        assert (pos[0] + x0, pos[1] + y0, heading) == tuple(
            int(r[t]) for t in ("x", "y", "incoming_heading")
        )
        i = after[pos]
        indices.append(i)
        assert i % len(w) == int(r["read"])
        after[pos] += 1
        heading = (heading + (1 if w[i % len(w)] == "R" else -1)) % 4
        pos = pos[0] + (0, 1, 0, -1)[heading], pos[1] + (1, 0, -1, 0)[heading]
    assert pos == (dx, dy) and heading == h0
    # For k>span, z and z+D are beyond the support of both finite counters.
    assert all(after[shift(z, 1)] == before[z] for z in future)
    H = max(indices) + 1
    assert set(indices) == set(range(H))
    prefix = "".join(w[i % len(w)] for i in range(H))
    assert all(0 < i < H for i in before.values())
    assert H == max(
        sum(departures[shift(p, k)] for k in range(-span, span + 1)) for p in departures
    )
    return dict(
        short=w,
        period=len(trace),
        prefix=prefix,
        H=H,
        heading=h0,
        dx=dx,
        dy=dy,
        seed_size=len(before),
        cells=[[x, y, v] for (x, y), v in sorted(before.items())],
        read_indices=indices,
    )


sources = sorted(root.glob("**/periods/*.csv"))
out = [check(p) for p in sources]
for a, p in zip(out, sources):
    h = a["H"]
    prefix = a["prefix"]
    a["primitive_lengths"] = [
        i
        for i in range(1, h + 1)
        if (prefix[:i] * h)[:h] == prefix and prefix[:i] not in (prefix[:i] * 2)[1:-1]
    ]
    print(
        a["short"],
        a["period"],
        a["dx"],
        a["dy"],
        h,
        a["seed_size"],
        a["primitive_lengths"],
    )
    file = p.parent.parent / "data" / "overview.csv"
    if file.exists():
        q = next(r for r in rows(file) if r["rule"] == a["short"])
        assert (
            q["prefix"] == prefix
            and int(q["H"]) == h
            and int(q["period"]) == a["period"]
        )
target = root / "entrances.json"
if "--write" in sys.argv:
    target.write_text(json.dumps(out, indent=2) + "\n")
else:
    assert out == json.loads(target.read_text())
