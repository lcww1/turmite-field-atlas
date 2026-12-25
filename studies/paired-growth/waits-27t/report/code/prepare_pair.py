"""Recover the complete preparation trip, including all reads and both endpoints."""

import samples, sys, struct
from waits import *
from guards import cuts, scans, read, R, digitfield
from detour import step

T = 26738158958220
FROM = 26730000000000
W = Path("report/witness")


def recover(live):
    samples.LIVE = live
    r = next(
        x
        for x in (scans() if live else samples.records("report/raw/walk"))
        if x["t"] == FROM
    )
    t, _ = cuts(R, r)
    data = samples.extract(((t, FROM), [T]))[T]
    k = struct.unpack_from("<Q", data)[0]
    d = bytearray(data[8:])
    need(k + len(home(d)) == T)
    dest = W / "preparation.bin"
    if dest.exists():
        need(dest.read_bytes() == bytes(d))
    else:
        dest.write_bytes(d)
    return d


def inspect(d):
    f = d.copy()
    tr = home(f)
    need([p[:3] for p in tr] == chain.ring(d, chain.HOME))
    print(T, T + len(tr), len(tr), T % 8)
    a = [(47, y) for y in (11, 10, 9)]
    watches = [
        tuple(map(int, (r["t"], r["x"], r["y"], r["h"], r["read"])))
        for r in read(
            "work/run/walk.links" if "--live" in sys.argv else "report/raw/walk.links"
        )
        if int(r["t"]) < T + len(tr) and (int(r["x"]), int(r["y"])) in a
    ]
    got = [(T + j, *p) for j, p in enumerate(tr) if p[:2] in a]
    need(
        watches
        == got
        == [(T + 238, 47, 11, 2, 9), (T + 241, 47, 10, 1, 9), (T + 242, 47, 9, 2, 9)]
    )
    need(all(d[ix(*p)] == 9 and f[ix(*p)] == 0 for p in a))
    print(got)
    for z in [(47, 10, 3), (47, 9, 0), (47, 10, 1), (47, 11, 2), (47, 9, 2)]:
        before = chain.ring(d, z)
        after = chain.ring(f, z)
        print(z, len(before), len(after), min(map(chain.dist, after)), after[:5])
        if z in ((47, 10, 3), (47, 9, 0)):
            need(before == after)
    save(
        "preparation.csv",
        [
            dict(clock=T + i, x=x, y=y, h=h, read=c, turn=R[c])
            for i, (x, y, h, c) in enumerate(tr)
        ],
    )
    return f


if __name__ == "__main__":
    d = recover("--live" in sys.argv)
    inspect(d)
