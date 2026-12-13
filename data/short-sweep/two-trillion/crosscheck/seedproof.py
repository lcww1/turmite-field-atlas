"""Finite head-path transplant and independent checks of the visit accounting."""

from proof import Square, W, T, clock, delta, output
import json
from collections import Counter, defaultdict
from pathlib import Path

START = (-40, 44, 0)
SPAN = clock(2) - T
assert SPAN == 5784


def seed(word, support):
    assert len(word) >= 4
    return dict(
        format="turmite-golly-state-v1",
        rule=word,
        head=[*START, 1],
        step=0,
        cells=sorted(
            ([x, y, c % len(word)] for (x, y), c in support.items() if c % len(word)),
            key=lambda a: (a[1], a[0]),
        ),
    )


def supports(square):
    seen = defaultdict(list)
    for i in range(SPAN):
        q = square.query(T + i)
        z = q["x"], q["y"]
        if z in square.seed:
            seen[z].append(i)
    # Beyond two blocks J expanded by four contains every original seed site.
    assert all(-45 <= x <= 44 and -44 <= y <= 44 for x, y in square.seed)
    assert set(seen) == set(square.seed)
    hard = {}
    audit = []
    for (x, y), c in sorted(square.seed.items(), key=lambda r: (r[0][1], r[0][0])):
        times = seen[x, y]
        mismatch = next((i for j, i in enumerate(times) if W[j] != W[c + j]), None)
        assert all(c + j == square.query(T + i)["read"] for j, i in enumerate(times))
        if mismatch is not None:
            hard[x, y] = c
        audit.append(
            dict(
                x=x,
                y=y,
                seed=c,
                reads=len(times),
                first=times[0],
                last=times[-1],
                first_wrong_move_if_zero=mismatch + 1 if mismatch is not None else "",
            )
        )
    assert Counter(hard.values()) == {1: 175, 2: 173, 3: 1}
    assert Counter(
        (r["seed"], r["reads"]) for r in audit if not r["first_wrong_move_if_zero"]
    ) == {(2, 1): 1, (3, 1): 168}
    assert max(r["first"] for r in audit) == 1399
    return hard, audit


def direct(square, state, stop=5784):
    word = state["rule"]
    x, y, d, s = state["head"]
    tape = {(x, y): v for x, y, v in state["cells"]}
    footprint = set()
    prior = set(square.seed)
    unseen = prior.copy()
    altered = 0
    for t in range(stop + 1):
        z = x, y
        footprint.add(z)
        unseen.discard(z)
        q = square.query(T + t)
        assert (x, y, d) == (q["x"], q["y"], q["d"])
        assert len(footprint) + 7724 - (518 - len(unseen)) == q["area"]
        if t >= 1399:
            assert not unseen
        c = tape.get(z, 0)
        assert word[c] == W[q["read"]]
        altered += int(c != q["read"] % len(word))
        tape[z] = (c + 1) % len(word)
        d = (d + (-1 if word[c] == "L" else 1)) % 4
        x += delta[d][0]
        y += delta[d][1]
    assert altered == (169 if len(state["cells"]) == 349 else 0)
    return len(footprint)


def write(square, dest):
    dest = Path(dest)
    dest.mkdir(exist_ok=True)
    reduced, table = supports(square)
    with (dest / "support.csv").open("w") as f:
        output(f, table)
    with (dest / "history.csv").open("w") as f:
        output(f, square.transplanted())
    for w in ("LRLL", "LRLLL"):
        for support in (square.seed, reduced):
            a = seed(w, support)
            assert direct(square, a) == 1991
            path = dest / f"{w}-{len(support)}.json"
            path.write_text(json.dumps(a, indent=2, sort_keys=True) + "\n")
    print(
        "Four literal seed checks to",
        SPAN,
        "moves. Distinct visited from the seed",
        1991,
    )
    print(
        "First departure using read index 4",
        next(i for i, r in enumerate(square.path) if r[3] == 4),
    )


if __name__ == "__main__":
    import sys

    write(Square(), sys.argv[1])
