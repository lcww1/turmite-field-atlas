"""Reconstruct and check LRLLLLLLLLRL from blank. All coordinates are physical."""

import csv, sys
from collections import Counter
from pathlib import Path
from math import isqrt

if not __debug__:
    raise RuntimeError("use unoptimised Python")
ROOT = Path(__file__).resolve().parent
W = "LRLLLLLLLLRL"
delta = [(0, 1), (1, 0), (0, -1), (-1, 0)]
T = 17582860
A = 7725
S = 2828
base = (-40, 44, 0)


def clock(k):
    return T + S * k + 64 * k * (k - 1)


def count(k):
    return A + 720 * k + 16 * k * (k - 1)


def north(h):
    return (
        16 * h * h - 26 * h + 17553028 - 4 * (h % 2),
        4 * h * h - 19,
        4 - h - 2 * (h % 2),
        h,
        0,
    )


def box(h):
    return (-h - 1, h, -h, h)


def blank():
    # Raw departure counts, including every multiple of the word length.
    x = y = d = 0
    board = {}
    returns = last = 0
    l = r = b = u = 0
    ext = []
    early = {}
    for t in range(T):
        n = board.get((x, y), 0)
        board[x, y] = n + 1
        d = (d + (1 if W[n % len(W)] == "R" else -1)) % 4
        x += delta[d][0]
        y += delta[d][1]
        if x == 0 and y == 0:
            returns += 1
            last = t + 1
        if x < l:
            l = x
        elif x > r:
            r = x
        elif y < b:
            b = y
        elif y > u:
            u = y
            if y >= 39:
                ext.append((t + 1, len(board) + 1, x, y, d, l, r, b, u))
        if t + 1 == 1000000 or t + 1 == 10000000:
            early[t + 1] = (len(board) + ((x, y) not in board), x, y, d, l, r, b, u)
    assert (x, y, d) == base and (l, r, b, u) == box(44)
    assert len(board) + 1 == A and (x, y) not in board
    assert returns == 431625 and last == 17565564
    assert ext[0][:2] == (17576338, 6061) and north(39)[:2] == (17576346, 6065)
    assert [north(h) + box(h) for h in range(40, 45)] == ext[1:]
    return board, early


def cutx(y):
    return -1 if y > 3 else -39


def cuty(x):
    return -2 if x > 2 else 0


def zones(x, y):
    assert x < -41 or x > 40 or y < -40 or y > 40
    a = cutx(y)
    b = cuty(x)
    if a <= x < a + 4:
        return 1
    if b <= y < b + 4:
        return 2
    return 0


def images(x, y):
    a = cutx(y)
    b = cuty(x)
    for i in (x - 2,) if x < a else (x + 2,) if x >= a + 4 else (x - 2, x + 2):
        for j in (y - 2,) if y < b else (y + 2,) if y >= b + 4 else (y - 2, y + 2):
            yield i, j


def inside(z):
    return -47 <= z[0] <= 46 and -46 <= z[1] <= 46


