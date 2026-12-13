"""Compute all depth-two outcomes and errors from frozen schedules, observed rows and morphology."""

import csv, math, statistics as st, sys
from collections import defaultdict, Counter
from pathlib import Path
from decimal import Decimal
from verify_tail import check

base = Path("depth")
dest = Path("analysis")
later = dest / "late"
shapes = dest / "morphology"
t0 = 10**12
models = ("fixed", "own", "pooled")


def load(p):
    with p.open() as f:
        return list(csv.DictReader(f))


def out(p, records):
    with p.open("w") as f:
        if not records:
            return
        z = csv.DictWriter(f, fieldnames=records[0].keys(), lineterminator="\n")
        z.writeheader()
        z.writerows(records)


def samples(p):
    return [list(map(int, s.split())) for s in p.read_text().splitlines()]


def slope(x0, y0, x1, y1):
    return math.log(y1 / y0) / math.log(x1 / x0)


def forecasts():
    rows = load(base / "predictions.csv")
    assert (
        len(rows) == len({row["rule"] for row in rows}) == 92
        and len({row["orbit"] for row in rows}) == 22
    )
    for row in rows:
        raw = samples(base / "anchors" / row["rule"])
        assert len(raw) == 83 and raw[72][:2] == [t0, int(row["A12"])]
        x, y = zip(*[(math.log(v[0]), math.log(v[1])) for v in raw[64:73]])
        own = st.linear_regression(x, y).slope
        assert abs(own - float(row["own"])) < 1e-11
        mu = st.fmean(float(z["own"]) for z in rows if z["orbit"] != row["orbit"])
        assert abs(mu - float(row["pooled"])) < 1e-11
        for key, value in zip(models, [2 / 3, own, mu]):
            assert abs(int(row["A12"]) * 2**value - float(row["pred_" + key])) < 1e-4
    return rows


def ends(items):
    hashes = {
        p.split(".")[0]: v
        for v, p in (
            s.split() for s in (base / "end-snapshots.sha256").read_text().splitlines()
        )
    }
    result = []
    obs = []
    stops = []
    highways = []
    for row in items:
        w = row["rule"]
        family = row["orbit"]
        anchor = samples(base / "anchors" / w)
        schedule = [v[0] for v in anchor]
        direct = samples(base / "records" / (w + ".samples"))
        assert (
            direct[:73] == anchor[:73]
            and [q[0] for q in direct] == schedule[: len(direct)]
        )
        stop = base / "records" / (w + ".done")
        lns = stop.read_text().splitlines()
        status, *header = lns[0].split()
        t, N, width, height, X, Y, H, x0, x1, y0, y1 = terminal = list(map(int, header))
        assert t >= direct[-1][0] and t <= 2 * t0
        m = load(shapes / (w + ".csv"))[0]
        assert m["stop"] == status and m["rule"] == w and m["sha256"] == hashes[w]
        stops.append(
            dict(
                rule=w,
                orbit=family,
                status=status,
                stop=t,
                terminal_area=N,
                new_moves=t - t0,
                recorded=len(direct) - 73,
                final_sample=direct[-1][0],
                terminal_sha256=m["sha256"],
            )
        )
        obsdata = {q[0]: q for q in direct}
        if status == "verified_highway":
            check(later, w, stop)
            spec = (later / (w + ".row")).read_text().strip().split(",")
            conf = (later / (w + ".check")).read_text().strip().split(",")
            assert spec[0] == conf[0] == w and conf[-1] == "pass"
            cap = ""
            for q in load(later / (w + ".tail.csv")):
                if q["relation_to_guard"] == "at":
                    cap = int(q["moves"])
                if int(q["moves"]) in schedule:
                    obsdata[int(q["moves"])] = list(map(int, list(q.values())[1:-1]))
            highways.append(
                dict(
                    rule=w,
                    orbit=family,
                    period=spec[1],
                    east=spec[2],
                    north=spec[3],
                    path=spec[4],
                    pose=spec[5],
                    full=spec[6],
                    detected=t,
                    gain=(later / (w + ".proof")).read_text().split(",")[3],
                    time_at_cap=cap,
                )
            )
        elif status == "complete":
            assert terminal == direct[-1] and len(direct) == 83 and t == 2 * t0
        else:
            assert status in ("grid_guard", "cell_guard")
            continue
        assert sorted(obsdata) == schedule
        for k in schedule[72:]:
            a = obsdata[k]
            assert (
                a[2] == a[8] - a[7] + 1
                and a[3] == a[10] - a[9] + 1
                and a[7] <= a[4] <= a[8]
                and a[9] <= a[5] <= a[10]
                and 0 < a[1] <= a[2] * a[3]
            )
            obs.append(
                dict(
                    rule=w,
                    orbit=family,
                    clock=k,
                    area=a[1],
                    width=a[2],
                    height=a[3],
                    head_x=a[4],
                    head_y=a[5],
                    heading=a[6],
                    kind="translation" if k > t else "direct",
                )
            )
        _, n, W, H, *_ = obsdata[2 * t0]
        n0 = int(row["A12"])
        fill = n / (W * H)
        beta = slope(t0, n0, 2 * t0, n)
        prev = anchor[70]
        k1 = round(Decimal(10) ** Decimal("12.25"))
        b0 = slope(*prev[:2], t0, n0)
        b1 = slope(t0, n0, k1, obsdata[k1][1])
        compact = 0.58 <= beta <= 0.76 and fill >= 0.45
        if status != "complete":
            label = "highway"
        elif fill >= 0.90 and float(m["circ4"]) < 2 and not m["eps4"]:
            label = "unresolved"
        elif fill >= 0.90 and float(m["circ4"]) < 2 and float(m["eps4"]) >= 0.10:
            label = "square"
        elif compact:
            label = "compact"
        elif beta < 0.4:
            label = "confined"
        elif beta > 0.76:
            label = "filler" if fill >= 0.90 else "sprawl"
        else:
            label = "other"
        z = dict(
            rule=w,
            orbit=family,
            status=status,
            regime=label,
            old_area=n0,
            area=n,
            width=W,
            height=H,
            fill=fill,
            circ4=m["circ4"],
            eps4=m["eps4"],
            prior_decade=row["own"],
            doubling_beta=beta,
            area_rate_change_pct=100 * (n / n0 / 2 ** (2 / 3) - 1),
            previous_quarter=b0,
            next_quarter=b1,
            quarter_change=b1 - b0,
        )
        for k in models:
            z["error_" + k] = 100 * (float(row["pred_" + k]) / n - 1)
        result.append(z)
    return result, obs, stops, highways


