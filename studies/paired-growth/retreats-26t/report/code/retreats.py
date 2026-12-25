"""Export only the initial digits queried by each unedited replay."""

import csv, struct, sys, json
from pathlib import Path

sys.path.insert(0, "report/witness")
from chain import ix, ring, home, dist, require, HOME
from analogues import KEYS


def main():
    path = Path("report")
    with (path / "data/translated.csv").open() as f:
        ends = sorted({int(r[k]) for r in csv.DictReader(f) for k in KEYS if int(r[k])})
    data = (path / "witness/analogues.bin").read_bytes()
    out = []
    with (path / "data/analogues.csv").open() as f:
        for r in csv.DictReader(f):
            if r["failed"] != "1" or int(r["delta"]) <= 0:
                continue
            t, u = int(r["home"]), int(r["end"])
            off = ends.index(u) * 20072
            require(struct.unpack_from("<Q", data, off)[0] == t)
            x, y, k = int(r["x"]), int(r["y"]), int(r["rotation"])
            z = x + (k == 0) - (k == 2), y + (k == 3) - (k == 1), k
            initial = bytearray(data[off + 8 : off + 20072])
            d = initial.copy()
            tr = home(d)
            old = ring(initial, z)
            final = ring(d, z)
            sites = {p[:2] for p in tr + old}
            d = initial.copy()
            events = []
            was = False
            for j, (i, l, h, c) in enumerate(tr):
                d[ix(i, l)] = (c + 1) % 10
                if c not in (0, 4):
                    continue
                b = ring(d, z)
                sites.update(p[:2] for p in b)
                now = HOME in b
                if now != was:
                    events.append([j, i, l, h, c, "join" if now else "cut"])
                was = now
            out.append(
                dict(
                    start=t,
                    end=u,
                    marker=z,
                    initial=[[i, j, initial[ix(i, j)]] for i, j in sorted(sites)],
                    before=min(map(dist, old)),
                    after=min(map(dist, final)),
                    changes=events,
                    loop=final,
                )
            )
            print(t, z, len(sites), "sites", len(old), len(final), events)
    dest = path / "witness/retreats.json"
    raw = json.dumps(out, separators=(",", ":")) + "\n"
    if "--check" in sys.argv:
        require(dest.read_text() == raw)
    else:
        dest.write_text(raw)


if __name__ == "__main__":
    main()
