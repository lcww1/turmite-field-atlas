"""Descriptive landmark comparison. Chosen after the panel was measured."""

from compare import rows, save, formatted
from collections import defaultdict
from pathlib import Path
from statistics import median


def make():
    panel = [r for r in rows("walks.csv") if r["panel"] == "suffix_flip"]
    observed = {
        r["number"]: r for r in rows("samples.csv.gz") if r["clock"] == "1000000000"
    }
    projected = {
        (z["number"], int(z["clock"]) + 1): z
        for z in rows("approaches.csv")
        if z["kind"] == "longest"
    }
    records = []
    for q in panel:
        n = q["number"]
        assert q["status_1e9"] == "finite"
        z = observed[n]
        a = projected.get((n, int(z["failed_move"])))
        records.append(
            dict(
                number=n,
                source_number=q["source_number"],
                period=188 if q["origin"] == "LRRLRRRL" else 252,
                match_1e9=z["match"],
                edits_1e9=a["edits"] if a else "",
                match_1e10=q["best_failed_run"],
                status_1e10=q["status_1e10"],
                path=q["path"],
            )
        )
    return records


def metrics(records):
    out = []
    for p in (188, 252):
        for field in ("match_1e9", "edits_1e9", "match_1e10"):
            groups = defaultdict(list)
            for r in records:
                if r["period"] != p:
                    continue
                if field == "edits_1e9" and r[field] in ("", "-1"):
                    continue
                groups[r["status_1e10"]].append(int(r[field]))
            x = groups["target"]
            y = groups["finite"]
            better = 0
            ties = 0
            for a in x:
                for b in y:
                    better += a < b if field == "edits_1e9" else a > b
                    ties += a == b
            out.append(
                dict(
                    period=p,
                    field=field,
                    target_n=len(x),
                    target_median=median(x),
                    finite_n=len(y),
                    finite_median=median(y),
                    pairs=len(x) * len(y),
                    wins=better,
                    ties=ties,
                    rank_fraction=f"{(better + ties / 2) / (len(x) * len(y)):.6f}",
                )
            )
    return out


def check():
    records = make()
    assert Path("signals.csv").read_text() == formatted(records)
    assert Path("rank-summary.csv").read_text() == formatted(metrics(records))


if __name__ == "__main__":
    cohort = make()
    save("signals.csv", cohort)
    save("rank-summary.csv", metrics(cohort))
    check()
