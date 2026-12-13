"""Compare first-read evidence with the geometric hypotheses of first_growth."""

import sys
from pathlib import Path

from score_long import alignment, poses
from tabulate import base, get, need, save
from transfer import D, records


def inspect(w, v):
    s, _t, x, y, h, west, east, south, north, trace, _prev, gap, (_orientation, a, _b) = v
    n = s // 2
    d = n - a
    start = n - 2 * d
    # Fixed coordinate chart. A northward entry becomes (start,n). Do not
    # choose a new orientation or shift by comparing patterns.
    (ex, ey), (nx, ny) = D[(h + 1) % 4], D[h]

    def chart(u, v):
        return (start + (u - x) * ex + (v - y) * ey, n + (u - x) * nx + (v - y) * ny)

    corners = [chart(u, v) for u in (west, east) for v in (south, north)]
    span = (
        min(y for x, y in corners) == -n
        and max(y for x, y in corners) == n
        and min(x for x, y in corners) >= -n - 1
        and max(x for x, y in corners) <= n - 1
    )
    required = {(z, n): 0 for z in range(-n - 1, start + 1)}
    required.update({(z, n - 1): 2 if z == start - 1 else 1 for z in range(-n, start)})
    required.update({(-n - 1, z): 0 for z in range(-n, n)})
    required.update({(-n, z): 1 for z in range(-n, n - 1)})
    first, updated = {}, {}
    u, v, direction = x, y, h
    for symbol in trace[:gap]:
        p = chart(u, v)
        col = int(symbol)
        first.setdefault(p, col)
        need(updated.get(p, col) == col, (w, s, "revisit"))
        updated[p] = (col + 1) % len(w)
        direction = (direction + (1 if w[col] == "R" else -1)) % 4
        u += D[direction][0]
        v += D[direction][1]
    ready = 1 <= d < n and s >= 21 and w.startswith("LRR") and first == required
    landing = chart(u, v) == (-n - 1, -n - 1) and direction == (h + 2) % 4
    return int(span), int(ready), int(landing)


def audit(src, later=False):
    path = "later-windows.csv" if later else "routes.csv"
    flag = "family_two" if later else "two_write"
    entries = {(r["atlas"], int(r["side"])): r for r in get(base / path) if r["orientation"]}
    out = []
    for w in sorted({w for w, s in entries}):
        ev = poses(src / (w + ".events"))
        for v in records(src, w):
            s, t, *_ = v
            if (w, s) not in entries:
                continue
            row = entries[w, s]
            _, a, b = v[-1]
            corner, shift = alignment(ev, s, a, b)
            span, ready, lands = inspect(w, v)
            if int(row[flag]):
                need(span and ready and lands and corner, (w, s, "field"))
            out.append(
                {
                    "atlas": w,
                    "side": s,
                    "start": t,
                    "inset": s // 2 - a,
                    "heading": v[4],
                    "span": span,
                    "ready": ready,
                    "landing": lands,
                    "two_write": row[flag],
                    "corner": corner,
                    "entry_shift": shift,
                }
            )
    need(len(out) == len(entries), "coverage")
    return out


if __name__ == "__main__":
    rows = audit(Path(sys.argv[1])) + audit(Path(sys.argv[2]), True)
    by_side = {(q["atlas"], q["side"]): q for q in rows}
    for q in rows:
        prior = by_side.get((q["atlas"], q["side"] - 2))
        q["linked"] = int(
            bool(
                prior
                and prior["two_write"] == q["two_write"] == "1"
                and q["entry_shift"]
                and prior["inset"] == q["inset"]
            )
        )
    save(base / "fields.csv", rows)
