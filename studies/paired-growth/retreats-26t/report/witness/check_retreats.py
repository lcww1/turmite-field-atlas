"""RLLLLRRRRR. Read the adjacent JSON file. No installation or network needed.
Every accessed cell must be supplied, even if its digit is zero.
Headings 0,1,2,3 mean north,east,south,west. The event clock precedes the write.
"""

import json
from pathlib import Path

H = (0, 0, 0)


def check(ok):
    if not ok:
        raise ValueError("Mismatch")


def step(p, c):
    x, y, h = p
    h = (h + (-1 if "RLLLLRRRRR"[c] == "L" else 1)) % 4
    return x + (h == 1) - (h == 3), y + (h == 0) - (h == 2), h


def radius(path):
    return min(max(abs(x), y, -1 - y) for x, y, h in path)


def replay(case):
    f = {(x, y): v for x, y, v in case["initial"]}
    check(len(f) == len(case["initial"]) and all(0 <= v < 10 for v in f.values()))
    used = set()

    def read(p):
        used.add(p[:2])
        return f[p[:2]]

    z = tuple(case["marker"])

    def frozen():
        p = z
        path = []
        while True:
            path.append(p)
            p = step(p, read(p))
            if p == z:
                return path
            check(len(path) < 2 * len(f))

    initial = frozen()
    check(H not in initial)
    p = H
    events = []
    old = False
    n = case["end"] - case["start"]
    for j in range(n):
        check(p != z and (j == 0 or p != H))
        c = read(p)
        f[p[:2]] = (c + 1) % 10
        if c in (0, 4):
            new = H in frozen()
            if new != old:
                events.append([j, *p, c, "join" if new else "cut"])
            old = new
        p = step(p, c)
    last = frozen()
    check(p == H and H not in last and used == set(f))
    check(events == case["changes"] and events and not old)
    check(len(last) == 8 and last == list(map(tuple, case["loop"])))
    check(radius(initial) == case["before"] < case["after"] == radius(last))
    print(case["start"], z, n, "moves. Radius", radius(initial), "to", radius(last))
    for j, x, y, h, c, what in events:
        print(" ", what, case["start"] + j, "offset", j, (x, y, h), "read", c)


if __name__ == "__main__":
    for case in json.loads(Path(__file__).with_name("retreats.json").read_text()):
        replay(case)
