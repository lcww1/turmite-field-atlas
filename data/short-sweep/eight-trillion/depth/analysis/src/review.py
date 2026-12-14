"""Offline audit of the compact panel. Run from its root, using Python 3.11+ and numpy."""

import csv, hashlib, json, math, subprocess, sys, tempfile, io
from pathlib import Path
from statistics import mean, median, stdev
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
                == "51626814ea3f4d3dee09cad5711596456d41e9f81ae56b1495cc611efb35ba57"
            )
        for line in p.read_text().splitlines():
            a, b = line.split()
            if b.startswith("build/"):
                continue
            assert sha(Path(b)) == a, b
    with tempfile.TemporaryDirectory() as tmp:
        z = Path(tmp)
        (z / "anchors").mkdir()
        subprocess.run(
            [sys.executable, "-B", plan / "select_words.py", root / "input", z],
            check=True,
        )
        for f in z.rglob("*"):
            if not f.is_file():
                continue
            other = plan / f.relative_to(z)
            if f.name != "predictions.csv":
                assert f.read_bytes() == other.read_bytes()
                continue
            for a, b in zip(read(f), read(other), strict=True):
                for k in a:
                    assert (
                        a[k] == b[k]
                        or (k in models or "_" in k)
                        and math.isclose(float(a[k]), float(b[k]), rel_tol=1e-13)
                    )
    return read(plan / "predictions.csv")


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


def recount(w, h, ep, expected):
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
        if H == 8:
            assert rec.is_file(), w
            lines = rec.read_text().splitlines()
        elif H == 2:
            lines = (plan / "anchors" / w).read_text().splitlines()[:83]
        else:
            lines = (Path("work/live") / (w + ".samples")).read_text().splitlines()[:91]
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
            info = recount(w, h, ep, digest)
            t, area, b, height, x, y, d, *_ = ep
            before = obs[t // 2][1]
            beta = math.log2(area / before)
            fill = area / (b * height)
            square = fill >= 0.90 and info["circ4"] < 2 and info["eps4"] >= 0.10
            regime = (
                "square"
                if square
                else "compact"
                if 0.58 <= beta <= 0.76 and fill >= 0.45
                else "other"
            )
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


def metric(name, cohort, h, a):
    avg = mean(a)
    return dict(
        cohort=cohort,
        horizon=h,
        metric=name,
        n=len(a),
        mean=avg,
        median=median(a),
        standard_error=stdev(a) / math.sqrt(len(a)),
        positive=sum(x > 0 for x in a),
        negative=sum(x < 0 for x in a),
        ties=sum(x == 0 for x in a),
        drop_min=(sum(a) - max(a)) / (len(a) - 1),
        drop_max=(sum(a) - min(a)) / (len(a) - 1),
    )


def evaluate(data, H):
    obs = {(r["rule"], r["horizon"]): r for r in data["endpoint"]}
    ws = [r["rule"] for r in data["stops"]]
    hs = [h for h in (2, 4, 8) if h <= H]

    def upto(w, h):
        return all(obs[w, j]["regime"] == "compact" for j in hs if j <= h)

    matched = [w for w in ws if upto(w, H)]
    assert len(matched) > 2
    stats = []
    scores = []
    for h in hs:
        for name, cohort in [
            ("matched", matched),
            ("at_horizon", [w for w in ws if obs[w, h]["regime"] == "compact"]),
            ("all", ws),
        ]:

            def a(k, end=h):
                return [obs[w, end][k] for w in cohort]

            def report(label, col):
                stats.append(metric(label, name, h, col))

            for label in ("beta", "scaled", "scaled_change"):
                report(label, a(label))
            report("departure", [abs(v - 2 / 3) for v in a("beta")])
            if h == 2:
                continue
            report("beta_change", [x - y for x, y in zip(a("beta"), a("beta", h // 2))])
            report(
                "departure_change",
                [
                    abs(x - 2 / 3) - abs(y - 2 / 3)
                    for x, y in zip(a("beta"), a("beta", h // 2))
                ],
            )
            for k in models:
                errors = a("error_" + k)
                scores.append(
                    dict(
                        cohort=name,
                        horizon=h,
                        model=k,
                        n=len(errors),
                        mape=mean(map(abs, errors)),
                        median_absolute=median(map(abs, errors)),
                        bias=mean(errors),
                        median_signed=median(errors),
                    )
                )
                report("absolute_" + k, list(map(abs, errors)))
                report("signed_" + k, errors)
                if k != "pooled":
                    report(
                        "pooled_minus_" + k,
                        [abs(x) - abs(y) for x, y in zip(a("error_pooled"), errors)],
                    )
    data.update(stats=stats, scores=scores)
    if H == 8:
        gap = next(
            r
            for r in stats
            if r["cohort"] == "matched"
            and r["horizon"] == 8
            and r["metric"] == "pooled_minus_fixed"
        )
        trigger = abs(gap["mean"]) > 0.03 and gap["drop_min"] * gap["drop_max"] > 0

        def both(sign):
            return sum(
                all(sign * obs[w, h]["scaled_change"] > 0 for h in (4, 8))
                for w in matched
            )

        data["decision"] = [
            dict(
                matched=len(matched),
                both_up=both(1),
                both_down=both(-1),
                gap=gap["mean"],
                stable_score_trigger=int(trigger),
                growth_trigger=int(max(both(1), both(-1)) >= 17),
                exits=0,
                eligible=int(trigger or max(both(1), both(-1)) >= 17),
            )
        ]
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
    allrows = evaluate(data(freeze(), H), H)
    dump(allrows, Path(sys.argv[2]) if len(sys.argv) > 2 else paired, len(sys.argv) > 2)
    print(
        "Horizon",
        H,
        "T,",
        sum(r["moves"] for r in allrows["stops"]),
        "new moves,",
        sum(r["flag"] for r in allrows["warnings"]),
        "flags,",
        16 * len(allrows["endpoint"]),
        "state hashes",
    )
    for r in allrows["scores"]:
        if r["cohort"] == "matched":
            print(r)
    for r in allrows.get("decision", []):
        print(r)
