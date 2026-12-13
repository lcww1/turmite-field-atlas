"""Test the specific backward extrapolation of the first certified two-lap trace."""

from check6 import Certificate, T0, A0, clock, area, cut
import sys, csv
from collections import deque
from pathlib import Path

proof = Certificate()
start = clock(-1)
predarea = area(-1)
prev = Path(sys.argv[1])
actual = csv.DictReader(prev.open())
# The prefix contains 16 earlier moves from the actual preceding north extension.
pre = [next(actual) for _ in range(16)]
assert int(pre[0]["t"]) == start - 16
assert [int(pre[0][k]) for k in ("x", "y", "d", "area")] == [4694, 8514, 0, 289648099]
time = start
last = {}
contradictions = {}
trail = deque(maxlen=10)
lastwindow = []
first = []
for i, (x, y, d, c, zone) in enumerate(proof.values):
    if zone:
        continue
    if time != start:
        predarea += proof.fresh[i + 1] - proof.fresh[i]
    p = [
        x + 2 if x < 0 else x - 2,
        y + 2 if y < cut(x) else y - 2,
        d,
        c,
        predarea,
        proof.fresh[i + 1] - proof.fresh[i],
    ]
    r = next(actual)
    assert int(r["t"]) == time
    q = [int(r[k]) for k in ("x", "y", "d", "read", "area", "fresh")]
    pair = [time] + p + q
    if len(first) < 5:
        first.append(pair)
    trail.append(pair)
    for k, fields in [
        ("position", 2),
        ("pose", 3),
        ("colour", 4),
        ("area", 5),
        ("arrival", 6),
    ]:
        if p[:fields] != q[:fields]:
            contradictions[k] = contradictions.get(k, 0) + 1
            last[k] = time
    if p != q:
        lastwindow = list(trail)
    elif len(lastwindow) and time - last["arrival"] <= 6:
        lastwindow.append(pair)
    time += 1
assert next(actual, None) is None and time == T0 + 1 and predarea == A0
print("First extrapolated clock", start, "actual preceding north extension", start - 16)
print("Disagreements by cumulative field", contradictions)
print("Last disagreement by cumulative field", last)
print("Subsequent matching samples through the base", T0 - last["arrival"])
with open("backward-control.csv", "w") as f:
    w = csv.writer(f, lineterminator="\n")
    w.writerow(
        ["t"]
        + [
            prefix + str(k)
            for prefix in ("extrapolated_", "observed_")
            for k in ("x", "y", "d", "read", "area", "fresh")
        ]
    )
    w.writerows(first + lastwindow)
