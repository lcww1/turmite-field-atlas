"""Diagnostics separated from the fixed ranking and side tests."""

from holdout import *
from statistics import median
import shortcut, chain


def summary(group, a, ports):
    full = [q for q in a if q["complete"]]
    closed = [q for q in full if not q["start_mask"]]
    events = [ports[q["trial"]] for q in closed]
    need(all(int(q["switch_visits"]) > 0 for q in events))
    return dict(
        group=group,
        switched=len(a),
        split=len(full),
        censored=len(a) - len(full),
        immediate=len(full) - len(closed),
        minimum=min(q["gap"] for q in full),
        median=median(q["gap"] for q in full),
        maximum=max(q["gap"] for q in full),
        no_pair=sum(not q["pair"] for q in full),
        no_both=sum(not q["both"] for q in full),
        touch_median=median(q["touched"] for q in full),
        switch_median=median(q["changed"] for q in full),
        eligible=len(closed),
        initial_touch_top=sum(int(r["touch_best"]) for r in events),
        initial_switch_top=sum(int(r["switch_best"]) for r in events),
        initial_switch_top3=sum(int(r["switch_rank"]) <= 3 for r in events),
        share_touch=median(q["first_touch"] / q["gap"] for q in closed),
        share_switch=median(q["first_switch"] / q["gap"] for q in closed),
        share_longest=median(q["longest_gap"] / q["gap"] for q in closed),
    )


if __name__ == "__main__":
    results = []
    for field in ["21", "22", "23", "24", "old", "new"]:
        a = load(field)
        ports = {int(r["trial"]): r for r in read(P / (field + "-ports.csv"))}
        results.append(summary(field, a, ports))
    select = {int(q["trial"]) for q in read(P / "estimates.csv") if int(q["strict"])}
    results.append(summary("strict", [q for q in a if q["trial"] in select], ports))
    save("summary.csv", results)
    out = list(shortcut.explain(chain.frames()))
    save("shortcuts.csv", out)
    for g in results[-2:]:
        print(g)
    print(out)
    earlier = {
        (v["x"], v["y"], v["rotation"]) for v in read(ROOT / "reference/translated.csv")
    }
    rows = read(P / "translated.csv")
    print(
        "Original keys repeated in this window",
        sum((r["x"], r["y"], r["rotation"]) in earlier for r in rows),
    )
    print(
        "Strict placements",
        sum(
            int(r["checkpoint"]) >= 26200000000000
            and (r["x"], r["y"], r["rotation"]) not in earlier
            for r in rows
        ),
    )
    print("Counts", len(rows), len({r["home"] for r in rows}), "homes")
    q = [r for r in read(P / "estimates.csv") if r["complete"] == "1" and r["first"]]
    print(
        "Worst factor",
        max(
            (
                max(
                    float(v["first"]) / int(v["trips"]),
                    int(v["trips"]) / float(v["first"]),
                ),
                v["trial"],
                v["trips"],
                v["first"],
                v["strict"],
            )
            for v in q
        ),
    )
