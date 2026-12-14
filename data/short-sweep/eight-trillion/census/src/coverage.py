"""Joined census. Keep the 46 previous and 69 new starts identifiable."""

from crossing import DATA, DERIVED, save, read, mirror, D
from itertools import combinations
from collections import Counter, defaultdict
import math, sys


def enumerate_panel():
    out = []
    for n in (11, 12):
        letters = "L" * n
        classes = set()
        for i, j in combinations(range(n), 2):
            a = list(letters)
            a[i] = a[j] = "R"
            w = "".join(a)
            if w in (w + w)[1:-1]:
                continue
            first = min(z[k:] + z[:k] for z in [w, mirror(w)] for k in range(n))
            classes.add((min(j - i, n - j + i), first))
        assert len(classes) == 5
        for gap, f in sorted(classes):
            for k in range(n):
                r = f[k:] + f[:k]
                reflect = int(r[0] == "R")
                out.append((n, gap, f, k, reflect, mirror(r) if reflect else r))
    return out


def size(row):
    return max(row["width"], row["height"])


def fits(r, width=32768):
    return (
        min(r["xmin"], r["ymin"]) > -width // 2
        and max(r["xmax"], r["ymax"]) <= width // 2
    )


def delta(q, t):
    a, b = t[0] - q[0], t[1] - q[1]
    return a, b


def project(p, d, k=1):
    return p[0] + k * d[0], p[1] + k * d[1]


def along(p, z, d):
    x, y = delta(p, z)
    u, v = d
    r, t = (x, u) if u else (y, v)
    return x * v == y * u and r % t == 0 and r // t >= 0


def proof(w, s, r):
    q = read(DATA / "period" / (w + ".csv"))
    z = read(DATA / "period" / (w + ".seed.csv"))
    seed = {(int(a["x"]), int(a["y"])): int(a["colour"]) for a in z}
    assert len(seed) == int(s["seed_sites"]) == len(z)
    assert all(0 < v < len(w) for v in seed.values())
    colours = dict(seed)
    p0 = (r["x"], r["y"])
    p = p0
    h = r["heading"]
    d = (int(s["east"]), int(s["north"]))
    assert d != (0, 0) and len(q) == int(s["period"])
    headings = []
    support = []
    for j, b in enumerate(q):
        c = colours.get(p, 0)
        support.append(p)
        headings.append(h)
        assert (j, *p, h, c) == tuple(
            int(b[k]) for k in ["phase", "x", "y", "incoming_heading", "read"]
        )
        colours[p] = (c + 1) % len(w)
        h = (h + (1 if w[c] == "R" else -1)) % 4
        p = project(p, D[h])
    assert (
        p == project(p0, d)
        and h == r["heading"]
        and bytes(headings) not in bytes(headings + headings)[1:-1]
    )
    for v in set(seed) | {project(z, d, -1) for z in colours}:
        if any(along(origin, v, d) for origin in support):
            assert seed.get(v, 0) == colours.get(project(v, d), 0)
        else:
            assert v not in seed

    # Cross-check the number of above-axis ray tests against the box at the witness.
    def length(p, box):
        return 1 + min(
            ((hi if b > 0 else lo) - a) // b for a, b, (lo, hi) in zip(p, d, box) if b
        )

    box = [
        (
            min(r["xmin"], min(x for x, y in support)),
            max(r["xmax"], max(x for x, y in support)),
        ),
        (
            min(r["ymin"], min(y for x, y in support)),
            max(r["ymax"], max(y for x, y in support)),
        ),
    ]
    assert sum(length(p, box) for p in set(support)) == int(s["ray_checks"])
    box = [(min(lo, a), max(hi, a)) for a, (lo, hi) in zip(p, box)]
    assert sum(length(p, box) + 1 for p in support) == int(s["additive_checks"])


