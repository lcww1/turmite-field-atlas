"""Check the two arcs of a shared circuit at the first separation home."""

from prospective28 import *
from waits import chain, home, integer
from collections import defaultdict
from observe import R, save
from history27 import fetch
from guards import advance, colour
import csv


def poses(r):
    x, y, k = key(r)
    dx, dy = D[k]
    return (x + dx, y + dy, k), (x - dx, y - dy, k)


def trace(m, d):
    z, w = poses(m)
    before = chain.ring(d, z)
    need(w in before)
    i = before.index(w)
    first, second = before[:i], before[i:]
    f = d.copy()
    tr = home(f)
    need(m["home"] + len(tr) == m["end"])
    path = [p[:3] for p in tr]
    need(path == chain.ring(d, chain.HOME))
    hit = z in path
    need((w in path) == hit == bool(m["matched"]))
    after1 = chain.ring(f, z)
    after2 = chain.ring(f, w)
    need(set(after1).isdisjoint(after2))
    level = int(colour(z, d) == colour(chain.HOME, d))
    need(colour(z, d) == colour(w, d) and level == int(hit))
    need(colour(z, f) == colour(w, f) == colour(chain.HOME, f))
    x, y, k = key(m)
    dx, dy = D[k]
    need(d[ix(x, y)] == d[ix(x - dx, y - dy)] and f[ix(x, y)] == f[ix(x - dx, y - dy)])

    def changed(ps):
        return {p[:2] for p in ps if R[d[ix(*p[:2])]] != R[f[ix(*p[:2])]]}

    a = changed(first)
    b = changed(second)
    need(a and b)
    need(hit or not a & b)
    need(hit or all(d[ix(*p)] in (0, 4) and f[ix(*p)] == d[ix(*p)] + 1 for p in a | b))
    switches = [(j, p[:2]) for j, p in enumerate(tr) if p[-1] in (0, 4)]
    counter = Counter(p for j, p in switches)
    need(all(counter[p] == 1 for p in a | b))
    common = a & b
    if common:
        need(hit and all(sum(p[:2] == q for p in path) == 2 for q in common))
    # Stitch the changed edges of the shared circuit to their next old
    # pose. Stop on the first such pose, never using either new minimum.
    index = {p: k for k, p in enumerate(before)}
    spans = []
    for j, p in enumerate(before):
        if p[:2] not in a | b:
            continue
        q = p
        for n in range(1, 40129):
            q = advance(q, f[ix(*q[:2])])
            if q in index:
                break
        need(q in index)
        spans.append((j, index[q], n))
    jump = {j: (v, n) for j, v, n in spans}

    def stitch(start):
        j = start
        seen = set()
        moves = 0
        while j not in seen:
            seen.add(j)
            j, n = jump.get(j, ((j + 1) % len(before), 1))
            moves += n
        need(j == start)
        return seen, moves

    l, n = stitch(0)
    r, h = stitch(i)
    need(l.isdisjoint(r) and n == len(after1) and h == len(after2))

    def txt(xs):
        return " ".join(f"{x}/{y}" for x, y in sorted(xs))

    if len(a | b) == 1:
        need(len(common) == 1 and len(spans) == 2 and all(k == 1 for j, u, k in spans))
        need(len(before) == len(after1) + len(after2))
    return m | dict(
        length=len(tr),
        level_before=level,
        level_after=1,
        old=len(before),
        pq=i,
        qp=len(before) - i,
        pq_changes=len(a),
        qp_changes=len(b),
        distinct=len(a | b),
        common=len(common),
        pq_sites=txt(a),
        qp_sites=txt(b),
        both_sites=txt(common),
        after_p=len(after1),
        after_q=len(after2),
        all_switches=len(switches),
        bridges=str(spans),
    )


def descr(rows, name):
    print(
        name,
        len(rows),
        Counter((q["matched"], bool(q["common"]), q["distinct"] == 1) for q in rows),
    )
    for r in rows:
        if not r["matched"] or r["distinct"] == 1:
            print(
                r["group"],
                r["trial"],
                r["home"],
                r["matched"],
                r["distinct"],
                r["pq_sites"],
                r["qp_sites"],
                r["after_p"],
                r["after_q"],
            )


def extract(old):
    import waits

    out = []
    buf = []
    for k in ["21", "22", "23", "24", "old", "new"]:
        src = (
            old / "reference" / ("archive-" + k)
            if k.isdigit()
            else old / ("reference" if k == "old" else "data")
        )
        ev = defaultdict(list)
        for r in read(old / "data" / (k + "-encounters.csv")):
            ev[int(r["trial"])].append(integer(r))
        for i, r, f, *_ in waits.catalog(src):
            events = ev[i]
            if not events or events[0]["together"] == 0:
                continue
            q = next(
                (e for e in events if e["together"] and not e["next_together"]), None
            )
            if not q:
                continue
            t = q["end"]
            piece = fetch((r["after_open"], f, [t]))[t]
            need(struct.unpack_from("<Q", piece)[0] == q["home"])
            buf.append(piece[8:])
            out.append(
                dict(
                    group=k,
                    trial=i,
                    x=r["x"],
                    y=r["y"],
                    rotation=r["rotation"],
                    home=q["home"],
                    end=t,
                    matched=int(q["mask"] == 3),
                )
            )
    need(len(out) == 24)
    (LOCK / "arc-history.bin").write_bytes(b"".join(buf))
    with (LOCK / "arc-history.csv").open("w") as f:
        z = csv.DictWriter(f, fieldnames=out[0], lineterminator="\n")
        z.writeheader()
        z.writerows(out)


def prior():
    data = (LOCK / "arc-history.bin").read_bytes()
    rows = []
    for j, r in enumerate(read(LOCK / "arc-history.csv")):
        m = {k: int(s) if k != "group" else s for k, s in r.items()}
        rows.append(trace(m, bytearray(data[j * 20064 : (j + 1) * 20064])))
    need(len(rows) * 20064 == len(data))
    return rows


if __name__ == "__main__":
    if "--extract" in sys.argv:
        extract(Path(sys.argv[-1]))
    rows = prior()
    descr(rows, "previous")
    save("earlier-arcs.csv", rows)
