"""First changed departure common to the old circuit and its replacement."""

from race29 import *
from predict import price, R


def checks(base, which_set, prefix=""):
    rows = [
        numeric(r) for r in read(base / (prefix + "race.csv")) if r["pre_split"] == "1"
    ]
    trace = defaultdict(list)
    for r in read(base / (prefix + "first-trace.csv")):
        trace[ident(r)].append(numeric(r))
    raw = (base / (prefix + "first.bin")).read_bytes()
    need(len(raw) == len(rows) * 20064)
    for j, r in enumerate(rows):
        f = bytearray(raw[20064 * j : 20064 * (j + 1)])
        c = f.copy()
        trip = home(c)
        before, after = rings(f, *poses(r)), rings(c, *poses(r))
        if mask(before):
            continue
        seq = trace[ident(r)]
        need(seq)
        for bit, (old, new) in enumerate(zip(before, after, strict=True)):
            if old == new:
                continue
            difference = next(
                i for i, (x, y, h) in enumerate(old) if R[f[ix(x, y)]] != R[c[ix(x, y)]]
            )
            x, y, h = old[difference]
            m = ix(x, y)
            need(old[: difference + 1] == new[: difference + 1])
            need((f[m], c[m], price(c[m])) in [(0, 1, 4), (4, 5, 6)])
            (w,) = [(idx, b) for idx, b in enumerate(trip) if b[:2] == (x, y)]
            offset, b = w
            need(b[2] == (h + 2) % 4 and b[3] == f[m])
            hist = Counter(ix(x, y) for x, y, h in new)
            if len(new) == 8:
                need(len(hist) == 7 and sorted(hist.values()) == [1] * 6 + [2])
                joint = next(q for q, n in hist.items() if n == 2)
                need(all(R[c[q]] != R[c[joint]] for q, n in hist.items() if n == 1))
            links = sum(
                bool(e["after"] & (1 << bit)) and not e["before"] & (1 << bit)
                for e in seq
            )
            cuts = sum(
                bool(e["before"] & (1 << bit)) and not e["after"] & (1 << bit)
                for e in seq
            )
            need(links - cuts == bool(mask(after) & (1 << bit)))
            yield dict(
                source=which_set,
                group=r["group"],
                trial=r["trial"],
                strict=r["strict"],
                target="PQ"[bit],
                old=len(old),
                new=len(new),
                first=r["first_clock"],
                departure=r["first_clock"] - len(trip) + offset,
                prefix=difference,
                x=x,
                y=y,
                heading=h,
                actual=b[2],
                read=f[m],
                written=c[m],
                visits=price(c[m]),
                links=links,
                cuts=cuts,
                retained=links - cuts,
                outer=sum(n == 1 for n in hist.values()),
                resets=sum(n == 1 and c[k] in (1, 5) for k, n in hist.items()),
                won=int(r["solo"] == (1 if bit == 0 else -1)) if r["solo"] else "",
            )


def main():
    dst = Path("work/preview") if "--live" in sys.argv else P
    out = (
        list(checks(LOCK / "last", "prior"))
        + list(checks(dst, "new"))
        + list(checks(dst, "control", "control-"))
        + list(checks(dst / "longer", "follow-up"))
    )
    print(Counter((r["source"], r["written"]) for r in out))
    dump(dst, "reset-sites", out)


if __name__ == "__main__":
    main()
