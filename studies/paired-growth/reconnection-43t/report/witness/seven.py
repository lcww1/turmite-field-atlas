"""Check count intervals and every change to the seven-site turn pattern.
Run in report/witness or in a directory containing the two CSV files.
"""

import csv
from collections import Counter
from itertools import combinations, groupby
from pathlib import Path
from feeding import require, ix, home
from outward import sources, ring, MARK

P = Path(__file__).resolve().parent
DATA = P.parent / "data" if (P.parent / "data/local-events.csv").is_file() else P
CYCLE = [
    MARK,
    (47, 10, 3),
    (47, 9, 2),
    (46, 9, 3),
    (46, 8, 2),
    (47, 8, 1),
    (47, 9, 0),
    (48, 9, 1),
]
SITES = list(dict.fromkeys(z[:2] for z in CYCLE))


def rows(name):
    with (DATA / name).open() as f:
        return [{k: int(v) for k, v in r.items()} for r in csv.DictReader(f)]


def left(c):
    return 1 <= c % 10 <= 4


def verify():
    goal = dict(sources())["both"]
    home(goal)
    require(ring(goal, MARK) == CYCLE)
    desired = [left(goal[ix(*p)]) for p in SITES]
    require(desired == [True, True, False, True, True, True, True])
    events = rows("local-events.csv")
    blocks = rows("local-blocks.csv")
    c = [0] * 7
    history = [(0, c.copy())]
    t = 0
    i = 0

    def add(row):
        nonlocal i
        p = (row["x"], row["y"])
        j = SITES.index(p)
        require(
            row["count"] == c[j]
            and row["digit"] == c[j] % 10
            and (sum(p) - row["h"]) % 2 == 0
        )
        require(
            history[-1][0] <= row["t"]
            and row["home"] <= row["t"]
            and row["home"] % 4 == 0
        )
        c[j] += 1
        i += 1
        history.append((row["t"] + 1, c.copy()))

    for b in blocks:
        require(t == b["start"] < b["end"])
        n = i
        while i < len(events) and events[i]["t"] < b["end"]:
            require(events[i]["t"] >= t)
            add(events[i])
        require(b["replay"] == int(i > n))
        require(c == [b[f"n{x}_{y}"] for x, y in SITES])
        t = b["end"]
    require(i == len(events))

    def wrong(cs):
        return {j for j, a in enumerate(cs) if left(a) != desired[j]}

    intervals = []
    for j, (a, cs) in enumerate(history):
        u = history[j + 1][0] - 1 if j + 1 < len(history) else t
        require(u >= a)
        intervals.append(
            dict(
                start=a,
                through=u,
                clocks=u - a + 1,
                digits="".join(str(y % 10) for y in cs),
                wrong=len(wrong(cs)),
                upper_left_lower_right=int(left(cs[1]) and not left(cs[2])),
                lower_gate=cs[5] % 10,
            )
        )
    require(sum(ln["clocks"] for ln in intervals) == t + 1)
    groups = []
    j = 0
    at_home = [history[0][1]]
    for homeclock, items in groupby(events, key=lambda r: r["home"]):
        trip = list(items)
        require(groups == [] or groups[-1]["home"] < homeclock)
        require(j == 0 or events[j - 1]["t"] < homeclock)
        first = history[j][1]
        j += len(trip)
        # These seven digits persist until the next observed write, including
        # every intervening home. Check home at the endpoint separately.
        last = history[j][1]
        at_home.append(last)
        AB = [v for v in trip if (v["x"], v["y"]) in SITES[1:3]]
        require(len(AB) in (0, 2) and first[1] == first[2] and last[1] == last[2])
        if not AB:
            continue
        u, v = AB
        require(u["count"] == v["count"] == first[1])
        if u["y"] == 10:
            require(v["y"] == 9 and v["h"] == 2 and v["t"] == u["t"] + 1)
            require(u["h"] == (3 if left(u["digit"]) else 1))
            via = "south"
        else:
            require(
                u["y"] == 9 and u["h"] == 0 and v["y"] == 10 and v["t"] == u["t"] + 3
            )
            via = "west" if left(u["digit"]) else "east"
            require(v["h"] == (1 if via == "west" else 3))
            # From the lower northbound arrival the only length-three path
            # to the upper arrival goes round the corresponding adjacent square.
        groups.append(
            dict(
                home=homeclock,
                first=u["t"],
                second=v["t"],
                read=u["digit"],
                via=via,
                after=last[1],
            )
        )

    def minimum(states):
        constraints = list(map(wrong, states))
        for n in range(1, 8):
            ok = [
                z
                for z in combinations(range(7), n)
                if all(set(z) & q for q in constraints)
            ]
            if ok:
                return ok
        return []

    hmin = minimum(at_home)
    allmin = minimum(c for a, c in history)
    require(hmin == [(1, 2)] and (1, 2, 5) in allmin)
    require(
        all(
            not s["upper_left_lower_right"] or not left(s["lower_gate"])
            for s in intervals
        )
    )
    print(
        "Through",
        t,
        "blocks",
        len(blocks),
        "replayed",
        sum(q["replay"] for q in blocks),
        "writes",
        i,
        "home groups",
        len(at_home) - 1,
    )
    print(
        "Pair",
        Counter(z["via"] for z in groups),
        "first/last",
        groups[0]["first"],
        groups[-1]["second"],
    )
    print("Minimum inconsistent subsets (indices)", hmin, allmin)
    print(
        "A left, B right at",
        [
            (s["start"], s["through"], s["lower_gate"])
            for s in intervals
            if s["upper_left_lower_right"]
        ],
    )
    print(
        "Closest",
        min(r["wrong"] for r in intervals),
        sum(r["clocks"] for r in intervals if r["wrong"] == 1),
    )
    return groups, intervals


if __name__ == "__main__":
    verify()
