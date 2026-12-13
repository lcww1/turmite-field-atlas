"""Small, self-contained consistency checks. These use the stored inputs only."""

import sys
import csv, gzip, json, hashlib
from collections import Counter
from check6 import Certificate, HERE, T0, BASE, clock, area, W, delta


def rows(file):
    name = HERE / file
    with gzip.open(name, "rt") if name.suffix == ".gz" else open(name) as f:
        return list(csv.DictReader(f))


def numeric(file):
    return [{k: int(v) for k, v in q.items()} for q in rows(file)]


def same(claim, measured):
    for k, v in measured.items():
        label = "d" if k == "heading" else k
        if label in claim:
            assert claim[label] == v, (k, v, claim)


def verify_lean_clocks():
    """Independent finite check against the stated Lean clocks."""
    rule = "LRLLLRRLRLL"
    x = y = heading = 0
    counts = Counter()
    a = 0
    box = [0, 0, 0, 0]
    north = {454 + 300 * n + 64 * n * n: n for n in range(65)}
    south = {538 + 332 * n + 64 * n * n: n for n in range(65)}
    for t in range(max(south) + 1):
        first = not counts[x, y]
        a += first
        if first:
            box = [min(box[0], x), max(box[1], x), min(box[2], y), max(box[3], y)]
        if t in north:
            n = north[t]
            assert (x, y, heading) == (-3 - 2 * n, 5 + 2 * n, 0)
            assert a == 121 + 88 * n + 16 * n * n
            assert box == [-5 - 2 * n, 7 + 2 * n, -6 - 2 * n, 5 + 2 * n], (n, box)
        if t in south:
            n = south[t]
            assert (x, y) == (5 + 2 * n, -7 - 2 * n)
        heading = (heading + (1 if rule[counts[x, y] % len(rule)] == "R" else -1)) % 4
        counts[x, y] += 1
        if t == 208:
            assert counts[0, 0] == 15
        x += delta[heading][0]
        y += delta[heading][1]
    assert max(counts.values()) == 15
    print(
        "Matched 65 northern and 65 southern Lean reference positions and 65 independent northern area counts."
    )


def verify_golly(proof):
    # These hashes test agreement of the stored witness values. They do not run bgolly again.
    checks = 0
    for case in ["opening", "entrance", "interior", "lap64"]:
        seed = json.loads((HERE / "golly" / case / "seed.json").read_text())
        assert seed["rule"] == W and seed["format"] == "turmite-golly-state-v1"
        state = {(x, y): v for x, y, v in seed["cells"]}
        x, y, d, s = seed["head"]
        assert s == 1
        match = {int(q["offset"]): q for q in rows("golly/" + case + "/matched.csv")}
        assert len(match) == 29
        if "--native-probes" in sys.argv:
            with open(case + ".csv") as f:
                physical = list(csv.DictReader(f))
            assert len(physical) == 2049
        for i in range(2049):
            v = state.get((x, y), 0)
            t = seed["step"] + i
            same(proof.query(t), dict(x=x, y=y, d=d, read=v))
            if "--native-probes" in sys.argv:
                assert [
                    int(physical[i][key]) for key in ("step", "x", "y", "d", "c")
                ] == [t, x, y, d, v]
            if i in match:
                body = dict(
                    rule=W,
                    format=seed["format"],
                    step=t,
                    head=[x, y, d, 1],
                    cells=sorted(
                        ([a, b, c] for (a, b), c in state.items() if c),
                        key=lambda p: (p[1], p[0]),
                    ),
                )
                raw = json.dumps(body, sort_keys=True, separators=(",", ":")) + "\n"
                assert (
                    int(match[i]["step"]) == t
                    and hashlib.sha256(raw.encode()).hexdigest()
                    == match[i]["state_sha256"]
                )
                checks += 1
            state[x, y] = (v + 1) % 6
            d = (d + (1 if W[v] == "R" else -1)) % 4
            x += delta[d][0]
            y += delta[d][1]
    print(
        "Verified all",
        checks,
        "finite Golly state records against the two-lap law and local evolution.",
    )


