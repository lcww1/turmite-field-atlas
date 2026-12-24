"""Verify successive complete marker orbits before and after the two physical visits."""

from return_marker import *


def run():
    w = dict(boards("guard-clocks"))
    starts = {PREP: w[PREP], **dict(boards("inner")), T: w[T], T + 1196: w[T + 1196]}

    def radius(loop):
        return min(max(abs(x), y, -1 - y) for x, y, h in loop)

    prev = None
    rows = []
    for t, d in starts.items():
        a = route(d, MARK)
        if prev is not None:
            require(prev == a, "orbit mismatch", t)
        shifts = events(d.copy())
        tr = home(d)
        b = route(d, MARK)
        row = dict(
            home=t,
            moves=len(tr),
            before=len(a),
            after=len(b),
            radius_start=radius(a),
            radius_end=radius(b),
            opened=sum(e[-1] != None for e in shifts),
            cut=sum(e[-1] == None for e in shifts),
            first_site=shifts[0][1:4] if shifts else "",
            last_site=shifts[-1][1:4] if shifts else "",
            next_connected=int(HOME in b),
            visited=int(HOME in a),
        )
        require(row["visited"] == int(any(q[:3] == MARK for q in tr)))
        prev = b
        rows.append(row)
    require(
        [r["radius_end"] for r in rows]
        == [30, 25, 24, 24, 22, 21, 18, 14, 11, 8, 1, 0, 0, 42]
    )
    require(sum(r["opened"] for r in rows) == sum(r["cut"] for r in rows) == 22)
    for r in rows:
        print(
            r["home"],
            r["before"],
            r["after"],
            r["radius_start"],
            r["radius_end"],
            r["opened"],
            r["cut"],
        )
    return rows


if __name__ == "__main__":
    run()
