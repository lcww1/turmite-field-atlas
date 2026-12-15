"""Offline audit of the compact panel. Run from its root, using Python 3.11+ and numpy."""

import csv, hashlib, json, math, subprocess, sys, tempfile, io
from pathlib import Path
from statistics import mean, median
from outline import epsilon, unpack

T = 10**12
models = ["pooled", "fixed", "own", "decade"]
root = Path("analysis")
plan = Path("freeze")
raw = Path("runs")
paired = root / "tables"


def read(p):
    with p.open() as f:
        return list(csv.DictReader(f))


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def freeze():
    for folder in ("freeze", "runs"):
        p = Path(folder, "manifest.sha256" if folder == "freeze" else "code.sha256")
        if folder == "freeze":
            assert (
                sha(p)
                == "b727b96b8e25740bfad4d0b41e5032971e17d76e22aeced21545139b0685bf88"
            )
        for line in p.read_text().splitlines():
            a, b = line.split()
            if b.startswith("build/"):
                continue
            assert sha(Path(b)) == a, b
    subprocess.run([sys.executable, "-B", root / "reserve/forecasts.py"], check=True)
    for name in ("predictions.csv", "inputs.csv", "README.md"):
        assert (plan / name).read_bytes() == (root / "reserve" / name).read_bytes()
    previous = {
        r["rule"]: r for r in read(root / "input/forecast/analysis/tables/endpoint.csv")
    }
    hashes = {r["rule"]: r["sha256"] for r in read(plan / "inputs.csv")}
    pred = read(plan / "predictions.csv")
    assert len(pred) == len(hashes) == 69 and len({v["cycle"] for v in pred}) == 21
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp)
        (out / "freeze/anchors").mkdir(parents=True)
        for name in ("inputs.csv", "predictions.csv"):
            (out / "freeze" / name).write_bytes((plan / name).read_bytes())
        subprocess.run(
            [
                sys.executable,
                "-B",
                (plan / "setup.py").resolve(),
                (root / "input/forecast").resolve(),
            ],
            cwd=tmp,
            check=True,
        )
        for r in pred:
            w = r["rule"]
            p = plan / "anchors" / w
            assert p.read_bytes() == (out / p).read_bytes()
            b = previous[w]
            r.update(
                sha256=hashes[w],
                area2=r["area_2T"],
                area1=b["old_area"],
                orbit=r["cycle"],
                own=b["doubling_beta"],
            )
    return pred


def check_golly(w, clock, ep, p):
    s = json.loads((p / "seed.json").read_text())
    assert s["rule"] == w and s["step"] == clock and s["head"] == ep[4:7] + [1]
    assert s["format"] == "turmite-golly-state-v1"
    x, y, d, _ = s["head"]
    cells = {(a, b): v for a, b, v in s["cells"]}
    assert len(cells) == len(s["cells"]) and all(0 < q < len(w) for q in cells.values())
    rows = read(p / "matches.csv")
    picks = [0, 1, 2, 3, 4, 7, 64, 255, 256, 257, 511, 512, 513, 1024, 2048, 4096]
    assert [int(q["offset"]) for q in rows] == picks
    i = 0
    for dt, v in zip(picks, rows):
        while i < dt:
            c = cells.get((x, y), 0)
            cells[x, y] = (c + 1) % len(w)
            d = (d + (1 if w[c] == "R" else -1)) % 4
            x += (0, 1, 0, -1)[d]
            y += (1, 0, -1, 0)[d]
            i += 1
        assert v["rule"] == w and int(v["start"]) == clock
        assert [int(v[k]) for k in ("clock", "east", "north", "heading")] == [
            clock + dt,
            x,
            y,
            d,
        ]
        grid = sorted(
            [[a, b, c] for (a, b), c in cells.items() if c], key=lambda r: (r[1], r[0])
        )
        s.update(cells=grid, head=[x, y, d, 1], step=clock + dt)
        h = hashlib.sha256(
            (json.dumps(s, sort_keys=True, separators=(",", ":")) + "\n").encode(
                "ascii"
            )
        ).hexdigest()
        assert h == v["sha256"]


