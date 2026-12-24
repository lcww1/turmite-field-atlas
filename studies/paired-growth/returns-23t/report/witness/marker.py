"""Physical departures and frozen route changes in the switch trip."""

from feeding import *

T = 21519554591844
MARK = (48, 10, 0)
CENTRE = (44, 0, 2)


def route(f, p=HOME):
    path = []
    while True:
        path.append(p)
        x, y, h = p
        c = f[ix(x, y)]
        h = (h + (-1 if 1 <= c <= 4 else 1)) % 4
        p = x + (h == 1) - (h == 3), y + (h == 0) - (h == 2), h
        if p == path[0]:
            return path
        require(len(path) < 40128)


def events(first):
    prev = route(first)
    tr = home(first.copy())
    changes = []
    for i, (x, y, h, c) in enumerate(tr):
        k = ix(x, y)
        require(first[k] == c)
        first[k] = (c + 1) % 10
        if c in (0, 4):
            nxt = route(first)
            if (MARK in nxt) != (MARK in prev):
                changes.append(
                    (
                        i,
                        x,
                        y,
                        h,
                        c,
                        len(prev),
                        len(nxt),
                        nxt.index(MARK) if MARK in nxt else None,
                    )
                )
            prev = nxt
    return changes


def verify_all():
    import csv

    clocks = list(map(int, (P / "prior-guards.txt").read_text().split()))
    raw = (P / "prior-guards.bin").read_bytes()
    windows = list(csv.DictReader((P / "prior-marker.csv").open()))
    for t in sorted(set(int(r["home"]) for r in windows)):
        i = clocks.index(t) * 20064
        f = bytearray(raw[i : i + 20064])
        path = home(f.copy())
        hit = any(p[:3] == MARK for p in path)
        changes = events(f)
        w = [r for r in windows if int(r["home"]) == t]
        require(len(w) == sum(r[-1] is not None for r in changes))
        for r in w:
            j = next(
                k for k, row in enumerate(changes) if row[0] + t == int(r["opening"])
            )
            v = changes[j]
            require(
                v[1:]
                == tuple(
                    int(r[k])
                    for k in (
                        "x",
                        "y",
                        "h",
                        "digit",
                        "previous",
                        "expanded",
                        "projected_offset",
                    )
                )
            )
            require(
                (str(changes[j + 1][0] - v[0]) if j + 1 < len(changes) else "")
                == r["duration"]
            )
            require(int(r["physical"]) == hit and int(r["trip"]) == len(path))
        print(
            t, "physical marker", hit, "projected windows", [z["duration"] for z in w]
        )


def check():
    first = field(T)
    prev = route(first)
    actual = first.copy()
    tr = home(actual)
    require(prev == [r[:3] for r in tr] and len(tr) == 348)
    require(MARK not in prev and CENTRE not in prev)
    require(len(route(first, MARK)) == 812)
    changes = events(first)
    require(actual == first)
    require(
        changes
        == [
            (146, 43, 5, 2, 0, 488, 1300, 312),
            (147, 42, 5, 3, 4, 1300, 484, None),
            (201, 43, -6, 1, 0, 456, 1272, 368),
            (204, 42, -6, 0, 4, 1272, 452, None),
        ]
    )
    return changes


if __name__ == "__main__":
    print("Marker absent from all 348 physical departures. Frozen marker changes")
    for k, *row in check():
        print(T + k, *row)
    verify_all()
