#!/usr/bin/env python3
"""Symbolic 3x3 census, witness replays, finite staircases and box bounds."""
import csv
from collections import Counter, defaultdict
from math import prod


def records(name):
    with open(name, newline="") as file:
        yield from csv.DictReader(file)


def symbolic(w):
    """Count possible assignments, grouping them by constraints on the eight sites."""
    n = len(w)
    counts = Counter()
    for c in range(n):
        required = defaultdict(str)

        def multiplicity():
            return n ** (8 - len(required)) * prod(
                sum(all(w[(k + i) % n] == a for i, a in enumerate(block)) for k in range(n))
                for block in required.values()
            )

        # Each lap has only one continuation that stays in the square
        # and avoids returning north. It must traverse an upper quadrant.
        for i in range(n):
            u = w[(c + i) % n]
            x = (1 if u == 'R' else -1) * (1 if i == 0 else -1)
            for y in (-1, 1):
                v = 'R' if x * y < 0 else 'L'
                side, corner, middle = (x, 0), (x, y), (0, y)
                required[side] += v
                via_side = multiplicity()
                required[corner] += v
                via_corner = multiplicity()
                required[middle] += v
                success = multiplicity()
                counts[('exit', 4*i + 3)] += via_side - via_corner
                counts[('exit', 4*i + 4)] += via_corner - success
                if y < 0:
                    counts[('north', 4*i + 4)] += success
                    for p in (side, corner, middle):
                        required[p] = required[p][:-1]
                # For y > 0 retain constraints and continue to the next lap.
            if not success:
                break
        if success:
            raise ValueError(f"4n bound failed for {w} with centre {c}")
    if sum(counts.values()) != n**9:
        raise ValueError(f"count mismatch for {w}")
    return +counts


def check_census():
    seen = defaultdict(Counter)
    for row in records('local.csv'):
        w, key = row['rule'], (row['event'], int(row['steps']))
        if int(row['contexts']) != len(w)**9 or key in seen[w]:
            raise ValueError('bad census row')
        seen[w][key] = int(row['count'])
    with open('cases.txt') as f:
        cases = {line.split()[0] for line in f}
    if set(seen) != cases or any(symbolic(w) != seen[w] for w in cases):
        raise ValueError('symbolic and direct counts disagree')
    print(f"Symbolic census agrees on {sum(len(w)**9 for w in cases):,} contexts")


def advance(w, cells, point, heading):
    # Complex numbers represent x+iy with positive y north.
    c = cells.get(point, 0)
    cells[point] = (c + 1) % len(w)
    heading *= 1j if w[c] == 'L' else -1j
    return point + heading, heading


def check_staircase(w, radius, square, delay):
    """Extend an exact context by only finitely many sites, then replay."""
    cells, p, d = square.copy(), 0, 1j
    steps = 0
    while p in square:
        p, d = advance(w, cells, p, d)
        steps += 1
        if (p, d) == (0, 1j):
            raise ValueError('forced return in divergent witness')
    # At first exit the incoming direction d is the outward normal.
    # The unused exterior is a half-plane. Write an L,R staircase.
    outward = d
    seed = square.copy()
    for k in range(delay):
        if p in seed or (p * outward.conjugate()).real <= radius:
            raise ValueError('reused site or staircase left the exterior')
        seed[p] = w.index('LR'[k % 2])
        if k % 2 == 0:
            p += outward * 1j
        else:
            p += outward
    p, d = 0, 1j
    for _ in range(steps + delay):
        p, d = advance(w, seed, p, d)
        if p == 0 and d == 1j:
            raise ValueError('staircase failed')


def check_witnesses():
    work = defaultdict(dict)
    n = 0
    for row in records('matches.csv'):
        n += 1
        w = row['rule']
        r = int(row['radius'])
        s, t, a, b = (int(row[k]) for k in ('short_start','short_stop','long_start','long_stop'))
        if not 0 < t-s < b-a or b-a-t+s != int(row['difference']):
            raise ValueError('bad difference')
        sites = [complex(x,y) for y in range(r,-r-1,-1) for x in range(-r,r+1)]
        if len(sites) != len(row['context']):
            raise ValueError('bad context length')
        square = dict(zip(sites, map(int, row['context'])))
        check_staircase(w, r, square, 4096)
        for start,stop in [(s,t), (a,b)]:
            work[w].setdefault(start, []).append((stop,square))
    for w, starts in work.items():
        p, d, cells, pending = 0, 1j, {}, None
        last = max(stop for jobs in starts.values() for stop,_ in jobs)
        for time in range(last + 1):
            if p == 0 and d == 1j:
                if pending is not None and time != pending:
                    raise ValueError('wrong return time')
                pending = None
                for stop, square in starts.get(time, []):
                    if pending is not None and stop != pending:
                        raise ValueError('contradictory stop')
                    if any(cells.get(q,0) != c for q,c in square.items()):
                        raise ValueError('mismatched site')
                    pending = stop
            elif time in starts:
                raise ValueError('wrong start')
            p, d = advance(w, cells, p, d)
        if pending is not None:
            raise ValueError('missing last return')
    print(f"Replayed {n} pairs from blank and {n} finite staircase extensions")


if __name__ == '__main__':
    check_census()
    check_witnesses()