def verify_direct(proof):
    sweep = numeric("phase-search.csv.gz")
    assert [q["n"] for q in sweep] == list(range(-19500, -16599))
    for q in sweep:
        j = q["n"] - BASE
        assert q["t"] == clock(j)
        same_clock = (
            q["x"],
            q["y"],
            q["heading"],
            q["area"],
            q["west"],
            q["east"],
            q["south"],
            q["north"],
        ) == (
            4696 + 2 * j,
            8516 + 2 * j,
            0,
            area(j),
            -8560 - 2 * j,
            8580 + 2 * j,
            -8515 - 2 * j,
            8516 + 2 * j,
        )
        assert same_clock == bool(q["clock_match"]) == (j >= 0)
    print(
        "The fixed timing search matched 2,150 of 2,901 clocks, starting at the chosen base."
    )
    seq = numeric("six.csv.gz")
    d = {q["t"]: q for q in seq}
    assert len(seq) == len(d)
    tested = 0
    for q in seq:
        if q["t"] >= T0:
            same(proof.query(q["t"]), q)
            tested += 1
    assert (
        d[137220849664]["last_return"] == 120117065932
        and d[137220849664]["returns"] == 6608
    )
    for size, t in [
        (2000000000, 124265033431),
        (2**31, 124560089674),
        (2**32, 128856112310),
    ]:
        assert proof.query(t - 1)["area"] == size - 1 and proof.query(t)["area"] == size
    for q in rows("heartbeats.csv"):
        t = int(q["t"])
        r = d[t]
        assert abs(float(q["displayed_t"]) - t) <= 500001
        assert (r["area"] + 2**31) % 2**32 - 2**31 == int(q["displayed_area"])
        assert (
            int(q["width"]) == r["east"] - r["west"] + 1
            and int(q["height"]) == r["north"] - r["south"] + 1
        )
        assert all(r[k] == int(q[k]) for k in ("x", "y", "area"))
    window = {
        t: d[t + 10**8]["area"] - d[t]["area"]
        for t in range(100_000_000_000, 124_900_000_001, 1_000_000)
    }
    threshold = 10**6 + max(t for t, v in window.items() if v < 49_000_000)
    assert (
        threshold == 120679000000
        and window[threshold] == 49193928
        and window[threshold - 10**6] == 48694368
    )
    print(
        "Matched",
        tested,
        "post-entrance direct clocks. Growth threshold",
        threshold,
        "last positive-time origin visit",
        d[137220849664]["last_return"],
    )
    moves = numeric("moves.csv")
    assert len(moves) == 260 and [r["d"] for r in moves] == [3, 2, 1, 0] * 65
    for r in moves:
        same(proof.query(r["t"]), r)
    laps = numeric("laps.csv")
    assert len(laps) == 65 and all(r["max_depth"] == 125 for r in laps)
    for i, r in enumerate(laps):
        assert i == r["lap"]
        same(proof.query(r["t"]), r)
        if i:
            assert (
                r["duration"] == r["t"] - laps[i - 1]["t"]
                and r["gain"] == r["area"] - laps[i - 1]["area"]
            )
    print(
        "All 260 direct extent changes and 64 complete circuits plus lead-in matched."
    )
    for q in numeric("queries.csv"):
        same(proof.query(q["t"]), q)
    c = numeric("north-changes.csv")
    b = next(r for r in c if r["t"] == clock(-1) - 16)
    assert b["x"] == 4694 and b["y"] == 8514 and b["area"] == area(-1) - 8
    print(
        "The previous physical north change was 16 moves before its backward extrapolation."
    )


def main():
    for row in (
        (HERE / "SHA256SUMS").read_text().splitlines()
        if (HERE / "SHA256SUMS").is_file()
        else []
    ):
        code, name = row.split("  ", 1)
        assert hashlib.sha256((HERE / name).read_bytes()).hexdigest() == code, name
    proof = Certificate()
    verify_lean_clocks()
    verify_direct(proof)
    verify_golly(proof)
    if "--native-probes" in sys.argv:
        print(
            "Verified 8,196 native head/read samples across four fresh probe windows."
        )


if __name__ == "__main__":
    main()
