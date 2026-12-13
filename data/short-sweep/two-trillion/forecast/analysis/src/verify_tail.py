"""Check predicted endpoints with integer orbit counts, independently of the live planes.

Requires an independently verified blank prefix and its measured support bounds and
the certified trace from full onset. Use the original path from the physical
stop to anchor each historical area and box.
"""

from pathlib import Path
import csv


def require(ok, note):
    if not ok:
        raise ValueError(note)


def rows(p):
    with p.open() as f:
        return list(csv.reader(f))[1:]


def check(folder, w, done):
    v = (folder / (w + ".row")).read_text().split(",")
    p, a, b, path, pose, full, stop = map(int, v[1:])
    require(v[0] == w, "word")
    phase = [list(map(int, r)) for r in rows(folder / (w + ".csv"))]
    require([t[0] for t in phase] == list(range(p)), "phases")
    dist = a * a + b * b
    # Two cells are integer translates iff their cross products agree and
    # their dot products agree modulo |D|^2. For each class keep its largest
    # longitudinal position, with ties resolved at the first occurrence.
    frontier = {}
    for i, x, y, d, c in phase:
        along = x * a + y * b
        key = x * b - y * a, along % dist
        if key not in frontier or along > frontier[key][0]:
            frontier[key] = (along, i)
    firsts = sorted(i for along, i in frontier.values())
    # At late times a lower cell has an earlier visit from a higher phase in a
    # previous copy. A leading phase has none, provided its current translate
    # lies beyond the entire prefix bounding rectangle and travels further out.
    proof = (folder / (w + ".prefix")).read_text().splitlines()
    tag, *record = proof[0].split()
    t_pre, area_pre, pw, ph, px, py, pd, wl, wr, sb, nt = map(int, record)
    require(
        tag == w
        and t_pre == full
        and pw == wr - wl + 1
        and ph == nt - sb + 1
        and 1 <= area_pre <= pw * ph,
        "prefix record",
    )
    require([px, py, pd] == phase[0][1:4], "prefix pose")
    require(
        proof[1].split()[1:] == done.read_text().splitlines()[0].split()[1:],
        "independent endpoint",
    )
    bound = max(a * wl, a * wr) + max(b * sb, b * nt)
    copies = (stop - full) // p
    for i, x, y, d, c in phase:
        parallel = x * a + y * b
        high = frontier[(x * b - y * a, parallel % dist)][0]
        require(copies >= (high - parallel) // dist, "not settled")
        require(parallel + copies * dist > bound, "prefix may interfere")

    def counts(k):
        j, i = divmod(k - full, p)
        return j * len(frontier) + sum(q <= i for q in firsts)

    prefix = done.read_text().splitlines()
    t, vis, width, height, X, Y, H, left, right, bottom, top = map(
        int, prefix[0].split()[1:]
    )
    require(t == stop and list(map(int, prefix[1].split())) == [p, a, b], "terminal")

    def point(t):
        j, i = divmod(t - full, p)
        _, x, y, d, c = phase[i]
        return x + a * j, y + b * j, d, c

    require(point(t)[:3] == (X, Y, H), "start")
    for r in rows(folder / (w + ".area.csv")):
        offset, x, y, d, c, added = map(int, r)
        require(
            point(t + offset) == (x, y, d, c)
            and counts(t + offset) - counts(t) == added,
            "offset",
        )
    for r in rows(folder / (w + ".tail.csv")):
        end, n, width, height, x, y, d, l, h, bm, tp = map(int, r[1:-1])
        require(
            n == vis + counts(end) - counts(t) and (x, y, d) == point(end)[:3], "tip"
        )
        if r[-1] == "at":
            require(
                n == 2_000_000_000 and n > vis + counts(end - 1) - counts(t), "limit"
            )
        xs = [left, right]
        ys = [bottom, top]
        for i, u, v, heading, read in phase:
            low = (t - full - i) // p + 1
            high = (end - full - i) // p
            if low <= high:
                xs.extend([u + a * low, u + a * high])
                ys.extend([v + b * low, v + b * high])
        require(
            [l, h, bm, tp] == [min(xs), max(xs), min(ys), max(ys)]
            and width == h - l + 1
            and height == tp - bm + 1,
            "bounds",
        )
    print(w, len(frontier), "new cells per copy, phase checks and endpoints match")


if __name__ == "__main__":
    root = Path("analysis/late")
    for r in sorted(root.glob("*.row")):
        check(root, r.stem, Path("depth/records") / (r.stem + ".done"))
