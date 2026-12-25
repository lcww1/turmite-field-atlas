"""Recover all A and B departures through the preparation trip. The
start and end of each omitted interval agree in both cumulative counts."""

from observe import *
from concurrent.futures import ThreadPoolExecutor
import subprocess
from waits import chain, home, ix

T = 26738158958220
RDIR = Path("report/reference/ten")
W = Path("report/witness")
V = [(47, 10), (47, 9)]


def tally(data):
    return [struct.unpack_from("<QQ", data, ix(*z) * 16) for z in V]


def keep(path, data):
    if path.exists():
        need(data == path.read_bytes(), path)
    else:
        path.write_bytes(data)


def extract():
    RDIR.mkdir(exist_ok=True)
    for n, base in [
        (7, 665),
        (10, 938),
        (11, 1066),
        (23, 2276),
        (24, 2361),
        (27, 2673),
    ]:
        prefix = (
            next(Path("..").glob(f"access-{n}T-*/report/raw/walk.csv")).with_suffix("")
            if n < 27
            else Path("work/run/walk")
        )
        pick = [
            r
            for r in records(prefix)
            if r["kind"] in ("C", "I") and r["t"] // 10**10 in (base, base + 1)
        ]
        need(len(pick) == 2)
        data = bytearray()
        for i, r in enumerate(pick):
            need(r["len"] == 321024 and r["t"] == (base + i) * 10**10)
            with r["src"].open("rb") as f:
                f.seek(r["off"])
                block = f.read(r["len"])
            need(sum(a for a, b in struct.iter_unpack("<QQ", block)) == r["t"])
            data += struct.pack("<iii", r["x"], r["y"], r["h"]) + block
        keep(RDIR / (str(base) + ".bin"), data)


def replay(base):
    start = base * 10**10
    if not base:
        data = bytes(321024)
        p = (0, 0, 0)
        end = 10**7
    else:
        src = (RDIR / (str(base) + ".bin")).read_bytes()
        p = struct.unpack_from("<iii", src)
        data = src[12:321036]
        end = start + 10**10
    a = f"{start} {end} {p[0]} {p[1]} {p[2]}\n".encode() + data
    cache = Path(
        "work/ten-"
        + hashlib.sha256(Path("report/code/ten.cpp").read_bytes() + a).hexdigest()
    )
    if not cache.exists():
        cache.write_bytes(
            subprocess.check_output(["nice", "-n", "18", "work/ten"], input=a)
        )
    out = cache.read_bytes()
    last = out[-321032:-8]
    if base:
        x, y, h = struct.unpack_from("<iii", src, 321036)
        need(last == src[321048:] and struct.unpack("<ii", out[-8:]) == (ix(x, y), h))
    raw = out[:-321032]
    need(len(raw) % 20080 == 0 and len(raw) > 0)
    print(base, tally(data), tally(last), flush=True)
    return tally(data), tally(last), raw


def describe(raw):
    rows = []
    history = [(0, 0)] * 2
    for j in range(0, len(raw), 20080):
        t, u = struct.unpack_from("<QQ", raw, j)
        d = bytearray(raw[j + 16 : j + 20080])
        if t == T:
            need(d == (W / "preparation.bin").read_bytes())
        f = d.copy()
        path = home(f)
        need(t + len(path) == u and [p[:3] for p in path] == chain.ring(d, chain.HOME))
        hits = []
        for i, (x, y, h, c) in enumerate(path):
            if (x, y) not in V:
                continue
            k = V.index((x, y))
            cnt, stamp = history[k]
            need(c == cnt % 10 and stamp <= t + i)
            history[k] = (cnt + 1, t + i + 1)
            hits.append((t + i, k, h, c))
        need(hits)
        rows.append(
            dict(
                home=t,
                end=u,
                length=len(path),
                phase=t % 8,
                events=" ".join(
                    f"{clock}/{'AB'[k]}/{'NESW'[h]}/{c}" for clock, k, h, c in hits
                ),
                before="".join(str(d[ix(*q)]) for q in V),
                after="".join(str(f[ix(*q)]) for q in V),
                west_before="".join(str(d[ix(46, y)]) for y in (9, 10)),
                west_after="".join(str(f[ix(46, y)]) for y in (9, 10)),
                east_before=len(chain.ring(d, (47, 10, 1))),
                east_after=len(chain.ring(f, (47, 10, 1))),
            )
        )
    need(history == [(10, T + 242), (10, T + 243)])
    unequal = Counter()
    for n, r in enumerate(rows):
        need(r["before"] == str(n) * 2 and r["after"] == str((n + 1) % 10) * 2)
        x, y = [s.split("/") for s in r["events"].split()]
        gap = int(y[0]) - int(x[0])
        need((x[1], y[1], gap) in (("A", "B", 1), ("B", "A", 3)))
        unequal[gap] += 1
    need(unequal == {1: 4, 3: 6})
    print(
        "Unequal states",
        sum(k * v for k, v in unequal.items()),
        "in",
        len(rows),
        "trips",
    )
    return rows


if __name__ == "__main__":
    if "--extract" in sys.argv:
        extract()
    pieces = []
    counts = [(0, 0)] * 2
    with ThreadPoolExecutor(max_workers=2) as pool:
        for before, after, raw in pool.map(
            replay, [0, 665, 938, 1066, 2276, 2361, 2673]
        ):
            need(counts == before, counts, before)
            counts = after
            pieces.append(raw)
    buf = b"".join(pieces)
    keep(W / "ten.bin", buf)
    rows = describe(buf)
    if (P / "pair-history.csv").exists():
        need(
            read(P / "pair-history.csv")
            == [{k: str(x) for k, x in r.items()} for r in rows]
        )
    else:
        save("pair-history.csv", rows)
    print(len(rows), "trips", counts)
