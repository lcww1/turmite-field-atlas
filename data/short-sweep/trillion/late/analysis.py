"""Supplemental exact continuation. No changes to the registered paired readout."""

import csv, math, statistics, sys
from pathlib import Path
from collections import defaultdict
from verify_tail import check


def data(p):
    with p.open() as f:
        return list(csv.DictReader(f))


def write(p, rows):
    with p.open("w") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator="\n")
        w.writeheader()
        w.writerows(rows)


def slope(obs):
    selected = list(obs.items())
    assert len(selected) == 9 and selected[-1][0] == selected[0][0] * 10
    return statistics.linear_regression(
        [math.log10(x) for x, y in selected], [math.log10(y) for x, y in selected]
    ).slope


def calc(base, extra, out):
    table = data(base / "fixed95.csv")
    end = {r["rule"]: r for r in data(base / "endpoints.csv")}
    pairs = {r["rule"]: r for r in data(base / "fits.csv")}
    rows = []
    hways = []
    series = []
    for r in table:
        w = r["rule"]
        hist = [
            list(map(int, s.split()))
            for s in (base / "records" / (w + ".samples")).read_text().splitlines()
        ]
        a = {t: n for t, n, *_ in hist}
        estimated = set()
        status = end[w]["status"]
        below = True
        if status == "verified_highway":
            check(extra, w, base / "records" / (w + ".done"))
            proof = (extra / (w + ".check")).read_text().strip().split(",")
            assert proof[0] == w and proof[-1] == "pass"
            v = (extra / (w + ".row")).read_text().strip().split(",")
            p, x, y, path, pose, full, witness = map(int, v[1:])
            inc = int((extra / (w + ".proof")).read_text().split(",")[3])
            cap = ""
            tail = data(extra / (w + ".tail.csv"))
            schedule = [
                int(k.split()[0])
                for k in (base / "anchors" / w).read_text().splitlines()
            ]
            for t in tail:
                if t["relation_to_guard"] == "at":
                    cap = int(t["moves"])
                if int(t["moves"]) in schedule:
                    a[int(t["moves"])] = int(t["visited"])
                    estimated.add(int(t["moves"]))
            below = not bool(cap)
            assert tail[-1]["moves"] == "1000000000000"
            hways.append(
                dict(
                    **r,
                    period=p,
                    east=x,
                    north=y,
                    path=path,
                    pose=pose,
                    full=full,
                    verified_at=witness,
                    new_per_period=inc,
                    moves_to_area_2e9=cap,
                    visited_1e12=a[10**12],
                    width_1e12=tail[-1]["width"],
                    height_1e12=tail[-1]["height"],
                    symbol_checks=int(proof[2]),
                    golly_states=len(data(extra / "golly" / w / "matched.csv")),
                )
            )
        elif status != "complete":
            continue
        assert len(a) == 73 and sorted(a) == list(a) and max(a) == 10**12
        b = slope({t: n for t, n in a.items() if 10**10 <= t <= 10**11})
        u = slope({t: n for t, n in a.items() if 10**11 <= t})
        if w in pairs:
            assert math.isclose(float(pairs[w]["beta"]), u, abs_tol=1e-11)
        rows.append(
            dict(
                **r,
                status=status,
                within_area_limit=below,
                prior_beta=b,
                beta=u,
                excess=u - 2 / 3,
                delta=u - b,
            )
        )
        for t, n in a.items():
            if t < 10**11:
                continue
            series.append(
                dict(
                    rule=w,
                    moves=t,
                    visited=n,
                    method="physical"
                    if t not in estimated
                    else "certified translation",
                    within_guard=n < 2_000_000_000,
                )
            )
    write(out / "highways.csv", sorted(hways, key=lambda h: h["path"]))
    write(out / "comparison.csv", rows)
    write(out / "last-decade.csv", series)
    stats = []
    for design, s in [
        ("registered finishers", [r for r in rows if r["rule"] in pairs]),
        (
            "including certified paths below limit",
            [r for r in rows if r["within_area_limit"]],
        ),
        ("all exact continuations", rows),
    ]:
        for unit in ("word", "cycle"):
            for key in ("prior_beta", "beta", "excess", "delta"):
                groups = defaultdict(list)
                for r in s:
                    groups[r["rule" if unit == "word" else "orbit"]].append(r[key])
                v = [statistics.fmean(t) for t in groups.values()]
                stats.append(
                    dict(
                        group=design,
                        unit=unit,
                        metric=key,
                        words=len(s),
                        n=len(v),
                        mean=statistics.fmean(v),
                        se=statistics.stdev(v) / math.sqrt(len(v)),
                        median=statistics.median(v),
                        positive=sum(i > 0 for i in v),
                    )
                )
    write(out / "sensitivity.csv", stats)
    print(
        "Endpoints",
        len(rows),
        "highways",
        len(hways),
        "observations",
        len(series),
        "by proof",
        sum(s["method"] != "physical" for s in series),
    )
    for r in stats:
        if r["metric"] == "delta":
            print(r["group"], r["unit"], r["mean"], r["se"])


if __name__ == "__main__":
    base = Path("depth")
    extra = Path("late")
    calc(base, extra, Path(sys.argv[1]) if len(sys.argv) > 1 else extra)
