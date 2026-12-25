"""Direct check of every saved trip with a relevant switch or physical visit."""

import csv, sys
from pathlib import Path
from collections import Counter
from feeding import require, ix, home, HOME, P

MARK = (48, 10, 0)
CENTRE = (44, 0, 2)
TARGETS = [("marker", MARK, 1), ("centre", CENTRE, 2), ("western", (-45,46,3), 4)]


def dist(p):
    x, y, h = p
    return max(abs(x), y, -1 - y)


def ring(f, z):
    p = z
    out = []
    while True:
        out.append(p)
        x, y, h = p
        c = f[ix(x, y)]
        h = (h + (-1 if 1 <= c <= 4 else 1)) % 4
        p = x + (h == 1) - (h == 3), y + (h == 0) - (h == 2), h
        if p == z:
            return out
        require(len(out) < 40128)


def frames():
    with (P / "moments.bin").open("rb") as stream:
        for t, u, which in csv.reader((P / "moments.csv").open()):
            d = bytearray(stream.read(20064))
            require(len(d) == 20064 and max(d) <= 9)
            yield int(t), int(u), int(which), d
        require(stream.read(1) == b"")


def analyse(boards, strict=True):
    previous = {}
    entries = []
    steps = []
    for t, u, which, d in boards:
        final = d.copy()
        tr = home(final)
        poses = [r[:3] for r in tr]
        require(poses == ring(d, HOME) and t + len(tr) == u, "home", t)
        for name, target, mask in TARGETS:
            if not which & mask:
                continue
            f = d.copy()
            a = ring(f, target)
            old = a
            if name in previous and strict:
                last, v = previous[name]
                require(old == v and last <= t, "memory", t, name)
                if HOME in v:
                    require(last == t, "expected hit")
            linked = HOME in old
            require(linked == (target in poses))
            opened = lost = switches = 0
            cut = None
            lastjoin = None
            nearest = min(map(dist, a))
            for j, (x, y, h, c) in enumerate(tr):
                k = ix(x, y)
                require(f[k] == c, "read")
                f[k] = (c + 1) % 10
                if c not in (0, 4):
                    continue
                switches += 1
                b = ring(f, target)
                if a == b:
                    continue
                here = x, y, h
                was = HOME in a
                now = HOME in b
                require(was or now, "disconnected change", t, j, here)
                if not was:
                    opened += 1
                    lastjoin = t + j
                    action = "join"
                elif not now:
                    lost += 1
                    cut = here
                    require(any(q[:2] == here[:2] for q in b))
                    action = "cut"
                else:
                    action = "reroute"
                if was != now:
                    steps.append(
                        dict(
                            target=name,
                            home=t,
                            clock=t + j,
                            offset=j,
                            site=here,
                            read=c,
                            event=action,
                            site_radius=dist(here),
                            before=len(a),
                            after=len(b),
                            radius_before=min(map(dist, a)),
                            radius_after=min(map(dist, b)),
                            home_offset=(len(b) - b.index(HOME)) % len(b)
                            if now
                            else "",
                            duration=(t + j - lastjoin)
                            if not now and lastjoin is not None
                            else "",
                        )
                    )
                a = b
            require(f == final and a == ring(final, target))
            complete = HOME in a
            far = min(map(dist, a))
            if cut and not complete:
                require(any(q[:2] == cut[:2] for q in a) and far <= dist(cut), "cut", t)
            require(opened - lost == int(complete) - int(linked))
            off = poses.index(target) if linked else None
            entry = dict(
                target=name,
                home=t,
                end=u,
                phase=t % 8,
                moves=len(tr),
                switches=switches,
                before=len(old),
                after=len(a),
                radius_before=nearest,
                radius_after=far,
                change=far - nearest,
                joins=opened,
                cuts=lost,
                entry=off if linked else "",
                read=tr[off][3] if linked else "",
                physical=int(linked),
                next_home=int(complete),
                failed=int(not linked and not complete and opened > 0),
                last_cut=cut if cut and not complete else "",
                last_cut_radius=dist(cut) if cut and not complete else "",
                last_opening=lastjoin if lastjoin is not None else "",
                outcome=("hit" if linked else "ready" if complete else "miss"),
            )
            entries.append(entry)
            previous[name] = (u, a)
    return entries, steps


def describe(e, s):
    for name, _, _ in TARGETS:
        a = [r for r in e if r["target"] == name]
        print(
            name,
            len(a),
            "trips, hits",
            [r["home"] + r["entry"] for r in a if r["physical"]],
        )
        print(
            "joins",
            sum(r["joins"] for r in a),
            "miss changes",
            Counter(r["change"] for r in a if r["failed"]),
        )


if __name__ == "__main__":
    describe(*analyse(frames()))
