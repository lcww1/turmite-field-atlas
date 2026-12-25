"""Follow the seven sites until the next change of this circuit or the solo trip."""

from race29 import *
from predict import R, price


def check(src, name, prefix):
    prior = traffic
    changes = defaultdict(list)
    for c in read(src / (prefix + "changes.csv")):
        changes[ident(c)].append(numeric(c))
    raw = (src / (prefix + "first.bin")).read_bytes()
    for i, r in enumerate(
        numeric(r) for r in read(src / (prefix + "race.csv")) if r["pre_split"] == "1"
    ):
        if r["changed_length"] != 8 or r["after_mask"] or not r["solo"]:
            continue
        m = r["change_mask"]
        t = r["first_clock"]
        c = next(
            a
            for a in changes[ident(r)]
            if a["end"] > t and (a["solo"] or a["changed"] & m)
        )
        u = c["end"]
        f = bytearray(raw[i * 20064 : (i + 1) * 20064])
        home(f)
        p = poses(r)[m - 1]
        seq = chain.ring(f, p)
        k, d = unpack(fetch((t, f, [u]))[u])
        need(k == c["home"] and seq == chain.ring(d, p))
        post = d.copy()
        tr = home(post)
        need(k + len(tr) == u)
        count = Counter(v[:2] for v in seq)
        for (x, y), n in count.items():
            j = ix(x, y)
            need(n == 1 or f[j] == d[j])
            switches = [
                k + a for a, v in enumerate(tr) if v[:2] == (x, y) and v[-1] in (0, 4)
            ]
            yield dict(
                sample=name,
                group=r["group"],
                trial=r["trial"],
                side=r["first_side"],
                solo=r["solo"],
                at=t,
                next_home=k,
                next_end=u,
                reason="solo" if c["solo"] else "change",
                x=x,
                y=y,
                heads=n,
                digit=f[j],
                cost=price(f[j]),
                traffic=prior[j],
                before=d[j],
                after=post[j],
                turn_changed=int(R[post[j]] != R[d[j]]),
                switch=switches[0] if switches else "",
            )


def main():
    dst = Path("work/preview") if "--live" in sys.argv else P
    out = (
        list(check(LOCK / "last", "prior", ""))
        + list(check(dst, "new", ""))
        + list(check(dst, "control", "control-"))
    )
    dump(dst, "eight-exits", out)
    for r in out:
        if r["turn_changed"]:
            print(
                r["sample"],
                r["trial"],
                r["x"],
                r["y"],
                r["digit"],
                r["before"],
                r["switch"],
            )


if __name__ == "__main__":
    main()