def summarize():
    panel = read(DATA / "two-minority-turns.csv")
    from_plan = [
        (
            int(q["length"]),
            int(q["minority_gap"]),
            q["family"],
            int(q["K"]),
            int(q["reflected"]),
            q["rule"],
        )
        for q in panel
    ]
    assert from_plan == enumerate_panel()
    assert len({q["rule"] for q in panel}) == len(panel) == 115
    new = {q["rule"] for q in panel if q["in_138"] == "0"}
    assert len(new) == 69 and Counter(
        q["ledger_status"] for q in panel if q["rule"] in new
    ) == dict(finite=52, excluded=10, atlas=4, external=2, replay=1)
    byword = lambda name, key="word": {q[key]: q for q in read(DATA / (name + ".csv"))}
    earlier = byword("previous_stops")
    current = byword("new_stops")
    checks = byword("new_checks")
    assert (
        current.keys() == checks.keys() == new
        and len(earlier) == 46
        and not set(earlier) & new
    )
    stops = {**earlier, **current}
    raw = defaultdict(dict)
    for file in ("previous_samples", "new_samples"):
        for r in read(DATA / (file + ".csv")):
            w = r.pop("word")
            if w not in stops:
                continue
            t = int(r["t"])
            a = {k: int(v) for k, v in r.items()}
            assert (
                a["width"] == a["xmax"] - a["xmin"] + 1
                and a["height"] == a["ymax"] - a["ymin"] + 1
            )
            assert a["xmin"] <= a["x"] <= a["xmax"] and a["ymin"] <= a["y"] <= a["ymax"]
            assert (a["x"] + a["y"] - t) % 2 == (a["heading"] - t) % 2 == 0
            assert 1 <= a["area"] <= min(t + 1, a["width"] * a["height"])
            if raw[w]:
                v = raw[w][max(raw[w])]
                assert t > v["t"] and 0 <= a["area"] - v["area"] <= t - v["t"]
                for k in ("xmin", "ymin"):
                    assert a[k] <= v[k]
                for k in ("xmax", "ymax"):
                    assert a[k] >= v[k]
            raw[w][t] = a
    anchor = byword("anchors", "rule")
    summary = []
    audit = []
    groups = defaultdict(list)
    for q in panel:
        w = q["rule"]
        a = anchor[w]
        s = stops[w]
        t = int(s["t"])
        path = raw[w]
        assert (
            a["tim"] == mirror(w)
            and max(path) == t
            and all(10**k in path for k in range(6, 12) if 10**k <= t)
        )
        final = path[t]
        hit = s["status"] == "highway"
        if hit:
            assert 0 <= int(s["path"]) <= int(s["pose"]) <= int(s["full"]) <= t
            if w in new:
                proof(w, s, final)
        else:
            assert s["status"] == "complete" and t == 10**11
        if q["period"]:
            assert hit and (s["period"], s["east"], s["north"]) == (
                q["period"],
                a["east"],
                a["north"],
            ), w
        if q["ledger_status"] == "excluded":
            assert not hit, w
        if w in new:
            v = checks[w]
            assert int(v["t"]) == (t if hit else 10**6)
            assert all(int(v[k]) == path[int(v["t"])][k] for k in v if k != "word"), w
        clock = int(a["clock"])
        r = path.get(clock)
        axis = ""
        if r is None:
            assert hit and clock > t
            status = "after_witness"
        else:
            if a["stop"] == "escaped":
                axis = "xy"[int(r["heading"] % 2 == 0)]
                assert r[axis] in (-4096, 4097) and r[axis] in (
                    r[axis + "min"],
                    r[axis + "max"],
                )
            assert (int(a["width"]), int(a["height"])) == (
                r["width"] - (axis == "x"),
                r["height"] - (axis == "y"),
            ), (w, r, a)
            status = "escape_adjusted" if axis else "direct"
        audit.append(
            dict(
                rule=w,
                new=int(w in new),
                historical_stop=a["stop"],
                t=clock,
                axis=axis,
                result=status,
            )
        )
        pair = [size(path[10**k]) if 10**k in path else "" for k in (8, 9, 10, 11)]
        slope = math.log10(pair[-1] / pair[-2]) if not hit else None
        label = "highway" if hit else "slow" if slope < 0.2 else "growing"
        mid = next(
            (
                k
                for k in (8, 9, 10, 11)
                if 10**k in path and not fits(path[10**k], 2 ** min(k + 5, 15))
            ),
            "",
        )
        summary.append(
            dict(
                **q,
                source="new" if w in new else "earlier",
                clock=t,
                area=final["area"],
                width=final["width"],
                height=final["height"],
                side8=pair[0],
                side9=pair[1],
                side10=pair[2],
                side11=pair[3],
                slope="" if hit else format(slope, ".10f"),
                label=label,
                measured_period=s["period"],
                path_onset=s["path"],
                beyond_32768="" if hit else int(not fits(final)),
                first_staged_miss="" if hit else mid,
            )
        )
        groups[q["family"]].append(summary[-1])
    families = []
    for f, g in groups.items():
        labels = Counter(q["label"] for q in g)
        direct = [q for q in g if q["label"] != "highway"]
        board = [q for q in direct if not q["beyond_32768"]]

        def mixed(r, cut=0.2):
            return int(len({float(q["slope"]) < cut for q in r}) > 1)

        families.append(
            dict(
                length=len(f),
                gap=g[0]["minority_gap"],
                family=f,
                source=g[0]["source"],
                n=len(g),
                slow=labels["slow"],
                growing=labels["growing"],
                highway=labels["highway"],
                mixed=mixed(direct),
                mixed_015=mixed(direct, 0.15),
                mixed_0225=mixed(direct, 0.225),
                known_excluded=sum(bool(q["exclusion"]) for q in g),
                outside_board=len(direct) - len(board),
                board_n=len(board),
                board_mixed=mixed(board),
                all_three=int(all(labels[c] for c in ("slow", "growing", "highway"))),
            )
        )
    return summary, audit, families


if __name__ == "__main__":
    summary, audit, families = summarize()
    for fn, items in [
        ("census", summary),
        ("anchor-agreement", audit),
        ("census-families", families),
    ]:
        save(DERIVED / (fn + ".csv"), items, "--check" in sys.argv)
    for tag in ["earlier", "new", "both"]:
        g = [r for r in summary if r["source"] == tag or tag == "both"]
        print(
            "Census",
            tag,
            len(g),
            Counter(q["label"] for q in g),
            "board misses",
            sum(q["beyond_32768"] == 1 for q in g),
        )
    print(
        "New from finite",
        Counter(
            q["label"]
            for q in summary
            if q["source"] == "new" and q["ledger_status"] == "finite"
        ),
    )
    print("All historical checks", Counter(q["result"] for q in audit))
    print(
        "Mixed",
        sum(q["mixed"] for q in families),
        "all three",
        sum(q["all_three"] for q in families),
    )
    print(
        "New physical moves", sum(q["clock"] for q in summary if q["source"] == "new")
    )