class Square:
    def __init__(self):
        start, self.early = blank()
        field = start.copy()
        visited = set(start) | {base[:2]}
        x, y, d = base
        l, r, b, u = box(44)
        entered = False
        ex = ey = ed = et = 0
        phases = []
        changes = []
        strip = Counter()
        visits = [0]
        boxes = []
        positions = set()
        hits = Counter()
        fresh = False
        for i in range(S + 1):
            p = (x, y)
            positions.add(p)
            assert inside(p)
            kind = zones(x, y)
            if kind != entered:
                if entered:
                    assert not kind
                    assert (x, y, d) == (
                        ex + 4 * delta[ed][0],
                        ey + 4 * delta[ed][1],
                        ed,
                    )
                    assert i - et == 16
                    assert Counter(row[3] for row in phases[et:]) == {
                        0: 4,
                        1: 4,
                        2: 4,
                        3: 4,
                    }
                    strip[ed] += 1
                else:
                    assert (
                        kind == 1
                        and ((x == cutx(y) and d == 1) or (x == cutx(y) + 3 and d == 3))
                    ) or (
                        kind == 2
                        and ((y == cuty(x) and d == 0) or (y == cuty(x) + 3 and d == 2))
                    )
                    ex, ey, ed, et = x, y, d, i
                entered = kind
            n = field.get(p, 0)
            phases.append((x, y, d, n, kind))
            visits.append(visits[-1] + fresh)
            boxes.append((l, r, b, u))
            if i == S:
                break
            assert 0 <= n <= 4
            hits[n] += 1
            field[p] = n + 1
            d = (d + (1 if W[n] == "R" else -1)) % 4
            x += delta[d][0]
            y += delta[d][1]
            fresh = (x, y) not in visited
            visited.add((x, y))
            if not (l <= x <= r and b <= y <= u):
                assert not kind and not zones(x, y)
                l, r, b, u = min(x, l), max(x, r), min(b, y), max(u, y)
                changes.append((d, i + 1, len(visited), x, y))
        assert (x, y, d) == (-42, 46, 0) and (l, r, b, u) == box(46)
        assert not entered and visits[-1] == 720 and len(visited) == 8445
        assert [s[0] for s in changes] == [1, 2, 3, 0] * 2
        assert (T + changes[3][1], *changes[3][2:], 0) == north(45)
        assert strip == {0: 2, 1: 2, 2: 2, 3: 2}
        assert hits == {0: 720, 1: 710, 2: 700, 3: 690, 4: 8}
        # Close the future support. Match absolute visit indices and visit flags.
        required = positions.copy()
        queue = list(required)
        audits = outside = 0
        for z in queue:
            zones(*z)
            old = (start.get(z, 0), z in start or z == base[:2])
            for q in images(*z):
                audits += 1
                if inside(q):
                    if q not in required:
                        required.add(q)
                        queue.append(q)
                else:
                    outside += 1
                assert old == (field.get(q, 0), q in visited)
        assert (len(positions), len(required), audits, outside) == (
            1239,
            1536,
            1604,
            764,
        )
        self.seed = {z: start[z] for z in required if z in start}
        assert Counter(self.seed.values()) == {1: 175, 2: 174, 3: 169}
        self.path = phases
        self.fresh = visits
        self.boxes = boxes
        self.groups = []
        t = 0
        insert = Counter()
        bonus = 0
        while t <= S:
            x, y, d, n, flag = phases[t]
            j = t + 1
            while j <= S and phases[j][4] == flag:
                j += 1
            if flag:
                insert.update(r[3] for r in phases[t:j])
                bonus += visits[j] - visits[t]
            self.groups.append((t, j, d, flag))
            if j == changes[3][1]:
                raise ValueError("strip at a north change")
            t = j
        assert insert == {0: 32, 1: 32, 2: 32, 3: 32} and bonus == 32
        half = changes[3][1]
        assert sum(1 for row in phases[:half] if row[4]) == 64
        assert sum(visits[k + 1] - visits[k] for k in range(half) if phases[k][4]) == 16
        print(
            "Raw counts and flags matched at",
            audits,
            "future images of",
            len(required),
            "sites. Extra discoveries",
            bonus,
            file=sys.stderr,
        )

    def query(self, t):
        if t < T:
            a, x, y, d, l, r, b, u = self.early[t]
            return dict(
                t=t,
                area=a,
                width=r - l + 1,
                height=u - b + 1,
                x=x,
                y=y,
                d=d,
                west=l,
                east=r,
                south=b,
                north=u,
            )
        n = (isqrt((S - 64) ** 2 + 256 * (t - T)) - (S - 64)) // 128
        assert clock(n) <= t < clock(n + 1)
        rem = t - clock(n)
        plus = 0
        for p, q, d, flag in self.groups:
            turns = q - p
            copies = 1 + n * bool(flag)
            if rem >= turns * copies:
                rem -= turns * copies
                plus += copies * (self.fresh[q] - self.fresh[p])
                continue
            k, j = divmod(rem, turns)
            i = p + j
            x, y, direction, c, zone = self.path[i]
            dx = (
                (-2 * n + 4 * k) * delta[d][0]
                if flag == 1
                else (-2 * n if x < cutx(y) else 2 * n)
            )
            dy = (
                (-2 * n + 4 * k) * delta[d][1]
                if flag == 2
                else (-2 * n if y < cuty(x) else 2 * n)
            )
            a = (
                count(n)
                + plus
                + k * (self.fresh[q] - self.fresh[p])
                + self.fresh[i + 1]
                - self.fresh[p]
            )
            l, r, b, u = self.boxes[i]
            return dict(
                t=t,
                area=a,
                width=r - l + 1 + 4 * n,
                height=u - b + 1 + 4 * n,
                x=x + dx,
                y=y + dy,
                d=direction,
                west=l - 2 * n,
                east=r + 2 * n,
                south=b - 2 * n,
                north=u + 2 * n,
                read=c,
            )
        raise AssertionError

    def transplanted(self, m=5, end=10000):
        assert m == 5
        # Starting nonzero colours are never a proxy for visited sites.
        grid = self.seed.copy()
        seen = set()
        x, y, d = base
        done = None
        left = len(grid)
        out = []
        for t in range(end + 1):
            p = x, y
            if p in self.seed and p not in seen:
                left -= 1
            seen.add(p)
            if not left and done is None:
                done = t
            c = grid.get(p, 0)
            q = self.query(T + t)
            assert (x, y, d, c) == (q["x"], q["y"], q["d"], q["read"])
            assert len(seen) + 7724 - (518 - left) == q["area"]
            if t in (0, 1, 2828, 5784, end) or t == done:
                out.append(
                    dict(
                        elapsed=t,
                        actual_visited=len(seen),
                        blank_visited=q["area"],
                        unread_nonzero_seeds=left,
                        x=x,
                        y=y,
                        d=d,
                    )
                )
            grid[p] = (c + 1) % 5
            d = (d + (1 if W[:5][c] == "R" else -1)) % 4
            x += delta[d][0]
            y += delta[d][1]
        assert left == 0
        return out

    def as_seed(self):
        return dict(
            format="turmite-golly-state-v1",
            rule=W[:5],
            head=[*base, 1],
            step=0,
            cells=sorted(
                ([x, y, c] for (x, y), c in self.seed.items()),
                key=lambda r: (r[1], r[0]),
            ),
        )


def output(f, values):
    columns = list(values[0])
    for r in values:
        for k in r:
            if k not in columns:
                columns.append(k)
    w = csv.DictWriter(f, fieldnames=columns, lineterminator="\n")
    w.writeheader()
    w.writerows(values)


if __name__ == "__main__":
    c = Square()
    times = (
        list(map(int, sys.argv[1:]))
        if len(sys.argv) > 1
        else [
            10**6,
            10**7,
            T,
            10**8,
            134217728,
            10**9,
            10**10,
            10**11,
            10**12,
            2 * 10**12,
        ]
    )
    output(sys.stdout, [c.query(t) for t in times])
    output(sys.stderr, c.transplanted())
