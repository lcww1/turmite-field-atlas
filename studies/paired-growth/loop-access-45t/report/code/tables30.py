"""Reconstruct site-level results from the archived home boards and traces."""

from sites30 import *
from ast import literal_eval


def main():
    base = Path("work/preview") if "--live" in sys.argv else P
    cases = read(base / "site-cases.csv")
    races = {
        ident(r): r for p in ["", "control-"] if "--live" not in sys.argv or (base / (p + "race.csv")).exists() for r in read(base / (p + "race.csv"))
    }
    labels = defaultdict(list)
    contacts = iter(blocks(base / "site-contact.bin"))
    before = iter(blocks(base / "site-before.bin"))
    frames = {}
    for name in ["changed", "frozen"]:
        for r, d in frozen(base / (name + ".bin")):
            frames[(*ident(r), r["stage"])] = (r, d)
    traces = defaultdict(list)

    def index(r):
        return r["cohort"], *ident(r), r["stage"]

    for r in read(base / "site-traces.csv"):
        traces[index(r)].append(r)
    raw = read(base / "site-scores.csv")
    scores = defaultdict(dict)
    for r in raw:
        scores[index(r)][r["action"], r["model"]] = r
    for row in cases:
        past = row["cohort"] == "earlier"
        if not past:
            tags = (
                ["extra"]
                if row["group"] == "extra"
                else ["all"] + (["primary"] if row["strict"] == "1" else [])
            )
            for tag in tags:
                labels[row["cohort"], tag, row["stage"]].append(row)
            meta, d = frames[(*ident(row), row["stage"])]
            plan = meta["access"]
            need(meta["clock"] == int(row["clock"]) and plan["reason"] == row["reason"])
            need(plan == estimate(meta, d)["access"])
        if row["reason"] != "open":
            continue
        for action, fields in [("visit", contacts), ("switch", before)]:
            if not row[action + "_clock"]:
                continue
            board = bytearray(next(fields))
            g = board.copy()
            tr = home(g)
            h = int(row[action + "_home"])
            need(
                h + len(tr) == int(row["close" if action == "switch" else "visit_end"])
            )
            x, y, k, v = tr[int(row[action + "_clock"]) - h]
            need(
                (x, y) == literal_eval(row[action + "_site"])
                and v == int(row[action + "_read"])
            )
            if past:
                continue
            candidates = {s[0]: s for s in plan["sites"]}
            j = ix(x, y)
            need(k == candidates[j][1])
            for model in methods[action]:
                score = scores[index(row)][action, model]
                order = plan[model]
                need(point(order[0]) == score["guess"] and point(j) == score["actual"])
                need(
                    order.index(j) + 1 == int(score["rank"])
                    and len(order) == int(score["n"])
                )
                need(
                    int(score["hit"]) == int(order[0] == j)
                    and int(score["top3"]) == int(j in order[:3])
                )
                need(
                    int(score["same_side"])
                    == int(candidates[order[0]][2] == candidates[j][2])
                )
            p, q = poses(meta)
            need(rings(d, p, q) == rings(board, p, q))
            if action == "switch":
                c = rings(g, p, q)
                need(
                    mask(c) == int(row["after_mask"])
                    and int(p in c[1]) == int(row["reunited"])
                )
                actual = first_trace(board, p, q, h, {})
                want = traces[index(row)]
                need(
                    len(actual) == len(want)
                    and all(
                        str(value) == given[k]
                        for a, given in zip(actual, want)
                        for k, value in a.items()
                    )
                )
    need(next(contacts, None) == next(before, None) == None)
    summary = []
    for (cohort, tag, stage), group in sorted(labels.items()):
        opened = [r for r in group if r["reason"] == "open"]
        touches = [r for r in opened if r["visit_clock"]]
        shifts = [r for r in opened if r["switch_clock"]]
        done = [r for r in shifts if r["winner"] != "0"]
        first = [
            r for r in shifts if stage == "C" and int(races[ident(r)]["first_side"])
        ]
        clocks = [int(r["cut_after"]) for r in shifts if r["cut_after"]]
        info = dict(
            cohort=cohort,
            sample=tag,
            stage=stage,
            boards=len(group),
            eligible=len(opened),
            attached=sum(r["reason"] == "attached" for r in group),
            shared=sum(r["reason"] == "shared" for r in group),
            contacts=len(touches),
            switches=len(shifts),
            same_site=sum(r["visit_site"] == r["switch_site"] for r in shifts),
            same_side=sum(r["visit_side"] == r["switch_side"] for r in shifts),
            cut=len(clocks),
            median_cut=median(clocks) if clocks else "",
            retained=sum(int(r["retained"]) for r in shifts),
            no_link=sum(r["after_mask"] == "0" for r in shifts),
            both=sum(r["after_mask"] == "3" for r in shifts),
            one=sum(r["after_mask"] in ("1", "2") for r in shifts),
            next_solo=sum(int(r["next_solo"]) != 0 for r in shifts),
            winners=len(done),
            switch_won=sum(r["switch_side"] == r["winner"] for r in done),
            last_side_calls=len(first),
            same_as_last=sum(
                races[ident(r)]["first_side"] == r["switch_side"] for r in first
            ),
        )
        for action, observed in [("visit", touches), ("switch", shifts)]:
            gain = cost = 0
            for r in observed:
                sr = scores[index(r)]
                inc = int(sr[action, "route_" + action]["hit"]) - int(
                    sr[action, action]["hit"]
                )
                gain += inc > 0
                cost += inc < 0
            info[action + "_gains"] = gain
            info[action + "_losses"] = cost
        summary.append(info)
    dump(base, "outcomes", summary)
    totals = list(
        summarize(
            [
                {
                    **r,
                    **{
                        k: int(r[k])
                        for k in ["strict", "hit", "rank", "same_side", "top3"]
                    },
                    "uniform": float(r["uniform"]),
                }
                for r in raw
            ]
        )
    )
    verify(totals, base / "site-summary.csv")
    print("Checked", len(cases), "home records and", len(raw), "ranking outcomes.")


def blocks(file):
    with file.open("rb") as f:
        while d := f.read(20064):
            need(len(d) == 20064)
            yield d


if __name__ == "__main__":
    main()
