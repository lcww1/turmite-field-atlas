"""Retrospective literal read template, copied-state tests and a finite obstruction."""

from burst import out, rule
from crossing import D, read, save
import gzip, sys

alphabet = "0123456789A"
letters = {c: rule[j] for j, c in enumerate(alphabet)}
P = "4AA75008600471158226"
a = {
    int(r["side"]): {k: int(v) for k, v in r.items()}
    for r in read(out / "burst-arrivals.csv")
}
stream = gzip.decompress((out / "reads.txt.gz").read_bytes()).decode().strip()


def t(s):
    return a[s]["t"] - a[273]["t"]


def observed(s):
    return stream[t(s) : t(s + 1)]


def model(s, w):
    # The insertions are simultaneous. Indices count preceding symbols of the source word.
    if s % 2:
        indexes = [10 * s - 2839, 20 * s - 3640]
        inserts = [P * 2, P * 2]
    else:
        base = (
            [1351, 3275, 3858, 4509, 5248, 5373, 5745, 6702]
            if s % 4 == 0
            else [1371, 3323, 3910, 4565, 5308, 5435, 5817, 6794]
        )
        indexes = [
            v + d * ((s - 400) // 4)
            for v, d in zip(base, [40, 48, 56, 64, 72, 76, 96, 136])
        ]
        inserts = (
            [P * 2] + ["93399339"] * 4 + ["3993" if s % 4 == 0 else "9339", P, P * 2]
        )
    seen = 0
    parts = []
    for i, m in zip(indexes, inserts, strict=True):
        assert seen <= i <= len(w)
        parts.extend([w[seen:i], m])
        seen = i
    parts.append(w[seen:])
    return "".join(parts)


def next_step(x, y, h, c):
    h = (h + (1 if letters[c] == "R" else -1)) % 4
    dx, dy = D[h]
    return x + dx, y + dy, h


def origin(s):
    r = a[s]
    return r["x"], r["y"], r["h"]


def T404():
    u = a[273]
    g = {}
    lines = gzip.decompress((out / "field.txt.gz").read_bytes()).decode().splitlines()
    for j, row in enumerate(lines, u["ymin"]):
        for i, ch in enumerate(row, u["xmin"]):
            if ch != ".":
                g[i, j] = int(ch, 16)
    x, y, h = origin(273)
    for c in stream[: t(404)]:
        assert g.get((x, y), 0) == int(c, 16)
        g[x, y] = (int(c, 16) + 1) % 11
        x, y, h = next_step(x, y, h, c)
    assert (x, y, h) == origin(404)
    g.setdefault((x, y), 0)
    assert len(g) == a[404]["area"]
    return g


def first(x, y):
    if x == y:
        return ""
    return next(
        (i for i, (u, v) in enumerate(zip(x, y)) if u != v), min(len(x), len(y))
    )


def comparison(s, x, y):
    return dict(
        side=s,
        actual=len(x),
        projected=len(y),
        read_discrepancy=first(x, y),
        turn_discrepancy=first([letters[c] for c in x], [letters[c] for c in y]),
        match=int(x == y),
    )


def symbolic(g, seq):
    required = {}
    changed = {}
    x, y, h = origin(404)
    for s in range(404, 412):
        for i, c in enumerate(seq[s]):
            z = int(c, 16)
            if (x, y) not in required and g.get((x, y), 0) != z:
                changed[x, y] = (s, i, g.get((x, y), 0), z)
            assert required.get((x, y), z) == z
            required[x, y] = (z + 1) % 11
            x, y, h = next_step(x, y, h, c)
    assert changed == {
        (97, 33): (404, 5526, 9, 8),
        (97, 32): (408, 5601, 9, 8),
        (97, 31): (408, 5602, 9, 8),
    }
    return changed


def walk(g, altered, seq):
    board = dict(g)
    for p in altered:
        assert board[p] == 9
        board[p] = 8
    x, y, h = origin(404)
    left, right, lo, hi = [a[404][k] for k in ("xmin", "xmax", "ymin", "ymax")]
    clock = a[404]["t"]
    s = 404
    records = []
    trace = []
    window = []
    for j in range(200000):
        if s == 412:
            break
        c = alphabet[board[x, y]]
        i = len(trace)
        if s == 406 and 5596 <= i <= 5605:
            window.append(
                dict(
                    changes=len(altered),
                    side=s,
                    offset=i,
                    time=clock,
                    x=x,
                    y=y,
                    heading=h,
                    colour=int(c, 16),
                    turn=letters[c],
                )
            )
        trace.append(c)
        board[x, y] = (board[x, y] + 1) % 11
        x, y, h = next_step(x, y, h, c)
        clock += 1
        if (x, y) not in board:
            board[x, y] = 0
            left = min(left, x)
            right = max(right, x)
            lo = min(lo, y)
            hi = max(hi, y)
            if max(right - left, hi - lo) + 1 > s:
                w = "".join(trace)
                if not altered:
                    assert w == observed(s) and clock == a[s + 1]["t"]
                records.append(
                    dict(
                        changes=len(altered),
                        **comparison(s, w, seq[s]),
                        end_clock=clock,
                        delay_from_observed=clock - a[s + 1]["t"],
                        x=x,
                        y=y,
                        h=h,
                        area=len(board),
                    )
                )
                trace = []
                s += 1
    assert s == 412 and len(records) == 8
    return records, window


def obstruction():
    # Read words alone force the path, regardless of whether any input field realizes them.
    # Check a single coordinate to find a contradiction. This need not be the first one.
    z = {i: observed(i) for i in range(400, 404)}
    x, y, h = origin(404)
    visits = []
    inc = {c: 1 if b == "R" else -1 for c, b in letters.items()}
    dx = (0, 1, 0, -1)
    dy = (1, 0, -1, 0)
    for s in range(404, 863):
        w = model(s, z.pop(s - 4))
        z[s] = w
        for i, c in enumerate(w):
            if x == 149 and y == -196:
                visits.append(
                    dict(
                        side=s,
                        offset=i,
                        x=x,
                        y=y,
                        h=h,
                        read=int(c, 16),
                        required_initial=(int(c, 16) - len(visits)) % 11,
                    )
                )
                if len(visits) == 3:
                    assert s == 862 and i == 14763
                    assert [r["read"] for r in visits] == [7, 8, 0]
                    return visits
            h = (h + inc[c]) % 4
            x += dx[h]
            y += dy[h]
    raise AssertionError("required conflict missing")


def main(check):
    local = [
        comparison(s, observed(s), model(s, observed(s - 4))) for s in range(338, 405)
    ]
    assert (
        not local[0]["match"]
        and all(r["match"] for r in local[1:-1])
        and not local[-1]["match"]
    )
    predicted = {s: observed(s) for s in range(400, 404)}
    for s in range(404, 412):
        predicted[s] = model(s, predicted[s - 4])
    assert [
        i
        for i, (u, v) in enumerate(zip(predicted[404], observed(404), strict=True))
        if u != v
    ] == [5526, 5530, 5534]
    assert (
        predicted[406][5597:] == observed(406)[5605:]
        and len(predicted[406][5597:]) == 3959
    )
    g = T404()
    required = symbolic(g, predicted)
    comparisons = []
    positions = []
    for changes in ([], [(97, 33)], list(required)):
        rows, window = walk(g, changes, predicted)
        comparisons.extend(rows)
        positions.extend(window)
        if not changes:
            assert (
                rows[0]["turn_discrepancy"] == ""
                and rows[2]["turn_discrepancy"] == 5596
            )
            assert [q["colour"] for q in window[:9]] == [3, 5, 5, 9, 4, 6, 3, 3, 5]
            assert (window[0]["x"], window[0]["y"], window[0]["heading"]) == (97, 33, 2)
            assert (window[9]["x"], window[9]["y"], window[9]["heading"]) == (98, 33, 1)
        if len(changes) == 1:
            assert [r["match"] for r in rows[:5]] == [1, 1, 1, 1, 0]
            assert (
                rows[2]["delay_from_observed"] == -8
                and rows[6]["delay_from_observed"] == 1960
            )
            assert (window[1]["x"], window[1]["y"], window[1]["heading"]) == (98, 33, 1)
        if len(changes) == 3:
            assert all(r["match"] for r in rows)
    save(out / "read-template.csv", local, check)
    save(out / "interventions.csv", comparisons, check)
    save(out / "detour.csv", positions, check)
    save(out / "obstruction.csv", obstruction(), check)
    print(
        "65 exact consecutive projected read words. Corrected one- and three-cell copies checked separately."
    )


if __name__ == "__main__":
    main("--check" in sys.argv)
