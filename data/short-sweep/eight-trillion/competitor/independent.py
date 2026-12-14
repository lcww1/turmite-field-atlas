"""Replay every supplied seed and recheck distinct orders under rotations/reflections."""

import csv
import gzip
import json
from collections import Counter, defaultdict
from pathlib import Path

base = Path(__file__).resolve().parent


def audit():
    csv.field_size_limit(1000000)
    with (base / "transfer.csv").open() as f:
        roster = list(csv.DictReader(f))
    with gzip.open(base / "orders.csv.gz", "rt") as f:
        orders = list(csv.DictReader(f))
    seeds = json.load(gzip.open(base / "seeds.json.gz", "rt"))
    assert len(orders) == len(roster) == 166
    groups = defaultdict(list)
    for r, s in zip(roster, orders):
        t = s["turns"]
        n = len(t)
        assert n == int(r["period"]) and (t + t).find(t, 1) == n
        reverse = t.translate(str.maketrans("LR", "RL"))
        for q in groups[n]:
            assert q not in t + t and q not in reverse + reverse
        groups[n].append(t)
    for w, plans in seeds.items():
        assert (
            len(plans)
            == {8: 59, 9: 101, 10: 101, 11: 112, 12: 113, 16: 104, 35: 105}[len(w)]
        )
        for idx, (phase, d, seed) in plans.items():
            r = roster[int(idx) - 1]
            assert r["route"] == idx and int(r["seed_" + str(len(w))]) == len(seed)
            x = y = 0
            top = d
            t = orders[int(idx) - 1]["turns"]
            prescribed = t[phase:] + t[:phase]
            field = Counter({(a, b): c for a, b, c in seed})
            assert len(field) == len(seed) and all(
                0 < c < len(w) for c in field.values()
            )
            # Replay past all seeded sites. Later translated copies have the
            # same virgin substrate and one complete count of overlaps.
            steps = []
            X = Y = 0
            for letter in prescribed:
                d = (d + (1 if letter == "R" else -1)) % 4
                X += (0, 1, 0, -1)[d]
                Y += (1, 0, -1, 0)[d]
                steps.append((X, Y))
            assert d == top and X == int(r["dx"]) and Y == int(r["dy"]) and (X or Y)

            def project(u, v, a=X, b=Y):
                return u * a + v * b

            heights = [0] + [project(*v) for v in steps] + [project(*k) for k in field]
            count = (max(heights) - min(heights)) // (X * X + Y * Y) + 3
            for n in range(count):
                for i, letter in enumerate(prescribed):
                    assert w[field[x, y] % len(w)] == letter
                    field[x, y] += 1
                    d = (d + (1 if letter == "R" else -1)) % 4
                    x += (0, 1, 0, -1)[d]
                    y += (1, 0, -1, 0)[d]
                assert (x, y, d) == ((n + 1) * X, (n + 1) * Y, top)
        print(w, len(plans), "seeds independently replayed", flush=True)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    audit()