def recount(w, h, ep, expected, p=None):
    if p is None:
        p = root / "checks" / f"{h}T" / w
    assert list(map(int, (p / "endpoint.txt").read_text().split())) == ep
    digest, circ, count = (p / "shape.txt").read_text().split()
    assert digest == expected
    t, area, b, height, x, y, d, l, r, bot, top = ep
    lines = (p / "audit.txt").read_text().splitlines()
    assert len(lines) == 5
    turns = mass = departures = 0
    for i, row in enumerate(lines[:4]):
        j, rights, *hist = map(int, row.split())
        assert i == j and len(hist) == len(w) + 1 and min(hist) >= 0
        mass += sum(hist)
        departures += sum(hist[1:])
        n = sum(k * v for k, v in enumerate(hist))
        q, rem = divmod(t // 4 - n, len(w))
        assert (
            rem == 0
            and q >= 0
            and rights
            == q * w.count("R") + sum(w[:k].count("R") * v for k, v in enumerate(hist))
        )
        turns += rights
    assert (
        (2 * turns - t) % 4 == d and mass == b * height and area - departures in (0, 1)
    )
    rname, clock, n, R, least, *end = lines[-1].split()
    assert rname == w and (int(clock), int(n), int(R)) == (t, area, turns)
    assert 1048576 < int(least) <= 2097152, (
        "Inspect potential period before classification"
    )
    points = unpack((p / "outer.xz").read_bytes())
    assert int(count) == len(points)
    assert tuple(points.min(axis=0)) == (l, bot) and tuple(points.max(axis=0)) == (
        r,
        top,
    )
    check_golly(w, t, ep, p)
    return dict(
        sha256=digest,
        circ4=float(circ),
        outer=len(points),
        eps4=epsilon(points),
        turns_R=turns,
        least_window_period=int(least),
    )


def validate(v):
    t, a, b, h, x, y, d, l, r, bot, top = v
    assert (
        0 < a <= b * h
        and l <= x <= r
        and bot <= y <= top
        and b == r - l + 1
        and h == top - bot + 1
    )
    assert (x % 2, y % 2) == [(0, 0), (1, 0), (1, 1), (0, 1)][t % 4]
    assert d in range(4) and t % 2 == d % 2


def data(P, H):
    base = {
        r["rule"]: r for r in read(root / "input/forecast/analysis/tables/endpoint.csv")
    }
    rows = []
    flags = []
    stops = []
    for item in P:
        w = item["rule"]
        rec = raw / "records" / (w + ".samples")
        exit_run = H >= 4 and w == "LRRLRLLR"
        if exit_run:
            lines = rec.read_text().splitlines()
        elif H == 8:
            assert rec.is_file(), w
            lines = rec.read_text().splitlines()
        elif H == 2:
            lines = (plan / "anchors" / w).read_text().splitlines()[:83]
        else:
            lines = (
                (Path("analysis/at4") / (w + ".samples")).read_text().splitlines()[:91]
            )
        fixed = (plan / "anchors" / w).read_text().splitlines()
        assert (
            lines[:83] == fixed[:83]
            and [r.split()[0] for r in lines[83:]] == fixed[83 : len(lines)]
        )
        values = [list(map(int, q.split())) for q in lines]
        for q in values:
            validate(q)
        obs = {v[0]: v for v in values}
        assert len(obs) == len(values) and list(obs) == sorted(obs)
        assert obs[T][1] == int(item["area1"]) and obs[2 * T][1] == int(item["area2"])
        for a, b in zip(values, values[1:]):
            assert 0 <= b[1] - a[1] <= b[0] - a[0] and a[2] <= b[2] and a[3] <= b[3]
        receipts = {2: item["sha256"]}
        final = "baseline"
        stop = obs[2 * T]
        for i in range(11, 5 * H + 1):
            status = (raw / "blocks" / f"{w}-{i}.txt").read_text().splitlines()
            final, *pos = status[0].split()
            stop = list(map(int, pos))
            validate(stop)
            assert len(status[-1]) == 64
            if final == "verified_highway" and exit_run:
                import exitproof as ev

                assert i == 19 and w == ev.w and status == ev.raw
                assert (
                    raw / "records" / (w + ".done")
                ).read_text().strip() == "\n".join(status[:2])
                audit = (ev.D / "stop.audit").read_text().splitlines()
                assert audit[5:] == lines and len(lines) == 89
                assert int(audit[4].split()[4]) == ev.P
                assert obs[max(obs)][0] < ev.T < int(fixed[len(lines)])
                assert stop[0] == ev.T and stop[1] == ev.A
                check_golly(w, ev.T, stop, ev.D)
                after = ev.certify()
                for t in fixed[len(lines) : {4: 91, 8: 99}[H]]:
                    endpoint = after(int(t))
                    validate(endpoint)
                    obs[int(t)] = endpoint
                for k in (4, 8):
                    if k <= H:
                        receipts[k] = None
                break
            if final in ("cell_guard", "grid_guard"):
                # A guard has no second payload line. The last line is the snapshot digest.
                assert len(status) == 2 and len(bytes.fromhex(status[-1])) == 32
                assert H == 8 and 4 * T < stop[0] < 8 * T and 91 <= len(lines) < 99
                assert max(obs) <= stop[0] < int(fixed[len(lines)])
                assert (
                    raw / "records" / (w + ".done")
                ).read_text().strip() == "\n".join(status[:-1]).strip()
                if final == "cell_guard":
                    assert (
                        w == "LRLRLRRL"
                        and status[-1]
                        == "ca0dea176498f2ee26c17f7b7e79c726dafdc52722a02a5a16592cacc4ae8192"
                    )
                    assert 2 * 10**9 <= stop[1] <= 2 * 10**9 + 256
                else:
                    assert max(abs(stop[4]), abs(stop[5])) >= 32768 - 1024
                break
            if final not in ("stage", "halfway", "complete"):
                raise RuntimeError(
                    f"{w}, {final} at {stop[0]}. Verify onset, area or censoring before scoring."
                )
            assert stop[0] == i * T // 5
            if i in (20, 40):
                h = i // 5
                assert (
                    final == ("halfway" if h == 4 else "complete")
                    and stop == obs[h * T]
                )
                receipts[h] = status[-1]
                d = root / "checks" / f"{h}T" / w
                assert float((d / "shape.txt").read_text().split()[1]) == float(
                    status[1]
                )
                if h == 8:
                    assert (
                        raw / "records" / (w + ".done")
                    ).read_text().strip() == "\n".join(status[:2]).strip()
        if exit_run:
            assert final == "verified_highway" and len(obs) == {4: 91, 8: 99}[H]
        else:
            if final in ("cell_guard", "grid_guard"):
                assert (
                    values[-1][1] <= stop[1]
                    and stop[1] - values[-1][1] <= stop[0] - values[-1][0]
                )
            else:
                assert values[-1] == stop and len(lines) == {2: 83, 4: 91, 8: 99}[H]
        num = 0
        for a, b in zip(values[81:], values[82:]):
            beta = math.log(b[1] / a[1]) / math.log(b[0] / a[0])
            fill = b[1] / (b[2] * b[3])
            err = not 0.50 <= beta <= 0.85 or fill < 0.55
            num += int(err)
            flags.append(
                dict(
                    rule=w,
                    clock=b[0],
                    area=b[1],
                    beta_eighth=beta,
                    fill=fill,
                    flag=int(err),
                )
            )
        stops.append(
            dict(
                rule=w,
                status=final,
                clock=stop[0],
                area=stop[1],
                moves=stop[0] - 2 * T,
                signal_count=num,
            )
        )
        for h, digest in receipts.items():
            ep = obs[h * T]
            if digest is None:
                assert exit_run and h > 2
                info = dict(
                    sha256="",
                    circ4="",
                    outer="",
                    eps4="",
                    turns_R="",
                    least_window_period="",
                )
            else:
                info = recount(w, h, ep, digest)
            t, area, b, height, x, y, d, *_ = ep
            before = obs[t // 2][1]
            beta = math.log2(area / before)
            fill = area / (b * height)
            square = (
                digest is not None
                and fill >= 0.90
                and info["circ4"] < 2
                and info["eps4"] >= 0.10
            )
            regime = (
                "square"
                if square
                else "compact"
                if 0.58 <= beta <= 0.76 and fill >= 0.45
                else "other"
            )
            if digest is None:
                regime = "highway"
            if h == 2:
                assert (
                    abs(info["eps4"] - float(base[w]["eps4"])) < 1e-10
                    and regime == base[w]["regime"]
                )
                assert abs(beta - float(item["own"])) < 1e-12
            rec = dict(
                rule=w,
                orbit=item["orbit"],
                horizon=h,
                regime=regime,
                source="proved continuation" if digest is None else "physical",
                clock=t,
                area=area,
                before=before,
                width=b,
                height=height,
                fill=fill,
                east=x,
                north=y,
                heading=d,
                beta=beta,
                scaled=area / t ** (2 / 3),
                scaled_change=100 * math.expm1((beta - 2 / 3) * math.log(2)),
                **info,
            )
            for k in models:
                rec["error_" + k] = (
                    100 * (float(item[f"{k}_{h}T"]) / area - 1) if h > 2 else ""
                )
            rows.append(rec)
    return dict(endpoint=rows, warnings=flags, stops=stops)


def statistics_by_cycle(data, H):
    """Means of per-cycle means. Departure from 2/3 is taken before averaging."""
    from statistics import stdev

    obs = {(r["rule"], r["horizon"]): r for r in data["endpoint"]}
    horizons = [h for h in (2, 4, 8) if h <= H]
    stats = []
    for h in horizons:
        active = [
            w
            for (w, t) in obs
            if t == h
            and all(
                (w, j) in obs and obs[w, j]["regime"] == "compact"
                for j in horizons
                if j <= h
            )
        ]
        complete = [
            w
            for w in active
            if all((w, j) in obs and obs[w, j]["regime"] == "compact" for j in horizons)
        ]
        for label, words in [("compact_to_horizon", active), ("compact_all", complete)]:
            by = {}
            for w in words:
                row = obs[w, h]
                values = dict(
                    beta=row["beta"],
                    scaled=row["scaled"],
                    scaled_change=row["scaled_change"],
                    departure=abs(row["beta"] - 2 / 3),
                )
                if h > 2:
                    values["beta_change"] = row["beta"] - obs[w, h // 2]["beta"]
                    values["departure_change"] = values["departure"] - abs(
                        obs[w, h // 2]["beta"] - 2 / 3
                    )
                    for model in models:
                        e = row["error_" + model]
                        values["absolute_" + model] = abs(e)
                        values["signed_" + model] = e
                        if model != "pooled":
                            values["pooled_minus_" + model] = abs(
                                row["error_pooled"]
                            ) - abs(e)
                for k, v in values.items():
                    by.setdefault(k, {}).setdefault(row["orbit"], []).append(v)
            for k, d in by.items():
                a = list(map(mean, d.values()))
                flat = [v for group in d.values() for v in group]
                stats.append(
                    dict(
                        cohort=label,
                        horizon=h,
                        metric=k,
                        cycles=len(a),
                        words=len(flat),
                        mean=mean(a),
                        word_mean=mean(flat),
                        median=median(a),
                        standard_error=stdev(a) / math.sqrt(len(a)),
                        positive=sum(v > 0 for v in a),
                        negative=sum(v < 0 for v in a),
                        positive_words=sum(v > 0 for v in flat),
                        negative_words=sum(v < 0 for v in flat),
                        drop_min=(sum(a) - max(a)) / (len(a) - 1),
                        drop_max=(sum(a) - min(a)) / (len(a) - 1),
                    )
                )
    data["stats"] = stats
    return data


def evaluate(data, H):
    obs = {(r["rule"], r["horizon"]): r for r in data["endpoint"]}
    ws = [r["rule"] for r in data["stops"]]
    hs = [h for h in (2, 4, 8) if h <= H]
    orbit = {w: obs[w, 2]["orbit"] for w in ws}
    cycles = sorted(set(orbit.values()), key=lambda a: (len(a), a))

    def upto(w, h):
        return all(
            (w, j) in obs and obs[w, j]["regime"] == "compact" for j in hs if j <= h
        )

    cohorts = {h: [w for w in ws if upto(w, h)] for h in hs}
    first = {
        (v["orbit"], int(v["horizon"])): v for v in read(root / "primary/endpoint.csv")
    }
    assert len(first) == 66 and len(cycles) == 21
    # Verify primary-panel arithmetic against the locked two-trillion estimates.
    firstp = {v["orbit"]: v for v in read(root / "primary/predictions.csv")}
    for c, v in firstp.items():
        for h in (4, 8):
            a = first[c, h]
            assert a["rule"] == v["rule"] and a["rule"] not in ws
            for k in models:
                diff = 100 * (float(v[f"{k}_{h}T"]) / int(a["area"]) - 1)
                assert abs(diff - float(a["error_" + k])) < 1e-9
    scores, decisions, by_cycle, leave, changes, comparison, paired = (
        [],
        [],
        [],
        [],
        [],
        [],
        [],
    )
    for h in hs:
        for c in cycles:
            ww = [w for w in ws if orbit[w] == c]
            # Descriptive slope comparisons require compact behaviour.
            dynamic = [w for w in ww if w in cohorts[h]]
            changes.append(
                dict(
                    orbit=c,
                    horizon=h,
                    phases=len(ww),
                    survivors=sum(w in cohorts[h] for w in ww),
                    mean_beta=mean(obs[w, h]["beta"] for w in dynamic)
                    if dynamic
                    else "",
                    mean_scaled_change=mean(obs[w, h]["scaled_change"] for w in dynamic)
                    if dynamic
                    else "",
                    up=sum(obs[w, h]["scaled_change"] > 0 for w in dynamic),
                    down=sum(obs[w, h]["scaled_change"] < 0 for w in dynamic),
                )
            )
        if h == 2:
            continue
        ref = {
            c: abs(float(first[c, h]["error_pooled"]))
            - abs(float(first[c, h]["error_fixed"]))
            for c in firstp
        }
        for name, members in (
            ("matched", cohorts[h]),
            (
                "at_horizon",
                [w for w in ws if (w, h) in obs and obs[w, h]["regime"] == "compact"],
            ),
            ("all", [w for w in ws if (w, h) in obs]),
        ):
            groups = {c: [w for w in members if orbit[w] == c] for c in cycles}
            avail = [c for c in cycles if groups[c]]
            assert len(avail) > 1
            for k in models:
                errors = {w: obs[w, h]["error_" + k] for w in members}
                for unit, units in (
                    ("cycle", [groups[c] for c in avail]),
                    ("word", [[w] for w in members]),
                ):
                    ae = [mean(abs(errors[w]) for w in g) for g in units]
                    signed = [mean(errors[w] for w in g) for g in units]
                    scores.append(
                        dict(
                            cohort=name,
                            horizon=h,
                            weighting=unit,
                            model=k,
                            units=len(units),
                            words=len(members),
                            mape=mean(ae),
                            bias=mean(signed),
                            median_absolute=median(ae),
                            median_signed=median(signed),
                        )
                    )
            gap = {
                w: abs(obs[w, h]["error_pooled"]) - abs(obs[w, h]["error_fixed"])
                for w in members
            }
            by = {c: mean(gap[w] for w in groups[c]) for c in avail}
            for unit, values in (
                ("cycle", list(by.values())),
                ("word", list(gap.values())),
            ):
                paired.append(
                    dict(
                        cohort=name,
                        horizon=h,
                        weighting=unit,
                        n=len(values),
                        mean_gap=mean(values),
                        median_gap=median(values),
                        fixed_wins=sum(v > 0 for v in values),
                        pooled_wins=sum(v < 0 for v in values),
                        ties=values.count(0),
                    )
                )
            if name != "matched":
                continue
            for c in cycles:
                z = groups[c]
                line = dict(
                    horizon=h,
                    cycle=c,
                    n=len(z),
                    absent=int(not z),
                    pooled_minus_fixed=by.get(c, ""),
                    fixed_wins=sum(gap[w] > 0 for w in z),
                    primary_gap=ref[c],
                )
                line.update(
                    {
                        k: mean(abs(obs[w, h]["error_" + k]) for w in z) if z else ""
                        for k in models
                    }
                )
                by_cycle.append(line)
            drop = []
            for c in avail:
                g = mean(by[j] for j in avail if c != j)
                drop.append(g)
                leave.append(
                    dict(horizon=h, omit=c, n=len(avail) - 1, pooled_minus_fixed=g)
                )
            comparison.append(
                dict(
                    horizon=h,
                    original_22=mean(ref.values()),
                    shared=len(avail),
                    original_on_shared=mean(ref[c] for c in avail),
                    replication=mean(by.values()),
                    combined_all_phases_shared=mean(
                        mean([ref[c]] + [gap[w] for w in groups[c]]) for c in avail
                    ),
                )
            )
            decisions.append(
                dict(
                    horizon=h,
                    matched=len(members),
                    cycles=len(by),
                    absent_cycles="|".join(c for c in cycles if c not in by),
                    gap=mean(by.values()),
                    word_gap=mean(gap.values()),
                    drop_min=min(drop),
                    drop_max=max(drop),
                    stable=int(min(drop) > 0),
                    strong=int(mean(by.values()) > 0.03 and min(drop) > 0)
                    if h == 8
                    else "",
                )
            )
    if H == 8:
        joint = []
        for w in ws:
            if (w, 8) not in obs:
                joint.append(
                    dict(
                        rule=w,
                        cycle=orbit[w],
                        matched=0,
                        change4=obs[w, 4]["scaled_change"],
                        change8="",
                        both_up="",
                        both_down="",
                    )
                )
                continue
            a, b = [obs[w, t]["scaled_change"] for t in (4, 8)]
            joint.append(
                dict(
                    rule=w,
                    cycle=orbit[w],
                    matched=int(w in cohorts[8]),
                    change4=a,
                    change8=b,
                    both_up=int(a > 0 and b > 0),
                    both_down=int(a < 0 and b < 0),
                )
            )
        data["direction"] = joint
        for k in ("both_up", "both_down"):
            decisions[0][k] = ""
            decisions[-1][k] = sum(r[k] for r in joint if r["matched"])
    data.update(
        scores=scores,
        paired=paired,
        cycle_scores=by_cycle,
        omissions=leave,
        cycle_changes=changes,
        panels=comparison,
        decision=decisions,
    )
    return data


def dump(data, path, write):
    if write:
        path.mkdir(parents=True, exist_ok=True)
    for name, rows in data.items():
        if not rows:
            continue
        f = io.StringIO()
        writer = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator="\n")
        writer.writeheader()
        for row in rows:
            writer.writerow(
                {
                    k: format(v, ".12g") if type(v) == float else v
                    for k, v in row.items()
                }
            )
        p = path / (name + ".csv")
        if write:
            p.write_text(f.getvalue())
        else:
            text = list(csv.DictReader(io.StringIO(f.getvalue())))
            for r, s in zip(read(p), text, strict=True):
                assert r.keys() == s.keys()
                for key, v in r.items():
                    assert (
                        v == s[key]
                        or ("." in v or "e-" in v)
                        and math.isclose(
                            float(v), float(s[key]), abs_tol=5e-11, rel_tol=1e-10
                        )
                    ), (p, key, v, s[key])


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    H = int(sys.argv[1]) if len(sys.argv) > 1 else 8
    assert H in (2, 4, 8)
    allrows = statistics_by_cycle(evaluate(data(freeze(), H), H), H)
    dump(allrows, Path(sys.argv[2]) if len(sys.argv) > 2 else paired, len(sys.argv) > 2)
    print(
        "Horizon",
        H,
        "T,",
        sum(r["moves"] for r in allrows["stops"]),
        "new moves,",
        sum(r["flag"] for r in allrows["warnings"]),
        "flags,",
        16
        * (
            sum(r["source"] == "physical" for r in allrows["endpoint"])
            + sum(r["status"] == "verified_highway" for r in allrows["stops"])
        ),
        "state hashes",
    )
    for r in allrows["scores"]:
        if r["cohort"] == "matched" and r["weighting"] == "cycle" and r["horizon"] == H:
            print(r)
    for r in allrows.get("decision", []):
        print(r)
