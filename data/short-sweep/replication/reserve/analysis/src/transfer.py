"""Do the previous 22 deep runs forecast the remaining members of their own cycles?
Exploratory diagnostic, separate from the frozen four-model comparison."""

import csv
import hashlib
import io
import sys
from pathlib import Path
from statistics import mean


def read(p):
    return list(csv.DictReader(open(p)))


def emit(p, rows, create):
    text = io.StringIO()
    out = csv.DictWriter(text, fieldnames=list(rows[0]), lineterminator="\n")
    out.writeheader()
    out.writerows(rows)
    if create:
        with p.open("x") as f:
            f.write(text.getvalue())
    else:
        assert p.read_text() == text.getvalue(), p


def canonical(w):
    return min(
        w0[i:] + w0[:i]
        for w0 in (w, w.translate(str.maketrans("LR", "RL")))
        for i in range(len(w0))
    )


def prep(new):
    cohort = read("freeze/selection.csv")
    ref = {
        (r["orbit"], int(r["horizon"])): r
        for r in read("analysis/primary/endpoint.csv")
    }
    targets = {r["rule"]: r for r in read("freeze/predictions.csv")}
    for r in cohort:
        w, c = r["rule"], r["orbit"]
        assert (
            canonical(w) == c
            and hashlib.sha256(w.encode("ascii")).hexdigest() == r["digest"]
        )
        chosen = min(q["digest"] for q in cohort if q["orbit"] == c) == r["digest"]
        assert (
            chosen
            == bool(int(r["selected"]))
            == (w == ref[c, 2]["rule"])
            == (w not in targets)
        )
    cs = sorted({v["cycle"] for v in targets.values()})
    assert len(cs) == 21 and set(c for c, h in ref) - set(cs) == {"LLLLRRLR"}
    rows = []
    for h in (4, 8):
        for w, p in targets.items():
            for c in cs:
                r = ref[c, h]
                assert r["rule"] == ref[c, 2]["rule"] and r["regime"] == "compact"
                rows.append(
                    dict(
                        rule=w,
                        cycle=p["cycle"],
                        horizon=h,
                        source=r["rule"],
                        source_cycle=c,
                        same=int(c == p["cycle"]),
                        numerator=int(r["area"]) * int(p["area_2T"]),
                        denominator=int(ref[c, 2]["area"]),
                    )
                )
    emit(Path("analysis/explore/transfer.csv"), rows, new)
    return rows


def score(preds, base, create):
    obs = {(r["rule"], int(r["horizon"])): r for r in read(base / "endpoint.csv")}
    out = base.parent / "explore"
    summary = []
    cycles = []
    detail = []
    for h in (4, 8):
        members = [
            w
            for w, t in obs
            if t == h
            and all(
                (w, t0) in obs and obs[w, t0]["regime"] == "compact"
                for t0 in (2, 4, 8)
                if t0 <= h
            )
        ]
        if not members:
            continue
        for w in members:
            r = obs[w, h]
            z = [p for p in preds if p["rule"] == w and p["horizon"] == h]

            def err(p):
                v = p["denominator"] * int(r["area"])
                return 100 * abs(p["numerator"] - v) / v

            (same,) = [err(p) for p in z if p["same"]]
            others = [err(p) for p in z if not p["same"]]
            assert len(others) == 20
            fixed = abs(float(r["error_fixed"]))
            detail.append(
                dict(
                    rule=w,
                    cycle=r["orbit"],
                    horizon=h,
                    same=same,
                    other=mean(others),
                    fixed=fixed,
                    other_minus_same=mean(others) - same,
                    same_minus_fixed=same - fixed,
                )
            )
        for c in sorted({obs[w, h]["orbit"] for w in members}):
            z = [r for r in detail if r["cycle"] == c and r["horizon"] == h]
            cycles.append(
                dict(
                    cycle=c,
                    horizon=h,
                    n=len(z),
                    **{k: mean(r[k] for r in z) for k in list(z[0])[3:]},
                )
            )
        z = [r for r in cycles if r["horizon"] == h]
        row = dict(
            horizon=h,
            n=len(members),
            cycles=len(z),
            **{k: mean(r[k] for r in z) for k in list(z[0])[3:]},
        )
        for k in ("other_minus_same", "same_minus_fixed"):
            vals = [r[k] for r in z]
            row[k + "_positive"] = sum(v > 0 for v in vals)
            row[k + "_drop_min"] = (sum(vals) - max(vals)) / (len(vals) - 1)
            row[k + "_drop_max"] = (sum(vals) - min(vals)) / (len(vals) - 1)
        summary.append(row)
        print(row)
    assert len(summary) == 2
    for key, rows in (("words", detail), ("cycles", cycles), ("summary", summary)):
        emit(out / (key + ".csv"), rows, create)


if __name__ == "__main__":
    assert __debug__
    mode = sys.argv[1]
    assert mode in ("--lock", "--write", "--check")
    p = prep(mode == "--lock")
    if mode != "--lock":
        score(p, Path("analysis/tables"), mode == "--write")
