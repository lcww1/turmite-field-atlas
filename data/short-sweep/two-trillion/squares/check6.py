"""Independent verification and exact clock queries for the six-letter spiral."""

from pathlib import Path
from collections import Counter
from array import array
from math import isqrt
import csv, gzip, hashlib, mmap, sys

HERE = Path(__file__).resolve().parent
if not __debug__:
    raise RuntimeError("Verification requires normal Python, without -O")
BASE = -18749
W = "LRRRLR"
delta = ((0, 1), (1, 0), (0, -1), (-1, 0))
L, R, B, U = -46058 - 2 * BASE, 46078 + 2 * BASE, -46013 - 2 * BASE, 46014 + 2 * BASE
X, Y = 42194 + 2 * BASE, 46014 + 2 * BASE
T0 = 137221533124 + 1473564 * BASE + 32 * BASE * (BASE - 1)
A0 = 8476948107 + 736672 * BASE + 16 * BASE * (BASE - 1)
D = 1473564 + 64 * BASE
G = 736672 + 32 * BASE


def clock(n):
    return T0 + D * n + 32 * n * (n - 1)


def area(n):
    return A0 + G * n + 16 * n * (n - 1)


def block(t):
    if t < T0:
        raise ValueError("Before certified regime")
    n = (isqrt((D - 32) ** 2 + 128 * (t - T0)) - (D - 32)) // 64
    assert clock(n) <= t < clock(n + 1)
    return n


def cut(x):
    return 3500 if x > 3 else -2400


def zone(x, y):
    # Three distinct cuts, all strictly inside the omitted rectangle on their own axis.
    if 0 <= x < 4:
        return 1
    if cut(x) <= y < cut(x) + 4:
        return 2
    return 0


