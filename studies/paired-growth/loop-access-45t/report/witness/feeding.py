"""Two measured home boards and controlled strip replacements. Standard library only."""

from pathlib import Path
from collections import Counter
import json

P = Path(__file__).resolve().parent
HOME = (0, 0, 0)
FIRST = 20019360112472
BASE = 20061615112752
EDITS = json.loads((P / "edits.json").read_text())


def require(ok, *message):
    if not ok:
        raise ValueError(message)


def ix(x, y):
    require(-55 <= x <= 76 and -76 <= y <= 75, "bounds", x, y)
    return 132 * (y + 76) + 55 + x


def home(f):
    p = HOME
    events = []
    while True:
        x, y, h = p
        i = ix(x, y)
        c = f[i]
        events.append((*p, c))
        f[i] = (c + 1) % 10
        h = (h + (-1 if 1 <= c <= 4 else 1)) % 4
        p = x + (h == 1) - (h == 3), y + (h == 0) - (h == 2), h
        if p == HOME:
            return events
        require(len(events) < 40128, "no return")


def supplied(group=76, n=12):
    # Offset (-1,3) is the first inlet in the local experiment.
    f = bytearray((P / "strip-source.bin").read_bytes())
    top = group < 104

    def world(x, y):
        return (
            (-5 + 2 * (group - 76) + (x + 1), 49 + y - 3)
            if top
            else (50 + y - 3, 41 - 2 * (group - 133) - (x + 1))
        )

    d = {}
    log = []
    for j in range(n):
        x, y, h = -1 + 2 * (j // 6), 3, 0
        run = []
        while y >= 3:
            k = ix(*world(x, y))
            c = f[k]
            f[k] = (c + 1) % 10
            d.setdefault((x, y), c)
            run.append((x, y, h, c))
            h = (h + (-1 if 1 <= c <= 4 else 1)) % 4
            x += (h == 1) - (h == 3)
            y += (h == 0) - (h == 2)
            require(len(run) < 2000)
        if group in (76, 133):
            require((x, y, h) == (-2 - 2 * (j // 6), 2, 2), "landing")
        log.append(run)
    return d, log


def field(clock=BASE, patch=(), strip=None):
    f = bytearray((P / (str(clock) + ".bin")).read_bytes())
    require(len(f) == 20064 and max(f) < 10)
    for x, y, old, new in patch:
        require(0 <= y < 3 and old != new and 0 <= new <= 9, "patch")
        for yy in (y, -y - 1):
            require(f[ix(x, yy)] == old)
            f[ix(x, yy)] = new
    if strip:
        for (x, y), digit in strip.items():
            require(y >= 3)
            f[ix(x, y)] = f[ix(x, -1 - y)] = digit
    return f


def projection(events, y=3):
    return [r for r in events if r[1] >= y]


def lower(events):
    return [r for r in events if -3 <= r[1] <= 2]


def crossing(events, row=3):
    segment = projection(events, row)
    if not segment:
        return None, None
    at = events.index(segment[0])
    require(events[at : at + len(segment)] == segment, "extra visits")
    return segment[0][:3], events[at + len(segment)][:3]


def compare():
    strip, expect = supplied()
    for g in [*range(67, 91), *range(132, 141)]:
        require(supplied(g) == (strip, expect), "strip mismatch", g)
    a = field(FIRST)
    for _ in range(6):
        events = home(a)
        require(
            len(events) == 28 and crossing(events, 2) == ((0, 2, 0), (-1, 1, 2)),
            "first example",
        )
    require(len(home(a)) == 4)
    fields = [
        field(),
        field(strip=strip),
        field(patch=EDITS["7"]),
        field(patch=EDITS["7"], strip=strip),
        field(patch=EDITS["12"], strip=strip),
    ]
    results = []
    for i in range(12):
        visits = [home(f) if k == 4 or i < 7 else [] for k, f in enumerate(fields)]
        a, b, c, d, e = visits
        if i < 6:
            require(
                crossing(a) == ((-1, 3, 0), (-2, 2, 2)) and crossing(c) == crossing(a)
            )
            require(lower(a) == lower(b) and lower(c) == lower(d), "interior")
            require(
                projection(a) == projection(c) and projection(b) == expect[i],
                "exterior",
            )
        if i == 6:
            require(len(a) == len(b) == 4 and not projection(a) and not projection(b))
            require(
                [q[:3] for q in c if q[1:3] == (3, 0)] == [(1, 3, 0), (3, 3, 0)]
                and [q[:3] for q in c if q[1:3] == (2, 2)] == [(2, 2, 2), (6, 2, 2)]
            )
            require(crossing(d) == ((1, 3, 0), (-4, 2, 2)))
        if i <= 6:
            require(projection(d) == expect[i], i)
        require(projection(e) == expect[i], i)
        results.append(visits)
    return results


if __name__ == "__main__":
    rows = compare()
    for n, k in enumerate(
        ["measured", "strip only", "interior only", "both", "twelve"]
    ):
        print(k, [len(v[n]) for v in rows if v[n]])
    print("33 strips matched through twelve passages.")
