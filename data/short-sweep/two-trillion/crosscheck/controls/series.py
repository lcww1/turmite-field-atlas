"""Independent verification of the nine two-lap templates and the common turn prefix."""

from collections import Counter, defaultdict
from pathlib import Path
from math import isqrt
import csv, json, sys

if not __debug__:
    raise RuntimeError("Requires assertions")
root = Path(__file__).resolve().parent
delta = ((0, 1), (1, 0), (0, -1), (-1, 0))
prefix = "LRLLL"


def rows(file):
    with (root / file).open() as f:
        return list(csv.DictReader(f))


class Template:
    def __init__(self, w, h, top, bottom, east, west, anchors):
        self.w = w
        self.samples = anchors
        grid = {}
        x = y = d = t = l = r = b = u = 0
        while u < h:
            if t in anchors:
                assert anchors[t] == (
                    len(grid) + ((x, y) not in grid),
                    r - l + 1,
                    u - b + 1,
                )
            assert t < 20_000_000
            i = grid.get((x, y), 0)
            grid[x, y] = i + 1
            d = (d + (1 if w[i % len(w)] == "R" else -1)) % 4
            x += delta[d][0]
            y += delta[d][1]
            t += 1
            if x < l:
                l = x
            if x > r:
                r = x
            if y < b:
                b = y
            if y > u:
                u = y
        self.T = t
        self.A = len(grid) + 1
        self.head = x, y, d
        assert d == 0 and y == h and (x, y) not in grid
        self.K = (l, r, b, u)
        self.wh = (r - l + 1, u - b + 1)
        layers = 12 if len(w) <= 8 else 8 if len(w) == 11 else 4
        jl, jr, jb, ju = l + layers, r - layers, b + layers, u - layers
        assert jl <= min(top, bottom) and max(top, bottom) + 3 <= jr
        assert jb <= min(east, west) and max(east, west) + 3 <= ju
        L, R, B, U = l - 2, r + 2, b - 2, u + 2

        def inside(x, y):
            return L <= x <= R and B <= y <= U

        def cuts(x, y):
            assert x < jl or x > jr or y < jb or y > ju
            return (top if y > ju else bottom, east if x > jr else west)

        self.cuts = cuts
        start = grid.copy()
        visited = set(grid) | {(x, y)}
        initial = visited.copy()
        a = [0]
        trace = []
        fresh = False
        boxes = []
        raw = Counter()
        entered = None
        strips = []
        extent = []
        while True:
            assert inside(x, y) and t <= self.T + 10000
            i = grid.get((x, y), 0)
            cx, cy = cuts(x, y)
            strip = 1 if cx <= x < cx + 4 else (2 if cy <= y < cy + 4 else 0)
            if strip and entered is None:
                assert (
                    strip == 1 and ((x == cx and d == 1) or (x == cx + 3 and d == 3))
                ) or (strip == 2 and ((y == cy and d == 0) or (y == cy + 3 and d == 2)))
                entered = (x, y, d, len(trace), strip)
            if entered is not None:
                ex, ey, ed, idx, kind = entered
                if not strip:
                    assert (x, y, d) == (
                        ex + 4 * delta[ed][0],
                        ey + 4 * delta[ed][1],
                        ed,
                    )
                    assert len(trace) - idx == 16
                    assert Counter(v[3] for v in trace[idx:]) == {
                        0: 4,
                        1: 4,
                        2: 4,
                        3: 4,
                    }
                    strips.append((idx, len(trace), ed))
                    entered = None
                else:
                    assert strip == kind
            trace.append((x, y, d, i, strip))
            a.append(a[-1] + fresh)
            boxes.append((l, r, b, u))
            if u == U:
                break
            assert i <= 4 and w[i] == prefix[i]
            raw[i] += 1
            grid[x, y] = i + 1
            d = (d + (1 if w[i] == "R" else -1)) % 4
            x += delta[d][0]
            y += delta[d][1]
            t += 1
            fresh = (x, y) not in visited
            visited.add((x, y))
            if not (l <= x <= r and b <= y <= u):
                assert not strip
                cc, dd = cuts(x, y)
                assert not (cc <= x < cc + 4 or dd <= y < dd + 4)
                extent.append(d)
                l = min(l, x)
                r = max(r, x)
                b = min(b, y)
                u = max(u, y)
        assert not entered and not trace[0][4]
        assert (x, y, d) == (self.head[0] - 2, h + 2, 0)
        assert (l, r, b, u) == (L, R, B, U)
        assert extent == [1, 2, 3, 0] * 2
        assert Counter(d for i, j, d in strips) == {0: 2, 1: 2, 2: 2, 3: 2}
        assert sum(a[j] - a[i] for i, j, _ in strips) == 32
        self.D = t - self.T
        self.G = a[-1]
        assert self.D == 16 * sum(self.wh) - 36
        assert self.G == 4 * sum(self.wh) + 4
        assert len(visited) == self.A + self.G
        self.raw = raw
        # This independent closure uses *unreduced* counts and the arrival flags.
        closure = {(f, g) for f, g, *_ in trace}
        pending = list(closure)
        checks = 0
        for z in pending:
            i, j = z
            cx, cy = cuts(i, j)
            for di in (-2, 2):
                for dj in (-2, 2):
                    if (
                        (i < cx and di > 0)
                        or (i >= cx + 4 and di < 0)
                        or (j < cy and dj > 0)
                        or (j >= cy + 4 and dj < 0)
                    ):
                        continue
                    q = (i + di, j + dj)
                    checks += 1
                    assert (start.get(z, 0), z in initial) == (
                        grid.get(q, 0),
                        q in visited,
                    ), (w, z, q)
                    if inside(*q) and q not in closure:
                        closure.add(q)
                        pending.append(q)
        self.seed = {z: start[z] for z in closure if z in start}
        self.checks = checks
        self.needed = len(closure)
        self.trace = trace
        self.a = a
        self.boxes = boxes
        self.parts = []
        for left, right, d in strips:
            begin = self.parts[-1][1] if self.parts else 0
            self.parts.extend(((begin, left, None), (left, right, d)))
        self.parts.append((strips[-1][1], len(trace), None))
        for time, val in anchors.items():
            if time >= self.T:
                assert self.locate(time)[1] == val, (w, time, self.locate(time), val)

    def locate(self, time):
        k = (isqrt((self.D - 64) ** 2 + 256 * (time - self.T)) - (self.D - 64)) // 128
        dt = time - self.T - self.D * k - 64 * k * (k - 1)
        inc = self.A + self.G * k + 16 * k * (k - 1)
        for begin, end, strip in self.parts:
            length = end - begin
            copies = k + 1 if strip is not None else 1
            if dt >= copies * length:
                inc += copies * (self.a[end] - self.a[begin])
                dt -= copies * length
                continue
            j, p = divmod(dt, length)
            idx = begin + p
            inc += j * (self.a[end] - self.a[begin]) + self.a[idx + 1] - self.a[begin]
            l, r, b, u = self.boxes[idx]
            x, y, d, c, f = self.trace[idx]
            a, bias = self.cuts(x, y)
            dx = 2 * k * (-1 if x < a else 1)
            dy = 2 * k * (-1 if y < bias else 1)
            if f == 1:
                dx = (-2 * k + 4 * j) * delta[strip][0]
            if f == 2:
                dy = (-2 * k + 4 * j) * delta[strip][1]
            return (x + dx, y + dy, d, c), (inc, r - l + 1 + 4 * k, u - b + 1 + 4 * k)
        raise AssertionError("phase")

    def check_transplant(self, word):
        x, y, d = self.head
        tape = {k: v % len(word) for k, v in self.seed.items() if v % len(word)}
        initial = dict(
            format="turmite-golly-state-v1",
            rule=word,
            step=0,
            head=[x, y, d, 1],
            cells=sorted(
                ([p, q, v] for (p, q), v in tape.items()), key=lambda a: (a[1], a[0])
            ),
        )
        for t in range(4 * self.D + 64 * 4 * 3 + 1):
            (i, j, h, c), _ = self.locate(self.T + t)
            n = tape.get((x, y), 0)
            assert (x, y, d, n) == (i, j, h, c % len(word))
            assert word[n] == prefix[c]
            tape[x, y] = (n + 1) % len(word)
            d = (d + (1 if word[n] == "R" else -1)) % 4
            x += delta[d][0]
            y += delta[d][1]
        return initial


