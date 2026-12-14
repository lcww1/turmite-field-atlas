"""Verify an unbounded family by integer-affine checks. No training observations enter the proof."""

from dataclasses import dataclass
from pathlib import Path
from collections import defaultdict
import json, sys

if not __debug__:
    raise RuntimeError("assertions required")
J = 20
VECTORS = ((0, 1), (1, 0), (0, -1), (-1, 0))


@dataclass(frozen=True)
class Line:
    c: int = 0
    u: int = 0
    v: int = 0
    h: int = 0

    def __post_init__(self):
        assert all(type(z) == int for z in (self.c, self.u, self.v, self.h))

    def __add__(self, t):
        if type(t) == int:
            t = Line(t)
        return Line(self.c + t.c, self.u + t.u, self.v + t.v, self.h + t.h)

    __radd__ = __add__

    def __neg__(self):
        return Line(-self.c, -self.u, -self.v, -self.h)

    def __sub__(self, t):
        return self + (-t)

    def __rsub__(self, t):
        return (-self) + t

    def __mul__(self, i):
        assert type(i) == int
        return Line(self.c * i, self.u * i, self.v * i, self.h * i)

    __rmul__ = __mul__

    def base(self):
        return Line(self.c, self.u, self.v)

    def at(self, u, v):
        assert self.h == 0
        return self.c + self.u * u + self.v * v

    def lower(self, lo=0):
        assert self.h == 0 and self.c >= lo and self.u >= 0 and self.v >= 0, (self, lo)

    def packet_lower(self, r, lo):
        # For fixed u,v the expression is affine in the packet number h.
        self.base().lower(lo)
        (self.base() + (r - 1) * self.h).lower(lo)

    def fourth(self):
        self.lower()
        assert self.u % 4 == self.v % 4 == 0
        return Line(self.c // 4, self.u // 4, self.v // 4), self.c % 4


U = Line(0, 1)
V = Line(0, 0, 1)
H = Line(0, 0, 0, 1)
ZERO = Line()


def anchor(doc, z, u, v):
    u.lower()
    v.lower()
    grid = defaultdict(Line)
    for x, y, a, b, c in doc["anchor" + str(z)]:
        assert (x, y) not in grid
        grid[x, y] = a + b * u + c * v
    return grid


def actions(packet, tail):
    # Starting north at the origin. Each event is L repeated 'delay' times then one R.
    x = y = d = 0
    delta = defaultdict(Line)
    events = []
    for idx, delay in enumerate(packet + [tail]):
        q, j = delay.fourth()
        dx, dy = VECTORS[d]
        lx, ly = VECTORS[d - 1]
        z = ((x, y), (x + lx, y + ly), (x + lx - dx, y + ly - dy), (x - dx, y - dy))
        for i, site in enumerate(z):
            left = q + int(i < j)
            right = int(idx < len(packet) and i == j)
            if left != ZERO or right:
                events.append((site, delta[site], left, right))
                delta[site] += left + right
        if idx == len(packet):
            x, y = z[j]
            d = (d - j) % 4
        else:
            d = (d - j + 1) % 4
            x = z[j][0] + VECTORS[d][0]
            y = z[j][1] + VECTORS[d][1]
    return events, delta, (x, y, d)


def check_run(n, r, before, left, right):
    # Use the affine gap ending at the next right-turn index.
    m, c = divmod(before.c, n.c)
    if c <= 2:
        previous = (m * n) - 1
        last = (m * n) + 2
    else:
        previous = (m * n) + 2
        last = (m + 1) * n - 1
    (before - previous).packet_lower(r, 1)
    (last - before - left).packet_lower(r, 0)
    if right:
        (before + left - last).packet_lower(r, 0)


class Interval:
    def __init__(self, doc, name, k, start=None, goal=None):
        self.name = name
        self.k = k
        self.n = n = 6 * k + 3
        k.lower(J)
        self.data = doc[name]
        self.g = defaultdict(Line) if start is None else start.copy()
        self.may = set()
        self.must = set()
        self.clock = []
        self.tests = 0
        self.outer = defaultdict(Line)
        self.rights = []
        self.packet_count = 0
        end = name.startswith("end")
        groups = self.data["groups"]
        assert groups
        for i, (repeats, block) in enumerate(groups):
            r = Line(*repeats)
            r.lower(1)
            self.packet_count += len(block)
            assert (
                all(len(item) == 3 for item in block)
                and len(repeats) == len(self.data["tail"]) == 3
            )
            self.rights.append((r, len(block)))
            finish = i == len(groups) - 1
            tail = Line(*self.data["tail"]) if finish else ZERO
            if not end:
                assert tail == ZERO
            packet = [Line(*q) for q in block]
            duration = sum(packet, tail) + len(packet)
            events, delta, pose = actions(packet, tail)
            if finish and end:
                assert r == Line(1) and pose == (-6, 10, 0)
            else:
                assert pose == (0, 0, 0)
            self.clock.append((r, duration))
            assert sum(delta.values(), ZERO) == duration
            correction = {}
            for z, gain in delta.items():
                gain.lower()
                self.may.add(z)
                if gain.c > 0:
                    self.must.add(z)
                if not (-7 <= z[0] <= 6 and -6 <= z[1] <= 6):
                    # Track exact departures on the whole live exterior, independently of modular state.
                    assert r == Line(1)
                    self.outer[z] += gain
                if r == Line(1):
                    correction[z] = ZERO
                else:
                    # Each repeated site returns to the same residue up to a constant offset.
                    scale = gain.u // n.u
                    part = gain - n * scale
                    assert part == Line(part.c), (name, i, z, gain, n)
                    correction[z] = part
            for z, prev, left, right in events:
                base = self.g[z] + prev
                deltaH = correction[z]
                if r.u or r.v or r.c != 1:
                    assert deltaH == Line(deltaH.c), (name, i, z, r, deltaH)
                    base = base + H * deltaH.c
                try:
                    check_run(n, r, base, left, right)
                except Exception as e:
                    raise ValueError((name, i, z, r, n, base, left, right)) from e
                self.tests += 1
            for z, gain in delta.items():
                if r.u == r.v == 0:
                    self.g[z] += gain * r.c
                else:
                    self.g[z] += r * correction[z].c
        if goal is not None:
            for z in set(self.g) | set(goal):
                diff = self.g[z] - goal[z]
                assert diff == n * (diff.c // n.c), (name, z, self.g[z], goal[z], n)

    def right_total(self, u, v):
        return sum(r.at(u, v) * d for r, d in self.rights)

    def time(self, u, v):
        return sum(r.at(u, v) * d.at(u, v) for r, d in self.clock)


def intervals(doc):
    start = Interval(doc, "start", J + U, goal=anchor(doc, 0, ZERO, U))
    yield start
    for p in (0, 1):
        j = J + p + 2 * U
        yield Interval(
            doc,
            f"step{p}",
            j + 1 + V,
            start=anchor(doc, p, U, V + 1),
            goal=anchor(doc, 1 - p, U + p, V),
        )
        yield Interval(doc, f"end{p}", j, start=anchor(doc, p, U, ZERO))


def start_clock(k):
    return 960 * k * k + 1920 * k + 3052


def step_clock(k):
    return 48 * k * k + 96 * k + 144


def end_clock(k):
    return 24 * k * k + 120 * k + 2012


def clock(k):
    return 48 * k**3 + 120 * k**2 + 264 * k + 2184


def prove(doc, reference):
    # reference is the 980-move east template, verified independently from its raw labels.
    assert J == 20 and reference.J == (-7, 6, -6, 6)
    assert reference.K == (-11, 10, -10, 10) and reference.A == 403
    assert reference.head == (-6, 10, 0) and len(reference.sites) == 360
    assert reference.f == 6 and reference.D == 980 and reference.G == 176
    assert len(reference.checks) == 428 and not reference.failures
    records = list(intervals(doc))
    assert [m.name for m in records] == ["start", "step0", "end0", "step1", "end1"]
    start, e0, f0, e1, f1 = records
    assert not start.outer and not e0.outer and not e1.outer
    assert e0.may <= start.must and e1.may <= start.must
    assert start.must == start.may and len(start.may) == 82
    assert len(e0.may) == len(e1.may) == 36
    old = {
        (x, y): r
        for (x, y), r in reference.start.items()
        if not (-7 <= x <= 6 and -6 <= y <= 6)
    }
    assert len(old) == 220
    for f in (f0, f1):
        assert f.may == f.must and len(f.may) == 387
        assert start.must | f.must == set(reference.start)
        assert max(y for x, y in start.must | f.must) == 9
        assert set(f.outer) == set(old)
        for z, count in old.items():
            assert f.outer[z] == Line(count)
        for z in reference.sites:
            assert f.g[z] == Line(reference.start.get(z, 0))
    # Each interval's duration is a sum of products of two integer-affine forms.
    # Equality on this triangular grid implies equality of the total-degree <=2 polynomials.
    for u, v in [(0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (0, 2)]:
        for block, formula in zip(
            records,
            [start_clock, step_clock, end_clock, step_clock, end_clock],
            strict=True,
        ):
            k = block.k.at(u, v)
            assert block.time(u, v) == formula(k)
            rights = (
                320 * k + 542
                if block.name == "start"
                else 16 * k + 24
                if block.name.startswith("step")
                else 8 * k + 334
            )
            assert block.right_total(u, v) == rights
    for k in range(J, J + 4):
        assert start_clock(k) + (k - J) * step_clock(k) + end_clock(k) == clock(k)
        assert (
            320 * k + 542 + (k - J) * (16 * k + 24) + 8 * k + 334
            == 16 * k * k + 32 * k + 396
        )
    assert sum(r.tests for r in records) == 13611
    assert sum(len(r.clock) for r in records) == 310
    assert sum(r.packet_count for r in records) == 3642
    return records


def reference_case():
    from certify import Block, cyclic
    from replay import replay

    w = cyclic(14, 3)
    g, rows = replay(w, 10)
    q = Block(w, g, rows[-1], 4)
    assert q.verify((1, -5, 0, -2))
    return q


def small(reference, extra=False):
    from certify import cyclic
    from replay import replay

    out = []
    for k in [*range(2, 20), 20, 21, 24, 28, 31] + ([38, 42] if extra else []):
        n = 6 * k + 3
        word = cyclic(n, 3)
        assert len(word) == n and [i for i, c in enumerate(word) if c == "R"] == [
            2,
            n - 1,
        ]
        g, rows = replay(word, 10)
        t, a, x, y, d, l, r, b, u, *_ = rows[-1]
        exterior = {
            (i, j)
            for i, j in set(g) | set(reference.start)
            if not (-7 <= i <= 6 and -6 <= j <= 6)
        }
        mistakes = sum(g.get(z, 0) != reference.start.get(z, 0) for z in exterior)
        offset = {2: 125248, 3: 256, 4: 88, 5: 76, 6: 36, 7: 24, 8: 24}.get(k, 0)
        assert t == clock(k) + offset and (x, y, d) == (-6, 10, 0)
        if k >= 9:
            assert (
                sum(2 * (v // n) + int(v % n > 2) for v in g.values())
                == 16 * k * k + 32 * k + 396
            )
        if k >= 3:
            assert set(g) == set(reference.start) and mistakes == 0 and a == 403
            assert (l, r, b, u) == reference.K
        else:
            assert mistakes == 210 and a == 455
        out.append((k, n, t, clock(k), t - clock(k), a, mistakes))
    return out


def main():
    doc = json.loads(Path(__file__).with_name("schedule.json").read_text())
    ref = reference_case()
    for r in prove(doc, ref):
        print(
            r.name,
            len(r.clock),
            "groups",
            r.packet_count,
            "right turns in single copies",
            r.tests,
            "site checks",
            len(r.may),
            "departure sites",
        )
    print(
        "Affine checks passed over all k >= 20. Raw counts match on 220 exterior departure sites."
    )
    values = small(ref)
    print(
        "Direct cases",
        len(values),
        "including the two boundary controls and additional larger k.",
    )
    if len(sys.argv) > 1:
        import csv

        with Path(sys.argv[1]).open("w") as f:
            out = csv.writer(f, lineterminator="\n")
            out.writerow(
                [
                    "k",
                    "n",
                    "first_y10",
                    "cubic",
                    "difference",
                    "visited",
                    "outer_differences",
                ]
            )
            out.writerows(values)


if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
    main()
