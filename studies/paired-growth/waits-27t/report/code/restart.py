"""Exploratory reforecast for initially shared routes after their first
separation at home. Leave the registered first estimate untouched."""

import holdout, history27
from predict import *


def run(key):
    folder, traffic = (
        (P, exposure(26))
        if key == "new"
        else (ROOT / "reference", exposure(25))
        if key == "old"
        else (history27.folder(int(key)), history27.traffic(int(key)))
    )
    model = holdout.fit(holdout.load("old"))
    data = {r["trial"]: r for r in holdout.load(key)}
    events = defaultdict(list)
    for q in read(P / (key + "-encounters.csv")):
        events[int(q["trial"])].append(integer(q))
    for trial, r, f, j, k, d, end, expected in catalog(folder):
        a = data[trial]
        if not a["start_together"]:
            continue
        q = next(
            (q for q in events[trial] if q["together"] and not q["next_together"]), None
        )
        if q is None:
            continue
        t = q["end"]
        if q["mask"] in (1, 2):
            continue
        digits = history27.fetch((a["clock"], f, [t]))[t]
        b = bytearray(digits[8:])
        need(
            struct.unpack_from("<Q", digits)[0] == q["home"]
            and q["home"] + len(home(b)) == t
        )
        need(b[j] == b[k] == q["next_a"] == q["next_b"])
        rank = q["rank"] - a["opening"]
        old = holdout.forecast(a, model)["first"]
        updated = features(r, b, traffic)
        pred = holdout.forecast(updated, model)["first"]
        side = (updated["a_first"] < updated["b_first"]) - (
            updated["a_first"] > updated["b_first"]
        )
        yield dict(
            group=key,
            trial=trial,
            complete=a["complete"],
            gap=a["gap"],
            reset_at=t,
            spent=rank,
            matched=q["mask"] == 3,
            initial=old,
            revised=rank + pred if pred else "",
            call=side,
            actual=a["side"],
            error_before=max(old / a["gap"], a["gap"] / old)
            if old and a["complete"]
            else "",
            error_after=max((pred + rank) / a["gap"], a["gap"] / (pred + rank))
            if pred and a["complete"]
            else "",
        )


if __name__ == "__main__":
    rows = [q for name in ["21", "22", "23", "24", "old", "new"] for q in run(name)]
    if (P / "restart.csv").exists():
        need(
            read(P / "restart.csv") == [{k: str(v) for k, v in q.items()} for q in rows]
        )
    else:
        save("restart.csv", rows)
    for r in rows:
        if r["group"] == "new":
            print(r)
    good = [r for r in rows if r["error_before"] and r["error_after"]]
    print(
        "complete",
        len(good),
        "improved",
        sum(q["error_before"] > q["error_after"] for q in good),
        "medians",
        *[median(q["error_" + k] for q in good) for k in ("before", "after")],
    )
