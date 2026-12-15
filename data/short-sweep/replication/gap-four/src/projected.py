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


