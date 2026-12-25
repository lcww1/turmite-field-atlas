"""Holdout comparison using forecast boards only. Evaluate against saved outcomes."""

from race29 import *
from order30 import order
from ast import literal_eval


def main():
    folder = Path("work/preview") if "--live" in sys.argv else P
    eligible = {
        ident(r)
        for r in read(folder / "windows.csv")
        if int(r["checkpoint"]) >= 29500000000000
    }
    calls = {}
    for name in ("frozen", "changed"):
        for meta, d in frozen(folder / (name + ".bin")):
            if ident(meta) not in eligible or meta["access"]["reason"] != "open":
                continue
            key = (*ident(meta), meta["stage"])
            need(key not in calls)
            calls[key] = order(meta["access"], d)
    rows = []
    for r in read(folder / "site-scores.csv"):
        if (
            r["cohort"] == "earlier"
            or ident(r) not in eligible
            or r["model"] != "route_" + r["action"]
        ):
            continue
        tag = (*ident(r), r["stage"])
        j = ix(*literal_eval(r["actual"]))
        ranked = calls[tag]["order_" + r["action"]]
        found = ranked.index(j) + 1
        rows.append(
            r
            | dict(
                order_guess=str((ranked[0] % 132 - 55, ranked[0] // 132 - 76)),
                order_rank=found,
                order_correct=int(found == 1),
                delta=int(found == 1) - int(r["hit"]),
            )
        )
    if not rows:
        return
    dump(folder, "order-cases", rows)
    summary = defaultdict(list)
    for r in rows:
        labels = (
            ["extra"]
            if r["group"] == "extra"
            else ["all"] + (["primary"] if int(r["strict"]) else [])
        )
        for label in labels:
            summary[r["cohort"], label, r["stage"], r["action"]].append(r)
    out = []
    for (cohort, sample, stage, action), data in sorted(summary.items()):
        out.append(
            dict(
                cohort=cohort,
                sample=sample,
                stage=stage,
                action=action,
                n=len(data),
                original=sum(int(r["hit"]) for r in data),
                order=sum(r["order_correct"] for r in data),
                improved=sum(r["delta"] == 1 for r in data),
                spoiled=sum(r["delta"] == -1 for r in data),
            )
        )
    dump(folder, "order-summary", out)
    print(len(rows), "held-out comparisons before splitting by group")


if __name__ == "__main__":
    main()