class Certificate:
    def __init__(self):
        layers = 160
        width, height = R - L + 5, U - B + 5
        Cleft, Cright, Cbottom, Ctop = L - 2, R + 2, B - 2, U + 2

        def key(i, j):
            assert Cleft <= i <= Cright and Cbottom <= j <= Ctop
            assert min(i - L, R - i, j - B, U - j) < layers
            return (j - Cbottom) * width + (i - Cleft)

        assert (
            L + layers < 0
            and 4 < R - layers
            and B + layers < -2400
            and U - layers > 3504
        )
        feed = gzip.decompress((HERE / f"early{BASE}.rim.gz").read_bytes())
        assert max(feed) <= 6
        print("Entrance rim", hashlib.sha256(feed).hexdigest(), file=sys.stderr)
        # Distinct colour-zero and virgin encodings. Untouched memory beyond the saved
        # rectangle is zero. Every interior lookup must pass key() first.
        old = mmap.mmap(-1, width * height)
        end = mmap.mmap(-1, width * height)
        seen = mmap.mmap(-1, width * height)
        i = 0
        for y in range(B, U + 1):
            intervals = (
                [(L, R - L + 1)]
                if min(U - y, y - B) < layers
                else [(L, layers), (R - layers + 1, layers)]
            )
            for x, h in intervals:
                a = key(x, y)
                end[a : a + h] = old[a : a + h] = feed[i : i + h]
                i += h
        assert i == len(feed)
        pending = array("I")

        def add(k):
            if not seen[k]:
                pending.append(k)
                seen[k] = 1

        x, y, d = X, Y, 0
        assert old[key(x, y)] == 1
        values = []
        fresh = [0]
        extents = []
        box = [L, R, B, U]
        order = []
        for t in range(D + 1):
            k = key(x, y)
            add(k)
            code = end[k]
            colour = max(code - 1, 0)
            flag = zone(x, y)
            if min(x - box[0], box[1] - x, y - box[2], box[3] - y) < 0:
                assert not flag and not values[-1][4]
                order.append(d)
                box[(3, 1, 2, 0)[d]] = x if d % 2 else y
            values.append((x, y, d, colour, flag))
            extents.append(tuple(box))
            fresh.append(fresh[-1] + (code == 0))
            if t == D:
                if not code:
                    end[k] = 1
                break
            d = (d + (1 if W[colour] == "R" else -1)) % 4
            end[k] = 1 + (colour + 1) % len(W)
            x += delta[d][0]
            y += delta[d][1]
        assert order == [3, 2, 1, 0] * 2
        assert box == [L - 2, R + 2, B - 2, U + 2]
        assert (x, y, d) == (X + 2, Y + 2, 0)
        assert fresh[-1] == G
        pieces = []
        t = 0
        dirs = Counter()
        extra = more = 0
        while t <= D:
            x, y, d, c, flag = values[t]
            v = t + 1
            while v <= D and values[v][4] == flag:
                v += 1
            if flag:
                assert t > 0 and v <= D and not values[v][4]
                assert (flag == 1 and ((x == 0 and d == 1) or (x == 3 and d == 3))) or (
                    flag == 2
                    and ((y == cut(x) and d == 0) or (y == cut(x) + 3 and d == 2))
                )
                assert values[v][:3] == (x + 4 * delta[d][0], y + 4 * delta[d][1], d)
                dirs[d] += 1
                extra += v - t
                more += fresh[v] - fresh[t]
            pieces.append((t, v, d, flag))
            t = v
        assert all(dirs[i] == 2 for i in range(4)) and extra == 64 and more == 32
        reads = len(pending)
        checks = external = 0
        # Ascending queue. Include all translations, even those untouched in the
        # current block, as initial-value dependencies for subsequent blocks.
        for k in pending:
            y, x = divmod(k, width)
            x += Cleft
            y += Cbottom
            xs = (x - 2,) if x < 0 else ((x + 2,) if x >= 4 else (x - 2, x + 2))
            ys = (
                (y - 2,)
                if y < cut(x)
                else ((y + 2,) if y >= cut(x) + 4 else (y - 2, y + 2))
            )
            for a in xs:
                for b in ys:
                    checks += 1
                    if Cleft <= a <= Cright and Cbottom <= b <= Ctop:
                        image = key(a, b)
                        add(image)
                        after = end[image]
                    else:
                        external += 1
                        after = 0
                    assert old[k] == after, (x, y, old[k], a, b, after)
        print(
            "Six-letter closure",
            reads,
            "direct sites",
            len(pending),
            "dependencies",
            checks,
            "comparisons",
            external,
            "outside",
            file=sys.stderr,
        )
        old.close()
        end.close()
        seen.close()
        self.values, self.fresh, self.extents, self.pieces = (
            values,
            fresh,
            extents,
            pieces,
        )

    def query(self, t):
        n = block(t)
        q = t - clock(n)
        inc = 0
        for a, b, heading, zone_id in self.pieces:
            m = n + 1 if zone_id else 1
            span = (b - a) * m
            if q >= span:
                q -= span
                inc += m * (self.fresh[b] - self.fresh[a])
                continue
            rep, index = divmod(q, b - a)
            x, y, d, c, flag = self.values[a + index]
            xmove = 2 * n * (-1 if x < 0 else 1)
            ymove = 2 * n * (-1 if y < cut(x) else 1)
            if zone_id == 1:
                xmove = (-2 * n + 4 * rep) * delta[heading][0]
            if zone_id == 2:
                ymove = (-2 * n + 4 * rep) * delta[heading][1]
            inc += rep * (self.fresh[b] - self.fresh[a])
            inc += self.fresh[a + index + 1] - self.fresh[a]
            l, r, bottom, u = self.extents[a + index]
            return dict(
                t=t,
                x=x + xmove,
                y=y + ymove,
                d=d,
                read=c,
                area=area(n) + inc,
                west=l - 2 * n,
                east=r + 2 * n,
                south=bottom - 2 * n,
                north=u + 2 * n,
                block=n,
            )
        raise RuntimeError("bad index")


if __name__ == "__main__":
    proof = Certificate()
    for p in ("moves.csv", "laps.csv"):
        with (HERE / p).open() as f:
            rows = list(csv.DictReader(f))
            for r in rows:
                result = proof.query(int(r["t"]))
                assert all(result[k] == int(r[k]) for k in result if k in r), (
                    result,
                    r,
                )
            print("Direct comparison", p, len(rows), "matched", file=sys.stderr)
    if len(sys.argv) > 1:
        times = list(map(int, sys.argv[1:]))
    else:
        times = sorted(
            {
                T0,
                clock(1),
                clock(2),
                137220849664,
                137221533124,
                137268718916,
                10**12,
                2 * 10**12,
                10**13,
                10**15,
            }
        )
    results = [proof.query(t) for t in times]
    w = csv.DictWriter(sys.stdout, fieldnames=list(results[0]), lineterminator="\n")
    w.writeheader()
    w.writerows(results)