def byfamily(records):
    groups = defaultdict(list)
    for q in records:
        groups[q["orbit"]].append(q)
    return groups


def scores(title, rows):
    parts = byfamily(rows)
    for level in ("word", "cycle"):
        subsets = [[r] for r in rows] if level == "word" else list(parts.values())
        for model in models:

            def error(z, m=model):
                return z["error_" + m]

            def ae(rs, m=model):
                return st.fmean(abs(error(r, m)) for r in rs)

            a = [ae(g) for g in subsets]
            ref = [ae(g, "own") for g in subsets]
            fix = [ae(g, "fixed") for g in subsets]
            loo = (
                [
                    st.fmean(
                        a0 - b0
                        for s, a0, b0 in zip(subsets, a, fix)
                        if s[0]["orbit"] != k
                    )
                    for k in parts
                ]
                if len(parts) > 1
                else []
            )
            yield dict(
                cohort=title,
                unit=level,
                n=len(a),
                method=model,
                mean_abs_pct=st.fmean(a),
                median_abs_pct=st.median(a),
                mean_signed_pct=st.fmean(
                    st.fmean(error(z) for z in g) for g in subsets
                ),
                beats_own=sum(x < y for x, y in zip(a, ref)),
                beats_fixed=sum(x < y for x, y in zip(a, fix)),
                min_omit_gap_to_fixed=min(loo, default=None),
                max_omit_gap_to_fixed=max(loo, default=None),
            )


def growth(title, rows):
    parts = byfamily(rows)
    for unit in ("word", "cycle"):
        sub = [[q] for q in rows] if unit == "word" else list(parts.values())
        for key in [
            "previous_quarter",
            "next_quarter",
            "quarter_change",
            "doubling_beta",
            "area_rate_change_pct",
        ]:
            vals = [st.fmean(q[key] for q in g) for g in sub]
            ref = 0 if key.endswith("pct") or key == "quarter_change" else 2 / 3
            loo = (
                [
                    st.fmean(x for s, x in zip(sub, vals) if s[0]["orbit"] != k)
                    for k in parts
                ]
                if len(parts) > 1
                else []
            )
            yield dict(
                cohort=title,
                unit=unit,
                n=len(vals),
                metric=key,
                mean=st.fmean(vals),
                median=st.median(vals),
                se=st.stdev(vals) / math.sqrt(len(vals)) if len(vals) > 1 else None,
                reference=ref,
                above=sum(x > ref for x in vals),
                min_omit=min(loo, default=None),
                max_omit=max(loo, default=None),
            )


def main(folder):
    folder.mkdir(parents=True, exist_ok=True)
    F = forecasts()
    r, obs, stops, highways = ends(F)
    out(folder / "stops.csv", stops)
    out(folder / "endpoint.csv", r)
    out(folder / "samples.csv", obs)
    if highways:
        out(folder / "exits.csv", highways)
    print(
        Counter(s["status"] for s in stops),
        Counter(k["regime"] for k in r),
        sum(q["new_moves"] for q in stops),
    )
    groups = {
        "compact": [q for q in r if q["regime"] == "compact"],
        "direct": [q for q in r if q["status"] == "complete"],
    }
    if len(r) == 92:
        groups["all"] = r
    records = []
    stability = []
    for name, g in groups.items():
        if g:
            records.extend(scores(name, g))
            stability.extend(growth(name, g))
    out(folder / "scores.csv", records)
    out(folder / "growth.csv", stability)
    for s in records[:6]:
        print(
            s["unit"],
            s["method"],
            s["n"],
            round(s["mean_abs_pct"], 6),
            s["beats_fixed"],
            s["beats_own"],
        )
    for s in stability[:10]:
        print(s["metric"], s["unit"], round(s["mean"], 6), s["above"])


if __name__ == "__main__":
    main(Path(sys.argv[1]))
