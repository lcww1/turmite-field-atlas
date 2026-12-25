"""Separate diagnostic on COPIES of the saved colours. No natural landing is inferred."""

from prepare import *


def test(field):
    z = (-56, 0, 0)
    g = field.copy()
    req, raw = rawtest()
    trace = []
    touched = []
    for i in range(722):
        c = g.get(z[:2], 0) % 10
        trace.append(dict(offset=i, x=z[0], y=z[1], h=z[2], colour=c, turn=R[c]))
        if i < 152 and z[:2] in req:
            touched.append((i, z[:2]))
        z = move(R, z, g)
    a = trace[152]
    test = dict(
        entry=int((a["x"], a["y"], a["h"]) == (-56, 76, 0)),
        finish=int(z == (77, -77, 2)),
        approach=int(touched == [(150, (-55, 75))]),
        reads=int("".join(str(s["colour"]) for s in trace[152:]) == raw),
        turns=int(
            "".join(s["turn"] for s in trace[152:])
            == "RRLL" * 66 + "RRRL" + "LRRL" * 75 + "LR"
        ),
    )
    return test, trace


def main():
    base = board(seed())
    _, trace = test(base)
    points = {(r["x"], r["y"]) for r in trace}
    rows = []
    last = None
    for r in scans():
        if r["side"] != 152:
            break
        if r["kind"] not in ("I", "C"):
            continue
        f = board(r)
        result, last = test(f)
        writes = sum(f.get(p, 0) - base.get(p, 0) for p in points)
        rows.append(
            dict(
                clock=r["t"],
                departure_sites=len(points),
                writes_since_27T=writes,
                **result,
            )
        )
    save("conditional.csv", rows)
    save("conditional-trace.csv", last)
    print("Conditional only", len(rows), rows[-1])


if __name__ == "__main__":
    main()
