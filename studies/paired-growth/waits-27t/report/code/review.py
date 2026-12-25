"""Read-only cross-check of short witnesses and reported quantitative claims.
Use from the parent of report, with report/code and report/witness on PYTHONPATH."""

from pathlib import Path
import sys, struct, contextlib, io
from collections import Counter
import history27, predict, holdout, waits, analogues, circuit27, shortcut
from observe import P, read, need, records
from statistics import median


def check(values, rows):
    need(len(values) == len(rows), "count", len(values), len(rows))
    for m, t in zip(values, rows):
        need({k: str(v) for k, v in m.items()} == t, "row", m, t)


def group(key, table, folder, grouping, model, verify=False):
    allrows = [waits.integer(q) for q in read(folder / "translated.csv")]
    pairs = analogues.verify(allrows, (folder / "analogues.bin").read_bytes(), False)
    if key == "new":
        check(pairs, read(P / "analogues.csv"))
    rows = holdout.load(key)
    trials = list(waits.catalog(folder))
    need(len(trials) == sum(bool(r["switch"]) for r in allrows) == len(rows))
    ports = {int(q["trial"]): q for q in read(P / (key + "-ports.csv"))}
    for r, (i, w, f, j, k, o, end, expected) in zip(rows, trials, strict=True):
        need(
            i == r["trial"]
            and w["after_open"] == r["clock"]
            and (expected is not None) == bool(r["complete"])
        )
        need(
            r["gap"]
            == (w["split_rank"] if r["complete"] else w["trips"] - 1)
            - w["opening_rank"]
        )
        if r["complete"]:
            need(
                (r["gap"] - r["both"]) % 2 == 1 and (w["up_a"] - w["up_b"]) == r["side"]
            )
        need((i in ports) == (not r["start_mask"]))
        if i in ports:
            z = ports[i]
            need(int(z["max_score_x60"]) == -r["first"])
            if r["changed"]:
                x, y = (int(z["switch_" + h]) for h in ("x", "y"))
                need(
                    predict.price(f[waits.ix(x, y)]) == int(z["switch_visits"])
                    and int(z["switch_read"]) in (0, 4)
                )
        if verify:
            features = predict.features(w, f, table)
            need(all(r[k] == v for k, v in features.items()), i, "predictor")
    out = []
    for title, group_rows in grouping:
        with contextlib.redirect_stdout(io.StringIO()):
            out.extend(holdout.assess(title, group_rows, model))
    print(
        key,
        len(allrows),
        "placements",
        len(rows),
        "switches",
        sum(r["complete"] for r in rows),
        "splits",
    )
    return out


def main():
    deep = "--features" in sys.argv
    previous = holdout.load("old")
    model = holdout.fit(previous)
    need(model[0] == 150036688885.75)
    old = Path("report/reference")
    scores = []
    for n in range(21, 25):
        key = str(n)
        scores.extend(
            group(
                key,
                history27.traffic(n),
                history27.folder(n),
                [(key, holdout.load(key))],
                model,
                deep,
            )
        )
    check(scores, read(P / "historical-scores.csv"))
    scores = group(
        "old", predict.exposure(25), old, [("development", previous)], model, deep
    )
    current = holdout.load("new")
    starts = read(P / "translated.csv")
    key = lambda r: tuple(int(r[k]) for k in ("x", "y", "rotation"))
    seen = {key(r) for r in read(old / "translated.csv")}
    strict = []
    for r, z in zip(current, read(P / "estimates.csv"), strict=True):
        w = starts[r["trial"]]
        keep = int(w["checkpoint"]) >= 26200000000000 and key(w) not in seen
        if keep:
            strict.append(r)
        need(
            int(z["strict"]) == keep
            and int(z["trips"]) == r["gap"]
            and int(z["actual"]) == r["side"]
        )
        need(int(z["trial"]) == r["trial"] and int(z["after"]) == r["clock"])
        estimate = holdout.forecast(r, model)
        need(all(z[n] == ("" if v is None else str(v)) for n, v in estimate.items()))
    scores += group(
        "new",
        predict.exposure(26),
        P,
        [("new", current), ("strict", strict)],
        model,
        deep,
    )
    check(scores, read(P / "comparison.csv"))
    batch = list(circuit27.chain.frames())
    with contextlib.redirect_stdout(io.StringIO()):
        predictions, entries, links = circuit27.check(batch, True)
    for v, k in [
        (predictions, "prospective"),
        (entries, "openings"),
        (links, "links"),
        (list(shortcut.explain(batch)), "shortcuts"),
    ]:
        check(v, read(P / (k + ".csv")))
    import ten

    check(ten.describe((ten.W / "ten.bin").read_bytes()), read(P / "pair-history.csv"))
    grid = list(records("report/raw/walk"))
    need(
        len(grid) == 101
        and all(
            r["t"] == 26 * 10**12 + i * 10**10 and r["side"] == 152
            for i, r in enumerate(grid)
        )
    )
    resume = Path("report/resume/twenty-seven-trillion.bin").read_bytes()
    need(ten.tally(resume) == [(10, ten.T + 242), (10, ten.T + 243)])
    with Path("report/raw/walk.bin").open("rb") as f:
        prev = None
        for row in grid:
            f.seek(row["off"])
            raw = f.read(321024)
            cells = list(struct.iter_unpack("<QQ", raw))
            need(
                sum(a for a, b in cells) == row["t"]
                and max(b for a, b in cells) == row["t"]
            )
            if prev is not None:
                need(all(p <= q and t <= s for (p, t), (q, s) in zip(prev, cells)))
            prev = cells
        need(raw == resume)
    print(
        "Checked forecast scores, split parity, first changes, centre circuits and all 101 ledgers."
    )


if __name__ == "__main__":
    main()
