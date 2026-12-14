"""Summarise pinned predictions and all cases with no qualifying early event."""

from crossing import *
from statistics import fmean
import hashlib


def wait_record(w, rows, bound):
    s = max(rows)
    e = rows[s]
    return dict(
        rule=w,
        horizon=bound,
        last_side=s,
        last_arrival=e.t,
        censored="crossing" if s % 2 else "wait",
        target_side=s if s % 2 else s + 1,
        elapsed=bound - e.t,
    )


def projected(w, rows, q, d):
    s = q["side"]
    e = rows[s]
    n = s // 2
    start = n - 2 * d
    assert e.t > FIT and d > 0
    exp = strip(s, d)
    assert len(e.projected) == len(e.changes) == len(exp)
    projected = {k: int(ch, 16) for k, ch in zip(exp, e.projected)}
    diffs = dict(zip(exp, e.changes))
    assert all(0 <= v < len(w) for v in projected.values())
    assert all(v >= 0 for v in diffs.values())
    allowed = {(-n, -n), (start - 1, n - 1)}
    mistakes = [k for k in exp if projected[k] != exp[k]]
    wrong = [k for k in exp if diffs[k] != int(k in allowed)]
    turns, first, gap = follow(w, rows, s)
    for k, c, u in zip(first, first.values(), e.deltas):
        p = chart(e, d, k)
        if p in exp:
            assert c == projected[p] and u == diffs[p]
    span, anchor, second, shift, land = geometry(rows, s, d)
    tt, cc = target(s, d)
    tau = 4 * s - 4 * d - 2
    assert tau == len(tt) == len(cc)
    fully_exposed = len(turns) >= tau
    write_event = int(
        not wrong
        and chart(e, d, pose(rows[s - 1])) == (-n, -n)
        and second
        and q["wait"] > 2
    )
    if not mistakes and span and fully_exposed:
        assert gap == tau and land and turns[:tau] == tt and e.trace[:tau] == cc, (
            w,
            s,
            "first passage",
        )
    win = int(q["joint"] and q["inset"] == d)
    assert win == int(
        all(
            (
                span,
                anchor,
                write_event,
                not mistakes,
                land,
                gap == tau,
                turns[:tau] == tt,
                e.trace[:tau] == cc,
            )
        )
    )

    def cell(ps):
        return "" if not ps else " ".join(map(str, ps[0]))

    return dict(
        forecast_d=d,
        predicted=tau,
        pose=anchor,
        within_box=span,
        entry_shift=shift,
        field=int(not mistakes),
        incorrect_colours=len(mistakes),
        first_wrong_colour=cell(mistakes),
        writes=write_event,
        wrong_departure_counts=len(wrong),
        first_wrong_count=cell(wrong),
        wait_writes=sum(diffs.values()),
        corner_writes=diffs[-n, -n],
        upper_writes=diffs[start - 1, n - 1],
        penultimate=second,
        duration=int(gap == tau) if gap or fully_exposed else "",
        arrival=land if gap else "",
        ordered=int(turns[:tau] == tt) if fully_exposed else "",
        raw=int(e.trace[:tau] == cc) if fully_exposed else "",
        hit=win if gap else "",
    )


