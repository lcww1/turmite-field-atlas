"""Check the packaged results without changing data, unless --emit was requested."""

from stretch import *
from gain import Returns, counts
from layouts import Families
import forty, io, sys, hashlib
from collections import Counter
import survey, new20

WRITE = sys.argv[1:] == ["--emit"]


def export(relative, txt):
    p = ROOT / relative
    if WRITE:
        p.parent.mkdir(exist_ok=True, parents=True)
        p.write_text(txt)
    else:
        assert p.read_text() == txt, p.name


def tab(name, rows):
    buf = io.StringIO()
    out = csv.DictWriter(buf, list(rows[0]), lineterminator="\n")
    out.writeheader()
    out.writerows(rows)
    export("data/" + name + ".csv", buf.getvalue())


class Fixed(Routes):
    """Retrospective endings for the two remaining period 360 and 568 records."""

    def __init__(self, p):
        w, t, r, _, rows = OBS[p]
        if p == 360:
            table, self.edges = build("first")
            self.edges += cap(table, 61, 5, 5, rows[12:], 1150)
        elif p == 568:
            table, self.edges = reconnect()
            self.edges += cap(table, 16, 6, 2, rows[8:], 1150)
        else:
            raise ValueError(p)
        labels = defaultdict(list)
        self.adj = defaultdict(list)
        for i, e in enumerate(self.edges):
            check_edge(e, table, w[: max(r) + 1])
            u, v, a, b, dx, m, row = e
            for z, k in labels[u, signs(row)]:
                assert (not m and a < z) or (not k and z < a)
            labels[u, signs(row)].append((a, m))
            self.adj[u].append(i)


def verify_matches():
    rows = []

    def match(pp, method, cut, i, n, se):
        w, t, r = read(pp)
        lines = pp.read_text().splitlines()
        _, limit, p, dx, dy, *_ = lines[0].split()
        a, b, c, d, checks = lines[1].split()
        assert 0 <= i < n and 0 <= cut < len(t)
        assert (
            se["rule"] == w
            and se["turns"] == t[cut:] + t[:cut]
            and se["reads"] == r[cut:] + r[:cut]
        )
        four.check(se, 5) if se["drift"] == [4, -4] else replay(se, 5)
        export("seeds/" + w + ".json", json.dumps(se, separators=(",", ":")) + "\n")
        rows.append(
            dict(
                rule=w,
                period=p,
                dx=dx,
                dy=dy,
                screen=limit,
                path_onset=a,
                pose_onset=b,
                read_onset=c,
                departure_onset=d,
                method=method,
                cut=cut,
                rank=i,
                orders=n,
                seed_sites=len(se["cells"]),
                max_old_colour=max(r),
            )
        )
        Routes.count.cache_clear()

    for pp in sorted((ROOT / "inputs").glob("*.proof")):
        w, t, r = read(pp)
        assert not compare(Routes("base"), w, t, r)
        g = Routes(profile(w))
        cut, i, method, se = compare(g, w, t, r)
        match(pp, method, cut, i, g.ways(len(t)), se)
    for w in primary + secondary:
        pp = ROOT / "tests" / (w + ".proof")
        if w == W1584:
            i, se = four.original()
            match(pp, "doubled pair", 550, i, 64, se)
        else:
            match(
                pp,
                "40-move pair" if w in (W1, W2) else "additional rows",
                *extra_compare(w),
            )
    for p, (w, t, r, cut, rr) in OBS.items():
        pp = ROOT / "twenty/tests" / (w + ".proof")
        if p in PATCH:
            a, b, z, u, v = PATCH[p]
            n = (b - a) // 2 - 1
            assert variant(p, n, RANK[p]) == rr
            match(
                pp,
                "separation +" + str(z),
                cut,
                RANK[p],
                2**n,
                physical(p, n, RANK[p], w),
            )
        else:
            g = Alternate() if p == 592 else Fixed(p)
            c, i, _, se = compare(g, w, t, r)
            assert c == cut
            match(
                pp,
                "alternate ending" if p == 592 else "fixed ending",
                cut,
                i,
                g.ways(p),
                se,
            )
    assert len(rows) == 16
    tab("matches", sorted(rows, key=lambda d: (len(d["rule"]), int(d["period"]))))


