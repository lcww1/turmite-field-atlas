"""Two walks starting at one natural checkpoint. Python 3.9+, no dependencies."""

import json
from pathlib import Path

if not __debug__:
    raise SystemExit("Run without -O")
data = json.loads(Path(__file__).with_name("cases.json").read_text())
(case,) = [r for r in data if r["label"] == "27T extra 177"]
field = {
    (i - 55, j - 76): int(v)
    for j, row in enumerate(case["grid"])
    for i, v in enumerate(row)
}
home = (0, 0, 0)
A, B = (6, 14), (5, 14)
P, Q = (7, 14, 1), (5, 14, 1)
site = (3, 12)
directions = [(0, 1), (1, 0), (0, -1), (-1, 0)]


def step(p, d):
    x, y, h = p
    v = d[x, y]
    d[x, y] = (v + 1) % 10
    h = (h + (-1 if 1 <= v <= 4 else 1)) % 4
    dx, dy = directions[h]
    return (x + dx, y + dy, h)


def play(d, at):
    p = home
    used = trips = 0
    while at < case["finish"]:
        used |= int(p == P) + 2 * int(p == Q)
        p = step(p, d)
        at += 1
        if p == home:
            trips += 1
            if used in (1, 2):
                assert d[A] != d[B]
                return at, trips, "PQ"[used - 1]
            assert d[A] == d[B]
            used = 0
    raise AssertionError("No split")


start = case["first_home"]
p = home
for t in range(case["start"], start):
    p = step(p, field)
assert p == home and field[site] == 5
variant = field.copy()
variant[site] = 9
assert all(
    (v % 2, "RLLLLRRRRR"[v]) == (variant[c] % 2, "RLLLLRRRRR"[variant[c]])
    for c, v in field.items()
)
original, altered = field.copy(), variant.copy()
seen = 0
for t in range(start, case["finish"]):
    if p[:2] == site:
        seen += 1
        print(t, p, "reads", original[site], altered[site])
    a = step(p, original)
    b = step(p, altered)
    if a != b:
        break
    p = a
assert seen == 3 and t == 27542000768317 and t - start == 84845 and a != b
print("First different destinations", t + 1, a, b)
before = play(field, start)
after = play(variant, start)
assert before == (27542001213408, 38828, "P") and after == (27542000768476, 6213, "Q")
print(
    "Natural and altered outcomes (end clock, trips since change, passage)",
    before,
    after,
)