def compute(train, test, check=False):
    frozen, early = training(train)
    root = [q for q in read(DATA / "predictions.csv")]
    assert [{k: str(v) for k, v in q.items()} for q in frozen] == root
    allq = []
    forecasts = []
    waiting = []
    byrule = []
    states = []
    expected = {r["atlas"]: r for r in read(DATA / "controls_later.csv")}
    known = {(r["word"], int(r["t"])): r for r in read(DATA / "previous_samples.csv")}
    ext_count = 0
    for plan in frozen:
        w = plan["rule"]
        fam = plan["family"]
        d = plan["inset"]
        old, leg, past = events(train, w, FIT)
        rows, _, state = events(test, w, END)
        for t, vals in state.items():
            if t <= FIT:
                assert vals == past[t], (w, t, "decoder disagreement")
            if not plan["control"]:
                q = known[w, t]
                assert vals == tuple(
                    int(q[k]) for k in ("area", "width", "height", "x", "y", "heading")
                )
                ext_count += 1
            states.append(
                dict(
                    rule=w,
                    t=t,
                    area=vals[0],
                    width=vals[1],
                    height=vals[2],
                    x=vals[3],
                    y=vals[4],
                    h=vals[5],
                )
            )
        for side, a in old.items():
            b = rows[side]
            assert all(
                getattr(a, k) == getattr(b, k)
                for k in ("x", "y", "h", "l", "r", "b", "u", "s", "t", "area", "pre2")
            )
            assert b.trace.startswith(a.trace)
        earlyrows = {q["side"]: q for q in early if q["rule"] == w}
        outcomes = classify(w, rows)
        allq.extend(outcomes)
        late = []
        score = []
        for q in outcomes:
            s = q["side"]
            if q["start"] <= FIT:
                a = earlyrows[s]
                if a["gap"]:
                    assert q == a, (w, s, a, q)
                else:
                    assert not q["gap"] or q["start"] + q["gap"] > FIT
                continue
            late.append(q)
            e = rows[s]
            if d:
                row = projected(w, rows, q, d)
                score.append(row)
            else:
                assert not (e.projected or e.changes)
                row = {}
            forecasts.append(
                dict(
                    rule=w,
                    family=fam,
                    control=plan["control"],
                    side=s,
                    even_t=q["even"],
                    start=q["start"],
                    wait=q["wait"],
                    gap=q["gap"],
                    observed_match=q["joint"],
                    observed_inset=q["inset"] if q["joint"] else "",
                    **row,
                )
            )
        waiting.append(wait_record(w, old, FIT))
        waiting.append(wait_record(w, rows, END))
        late_done = [q for q in late if q["gap"]]
        scored = [q for q in score if q["hit"] != ""]
        hits = sum(r["hit"] for r in scored)
        continuation = 0
        prev = plan["last_side"]
        if prev:
            for q in late:
                if q["side"] == prev + 2 and q["linked"] and q["inset"] == d:
                    continuation += 1
                    prev += 2
                else:
                    break
        byrule.append(
            dict(
                **plan,
                side100=max(rows),
                late_odd=len(late),
                late_complete=len(late_done),
                open_crossings=len(late) - len(late_done),
                open_wait=int(max(rows) % 2 == 0),
                spanning=sum(
                    p["start"] <= FIT and p["gap"] != "" and p["start"] + p["gap"] > FIT
                    for p in outcomes
                ),
                late_any=sum(q["joint"] for q in late),
                late_links=sum(q["linked"] for q in late),
                overall_streak=max([q["streak"] for q in outcomes] + [0]),
                eligible=len(scored),
                hits=hits,
                rate=format(hits / len(scored), ".8f") if scored else "",
                continued=continuation if d else "",
            )
        )
        if plan["control"]:
            v = expected[w]
            assert (max(rows), len(late), len(late_done), hits) == tuple(
                int(v[k]) for k in ("side100", "new_odd", "complete", "joint")
            ), (w, byrule[-1])
    assert ext_count == 17 * 6
    actual = [r for r in byrule if not r["control"]]
    families = []
    for f in sorted({r["family"] for r in actual}):
        xs = [r for r in actual if r["family"] == f]
        scored = [r for r in xs if r["eligible"]]
        families.append(
            dict(
                family=f,
                rules=len(xs),
                with_d=sum(bool(r["inset"]) for r in xs),
                linked_rules=sum(bool(r["links"]) for r in xs),
                opportunities=sum(r["late_complete"] for r in xs),
                scored_rules=len(scored),
                scored=sum(r["eligible"] for r in scored),
                hits=sum(r["hits"] for r in scored),
                mean_rule_rate=format(
                    fmean(r["hits"] / r["eligible"] for r in scored), ".8f"
                )
                if scored
                else "",
            )
        )
    fields = [
        "forecast_d",
        "predicted",
        "pose",
        "within_box",
        "entry_shift",
        "field",
        "incorrect_colours",
        "first_wrong_colour",
        "writes",
        "wrong_departure_counts",
        "first_wrong_count",
        "wait_writes",
        "corner_writes",
        "upper_writes",
        "penultimate",
        "duration",
        "arrival",
        "ordered",
        "raw",
        "hit",
    ]
    for r in forecasts:
        for k in fields:
            r.setdefault(k, "")
    for file, xs in [
        ("early-crossings", early),
        ("crossings", allq),
        ("later-tests", forecasts),
        ("censored", waiting),
        ("rules", byrule),
        ("families", families),
        ("landmark-states", states),
    ]:
        save(DERIVED / (file + ".csv"), xs, check)
    for name in [
        "matches",
        "links",
        "late_odd",
        "late_complete",
        "open_wait",
        "late_any",
        "late_links",
        "eligible",
        "hits",
    ]:
        print(name, sum(r[name] for r in actual))
    print(
        "forecasts",
        sum(bool(r["inset"]) for r in actual),
        "scored rules",
        sum(bool(r["eligible"]) for r in actual),
    )
    for xs in [
        [r["hits"] / r["eligible"] for r in actual if r["eligible"]],
        [float(r["mean_rule_rate"]) for r in families if r["mean_rule_rate"] != ""],
    ]:
        print("Mean", len(xs), fmean(xs) if xs else "not estimable")


if __name__ == "__main__":
    compute(DATA / "early", DATA / "late", "--check" in sys.argv)