def verify_counts():
    r = Returns()
    total = r.verify()
    by = {k: counts(Routes(k), 1280) for k in profiles}
    by["joined"] = total[:1281]
    by["alternate"] = counts(Alternate(), 1280)
    by["switch"] = counts(Switch(), 1280)
    for p in range(1281):
        d = {k: a[p] for k, a in by.items()}
        assert d["base"] <= d["first"]
        assert d["base"] <= d["third"] <= d["second"]
        assert d["third"] <= d["joined"] <= d["alternate"]
        assert d["switch"] == forty.count(p)
        if p % 4:
            assert not any(d.values())
    assert total[908] == 7083628 and by["alternate"][908] == 12341560
    assert total[592] == 1008 and by["alternate"][592] == 1952
    tab(
        "counts",
        [dict(period=p, **{k: a[p] for k, a in by.items()}) for p in range(4, 1281, 4)],
    )
    for k, g in [(k, Routes(k)) for k in profiles] + [
        ("joined", Full()),
        ("alternate", Alternate()),
    ]:
        for p in (360, 424, 552, 592, 808, 908):
            assert by[k][p] == g.ways(p)
        g.count.cache_clear()


def verify_examples():
    g = Families()
    for p in range(872, 1000, 4):
        for q in (0, 1, 3):
            period = p + 128 * q
            n = g.choices(period)
            assert n >= 64 * 16**q
            for i in (0, n // 2, n - 1):
                se = seed(H[:12], g.explicit(period, i))
                replay(se, 3)
    g.count.cache_clear()
    g = Switch()
    for p in (332, 380):
        for n in range(4):
            for i in range(8 * 2**n):
                rr, _ = g.select(p + 40 * n, i)
                replay(seed(P15[:13], rr), 3)
    for n in range(7):
        for p in (*PATCH, 1584):
            seen = set()
            for i in range(2**n):
                if p == 1584:
                    se = four.prepare(four.P16, four.construct(n, i))
                    four.check(se, 3)
                else:
                    w = OBS[p][0][: max(OBS[p][2]) + 1]
                    se = physical(p, n, i, w)
                t = se["turns"]
                assert t not in seen
                seen.add(t)


def verify_surveys():
    out = []
    for n, base, name, first, last in (
        (19, ROOT, "fresh.csv", "previous", "extended"),
        (20, ROOT / "twenty", "fresh20.csv", "prior", "new"),
    ):
        all0 = list(csv.DictReader((base / name).open()))
        words = list(survey.words()) if n == 19 else [w for _, w in new20.cohorts()]
        assert words == [r["rule"] for r in all0] and len(
            set(r["cycle"] for r in all0)
        ) == len(words)
        for r in all0:
            assert survey.canon(r["rule"]) == r["cycle"]
            assert r[first] == r[last]
            path = base / "tests" / r["rule"]
            if r["status"] == "proved":
                w, t, a = read(path.with_suffix(".proof"))
                assert (
                    r["order"]
                    == hashlib.sha256(
                        min(t[k:] + t[:k] for k in range(len(t))).encode()
                    ).hexdigest()
                )
            if r["status"] == "guard":
                raw = path.with_suffix(".log").read_text().splitlines()
                wide = path.with_suffix(".wide").read_text().splitlines()
                assert wide[: len(raw) - 1] == raw[:-1]
                assert wide[-1].startswith("test 4000000000 ") and wide[-1].endswith(
                    "0 none"
                )
                assert int(wide[-1].split()[2]) > 2097152
        key = "sample" if n == 19 else "group"
        for group in [*sorted({r[key] for r in all0}), "all"]:
            part = [r for r in all0 if group in (r[key], "all")]
            statuses = Counter(r["status"] for r in part)
            assert set(statuses) <= {"proved", "guard", "finite"}
            cnt = lambda k: sum(r[k] == "1" for r in part)
            out.append(
                dict(
                    length=n,
                    group=group,
                    words=len(part),
                    proved=statuses["proved"],
                    previous=cnt(first),
                    enlarged=cnt(last),
                    orders=len({r["order"] for r in part if r["order"]}),
                    matched_orders=len({r["order"] for r in part if r[last] == "1"}),
                    finite=statuses["finite"],
                    guard=statuses["guard"],
                )
            )
    tab("scores", out)


if __name__ == "__main__":
    assert sys.argv[1:] in ([], ["--emit"])
    verify_matches()
    verify_counts()
    verify_examples()
    verify_surveys()
    print(
        "Checked both frozen comparisons, all witness seeds, ranks, finite counts and weighted bounds."
    )
