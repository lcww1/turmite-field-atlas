"""Verify the cross-strand evidence with standard Python. Uses no personal files."""

import csv, gzip, json, hashlib
from collections import Counter
from proof import ROOT, T, A, Square, delta, clock, north, box
from seedproof import seed, supports, direct, SPAN, START


def records(path):
    return list(csv.DictReader(path.splitlines()))


def checks(q, fields):
    for f, v in fields.items():
        assert int(q[f]) == int(v), (f, q, v)


def check_counts(sq, t):
    n = sq.query(t)
    k = 0
    while clock(k + 1) <= t:
        k += 1
    elapsed = t - clock(k)
    base = Counter(row[3] for row in sq.path[:-1])
    extra = Counter(row[3] for row in sq.path[:-1] if row[4])
    accum = Counter({j: k * base[j] + k * (k - 1) // 2 * extra[j] for j in base})
    for i, j, d, part in sq.groups:
        dt = min(elapsed, (j - i) * (k + 1 if part else 1))
        copies, rem = divmod(dt, j - i)
        for row in sq.path[i:j]:
            accum[row[3]] += copies
        for row in sq.path[i : i + rem]:
            accum[row[3]] += 1
        elapsed -= dt
    assert sum(accum.values()) == t - T and elapsed == 0
    # The starting read at the head already counts in A(T).
    assert A + accum[0] + (n["read"] == 0) - 1 == n["area"]
    return accum


def check_external(square):
    # Check all six direct samples from the independent family study. Drop storage metadata.
    lines = (ROOT / "family.samples").read_text().splitlines()
    assert len(lines) == 6
    for line in lines:
        s = list(map(int, line.split()))
        result = square.query(s[0])
        assert list(result.values())[:11] == s[:11], (result, s)
    for r in records((ROOT / "queries.csv").read_text()):
        checks(r, square.query(int(r["t"])))
    pre = check_counts(square, 117440512)
    post = check_counts(square, 134217728)
    assert post - pre == {0: 4195616, 1: 4194608, 2: 4193595, 3: 4192590, 4: 807}
    q = square.query(134217728)
    assert (
        q["area"] == 29183714 and q["area"] - square.query(117440512)["area"] == 4195616
    )
    assert (q["width"], q["height"]) == (5404, 5403)
    assert (-q["east"], -q["west"], q["south"], q["north"]) == (
        -2701,
        2702,
        -2701,
        2701,
    )
    print(
        "All six family samples, ten exact queries and McNamara’s 16,777,216-step window agree."
    )


def check_direct(square):
    tested = norths = 0
    data = records(gzip.decompress((ROOT / "events.csv.gz").read_bytes()).decode())
    assert len(data) == 31348
    for r in data:
        t, x, y, d, a, l, u, b, v, depth = map(int, r.values())
        if d == 0 and y >= 40:
            assert (t, a, x, y, d) == north(y) and (l, u, b, v) == box(y)
            norths += 1
        if t < T:
            continue
        assert depth <= 3
        q = square.query(t)
        assert (x, y, d, a, l, u, b, v) == tuple(
            q[k] for k in ("x", "y", "d", "area", "west", "east", "south", "north")
        )
        tested += 1
    assert tested == 31172 and norths == 7836 - 40 + 1, (tested, norths)
    print(
        "Matched",
        tested,
        "extent records from the certificate entrance through one billion moves and",
        norths,
        "north checkpoints from h=40.",
    )
    for row in records((ROOT / "samples.csv").read_text()):
        t = int(row["moves"])
        if t >= T or t in (10**6, 10**7):
            q = square.query(t)
            assert q["area"] == int(row["area"])
            assert (q["x"], q["y"], q["d"]) == tuple(
                int(row[k]) for k in ("x", "y", "d")
            )
        if t >= 17565564:
            assert (int(row["returns"]), int(row["last"])) == (431625, 17565564)
    for h in [44, 45, 100, 1001, 675119, 675120, 10**8, 10**16]:
        t, a, x, y, d = north(h)
        q = square.query(t)
        checks(q, dict(area=a, x=x, y=y, d=d, width=2 * h + 2, height=2 * h + 1))
        assert t - 4 * a == 17553104 - 26 * h - 4 * (h % 2)
    assert north(675120)[0] == 7292592230308
    assert north(675119)[0] - 4 * north(675119)[1] == 6
    assert north(675120)[0] - 4 * north(675120)[1] == -16


def check_seeds(square):
    reduced, table = supports(square)
    actual = records((ROOT / "seeds" / "support.csv").read_text())
    assert [{k: str(v) for k, v in r.items()} for r in table] == actual
    assert [
        {k: str(v) for k, v in r.items()} for r in square.transplanted()
    ] == records((ROOT / "seeds" / "history.csv").read_text())
    hashes = records((ROOT / "matched.csv").read_text())
    assert len(hashes) == 100
    for w in ["LRLL", "LRLLL"]:
        for supplied in [square.seed, reduced]:
            key = w + "-" + str(len(supplied))
            s = json.loads((ROOT / "seeds" / (key + ".json")).read_text())
            assert s == seed(w, supplied) and direct(square, s) == 1991
            stamps = {int(r["t"]): r for r in hashes if r["seed"] == key}
            assert len(stamps) == 25
            x, y, d = START
            grid = supplied.copy()
            for t in range(SPAN + 1):
                v = grid.get((x, y), 0)
                if t in stamps:
                    z = stamps[t]
                    checks(z, dict(x=x, y=y, heading=d, read=v))
                    state = dict(
                        format=s["format"],
                        rule=w,
                        step=t,
                        head=[x, y, d, 1],
                        cells=sorted(
                            ([p, q, c] for (p, q), c in grid.items() if c),
                            key=lambda z: (z[1], z[0]),
                        ),
                    )
                    body = (
                        json.dumps(state, sort_keys=True, separators=(",", ":")) + "\n"
                    )
                    assert (
                        hashlib.sha256(body.encode()).hexdigest() == z["state_sha256"]
                    )
                grid[x, y] = (v + 1) % len(w)
                d = (d + (1 if w[v] == "R" else -1)) % 4
                x += delta[d][0]
                y += delta[d][1]
    # A one-letter mismatch at raw count 4 reverses the 342nd turn.
    for supplied in [square.seed, reduced]:
        x, y, d = START
        grid = supplied.copy()
        for t in range(343):
            q = square.query(T + t)
            if (x, y) != (q["x"], q["y"]):
                break
            v = grid.get((x, y), 0)
            grid[x, y] = (v + 1) % 5
            d = (d + (1 if "LRLLR"[v] == "R" else -1)) % 4
            x += delta[d][0]
            y += delta[d][1]
        else:
            raise AssertionError("missing divergence")
        assert t == 342
    print(
        "All four transplants, 100 stored Golly hashes, seed minima and two incompatible-branch controls agree."
    )


if __name__ == "__main__":
    if (ROOT / "SHA256SUMS").exists():
        for line in (ROOT / "SHA256SUMS").read_text().splitlines():
            sha, file = line.split("  ", 1)
            assert hashlib.sha256((ROOT / file).read_bytes()).hexdigest() == sha, file
    square = Square()
    check_direct(square)
    check_external(square)
    check_seeds(square)