def summary():
    compatible = rows("compatible.csv")
    assert len(compatible) == 15 and all(
        (r["word"] * 5).startswith(prefix) for r in compatible
    )
    confirmed = [r for r in compatible if r["display"] == "square"]
    assert len(confirmed) == 7 and all(
        r["status"] == "excluded"
        and r["basis"] == "clockwise square"
        and r["p6_class"] == "ring(1)"
        for r in confirmed
    )
    samples = defaultdict(dict)
    for q in rows("samples.csv"):
        samples[q["rule"]][int(q["moves"])] = tuple(
            int(q[k]) for k in ("visited", "width", "height")
        )
    assert set(samples) == {r["word"] for r in confirmed}
    assert all(len(v) == 49 for v in samples.values())
    result = []
    examples = {}
    for line in (root / "cuts.txt").read_text().splitlines():
        w, *settings = line.split()
        q = Template(w, *map(int, settings), samples[w])
        if len(w) <= 8:
            p6 = next(r for r in confirmed if r["word"] == w)
            assert q.locate(134217728)[1][0] == int(p6["p6_visited"])
        seeds = [q.check_transplant(v) for v in ("LRLL", "LRLLL")]
        m1, m2, m3, m4 = q.raw[1], q.raw[2], q.raw[3], q.raw[4]
        sig = (m1 - m2, m2 - m3, m4)
        if sig not in examples:
            examples[sig] = (w, seeds)
        result.append(
            dict(
                word=w,
                T=q.T,
                area=q.A,
                x=q.head[0],
                y=q.head[1],
                width=q.wh[0],
                height=q.wh[1],
                duration=q.D,
                new_cells=q.G,
                sites=q.needed,
                checks=q.checks,
                **{"m" + str(i): q.raw[i] for i in range(5)},
                twice_x8=sig[0],
                thrice_x8=sig[1],
                five_x8=sig[2],
                seed_cells=len(q.seed),
            )
        )
        print(
            w,
            "clock",
            q.T,
            "histogram",
            sorted(q.raw.values()),
            "signature",
            sig,
            "image checks",
            q.checks,
            "support",
            len(q.seed),
        )
    return result, examples


if __name__ == "__main__":
    data, seedsets = summary()
    print("Distinct signatures", len(seedsets))
    if len(sys.argv) > 1:
        out = Path(sys.argv[1])
        out.mkdir(parents=True, exist_ok=True)
        with (out / "series.csv").open("w") as f:
            writer = csv.DictWriter(f, fieldnames=list(data[0]), lineterminator="\n")
            writer.writeheader()
            writer.writerows(data)
        for w, seeds in seedsets.values():
            for q in seeds:
                (out / (w + "-to-" + q["rule"] + ".json")).write_text(
                    json.dumps(q, sort_keys=True, separators=(",", ":")) + "\n"
                )
