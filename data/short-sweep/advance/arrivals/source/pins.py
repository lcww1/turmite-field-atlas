"""Local, direction-specific exit constraints for the two slow paths."""

from collections import defaultdict, Counter
from pathlib import Path
import sys, csv
import front18
from front18 import deadline as d

if not __debug__:
    raise RuntimeError("Enable assertions")


def solve(n, pt, g, rad):
    # Use the exact literal phases for both studies. The length-23
    # turn function is already the default in the older code.
    prev = d.output
    d.lower.cache_clear()
    if n == 18:
        d.output = front18.old_colour
    else:
        assert n == 23
    try:
        domain = d.Domain(n, pt, g, False)
        pairs = domain.prepare("all")
        _, _, base = domain.sweep(pairs)
        _, _, seed = domain.sweep(pairs, base, mass=True)
        index = {p: i for i, p in enumerate(domain.N)}
        nearby = defaultdict(list)
        for row in pairs:
            nearby[row[0]].append(row)
        hits = defaultdict(int)
        for i in domain.border:
            p = domain.N[i]
            local = []
            for dx in range(-rad, rad + 1):
                for dy in range(abs(dx) - rad, rad + 1 - abs(dx)):
                    j = index.get((p[0] + dx, p[1] + dy))
                    if j is not None:
                        local.extend(nearby[j])
            original = domain.border[i]
            for u in sorted(original):
                z = d.neighbour(p, u)
                hits[z] += 0
                # The set controls the read allowed *at* the last departure.
                # All exterior edge capacities inside the prefix stay zero.
                domain.border[i] = {u}
                a = sum(p) % 2
                for h in (a, a + 2):
                    if d.neighbour(p, h + 2) not in index and (*p, h) != pt[2:]:
                        continue
                    ans = domain.sweep(local, seed, (i, h), True)
                    if ans is not None:
                        hits[z] += 1
            domain.border[i] = original
        assert any(hits.values())
        return hits
    finally:
        d.output = prev
        d.lower.cache_clear()


def tags(pt, g):
    x, y = zip(*set(g).union([pt[2:4]]))
    l, r, b, u = min(x), max(x), min(y), max(y)

    def side(q):
        x, y = q
        if x < l:
            return "W"
        if x > r:
            return "E"
        if y < b:
            return "S"
        if y > u:
            return "N"
        return "inside"

    return side


def main():
    root = Path(sys.argv[1])
    radii = tuple(map(int, sys.argv[2].split(",")))
    rows = []
    for token in sys.argv[3:]:
        if token == "23":
            pt, g = d.read(Path("work"), "23-cap")
            n = 23
        else:
            pt, g = front18.load(root / f"{token}.snap")
            n = 18
        typ = tags(pt, g)
        last = None
        for radius in radii:
            hits = solve(n, pt, g, radius)
            if last is not None:
                assert set(last) == set(hits) and all(hits[k] <= last[k] for k in hits)
            print(
                n,
                pt[1],
                radius,
                len(hits),
                sum(v > 0 for v in hits.values()),
                Counter(typ(k) for k, v in hits.items() if v),
                file=sys.stderr,
                flush=True,
            )
            for z, k in sorted(hits.items()):
                rows.append([n, pt[1], radius, *z, typ(z), k])
            last = hits
    w = csv.writer(sys.stdout, lineterminator="\n")
    w.writerow("length clock radius x y side viable_pose_count".split())
    w.writerows(rows)


if __name__ == "__main__":
    main()
