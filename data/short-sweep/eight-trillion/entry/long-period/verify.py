"""Pure Python replay and infinite certificate for the 197,076-step diagonal path.

No imports from the two C++ engines. Run this file from any location.
"""

from pathlib import Path
from collections import Counter
import csv
import gzip
import json

here = Path(__file__).resolve().parent
word = "LLRLRRLRLLLLRRRRRRLLLLRLRRLLRRRRLRR"
number = 29851119796
path = 23377535
pose = 23377536
full = 23377536
p = 197076
dx, dy = -192, 192
side = 4096
mid = side // 2
move = (side, 1, -side, -1)
if not __debug__:
    raise RuntimeError("Run without -O")


def location(z):
    return z % side - mid, z // side - mid


def witnesses():
    assert (
        len(word) == 35 and sum((a == "R") << i for i, a in enumerate(word)) == number
    )
    assert word not in (word + word)[1:-1]
    m = len(word)
    board = bytearray(side * side)
    d = 0
    z = mid * side + mid
    turn = [1 if word[k % m] == "R" else 3 for k in range(m + 1)]
    write = [1 + k % m for k in range(m + 1)]
    remaining = path - 1
    while remaining:
        x, y = location(z)
        n = min(remaining, 512, mid + x, mid - 1 - x, mid + y, mid - 1 - y)
        if n <= 0:
            raise RuntimeError("allocation limit")
        for _ in range(n):
            c = board[z]
            board[z] = write[c]
            d = (d + turn[c]) & 3
            z += move[d]
        remaining -= n
    history = []
    for _ in range(path - 1, full):
        x, y = location(z)
        assert abs(x) < mid - 1 and abs(y) < mid - 1
        c = board[z]
        history.append((x, y, d, c % m))
        board[z] = write[c]
        d = (d + turn[c]) & 3
        z += move[d]
    before = board.copy()
    start = (*location(z), d)
    with gzip.open(here / "period.csv.gz", "rt") as f:
        records = csv.reader(f)
        assert next(records) == ["phase", "x", "y", "incoming_heading", "read"]
        cycle = []
        for i, row in enumerate(records):
            x, y = location(z)
            c = board[z]
            assert abs(x) < mid - 1 and abs(y) < mid - 1
            event = (x, y, d, c % m)
            assert tuple(map(int, row)) == (i, *event)
            cycle.append(event)
            board[z] = write[c]
            d = (d + turn[c]) & 3
            z += move[d]
    assert len(cycle) == p
    assert (*location(z), d) == (start[0] + dx, start[1] + dy, start[2])
    headings = bytes(e[2] for e in cycle)
    assert (headings + headings).find(headings, 1) == p
    # Sufficiency for all later copies. Every site touched in the prefix
    # and the next period is in the allocation. Each ray starts inside it.
    sites = {(x, y) for x, y, _, _ in cycle}
    tests = 0
    visit_match = True
    for x, y in sites:
        while -mid <= x < mid and -mid <= y < mid:
            i = (y + mid) * side + mid + x
            q = before[i]
            x += dx
            y += dy
            r = (
                board[(y + mid) * side + mid + x]
                if -mid <= x < mid and -mid <= y < mid
                else 0
            )
            assert q % m == r % m
            visit_match = visit_match and bool(q) == bool(r)
            tests += 1
    # Prove the three onset boundaries at this least positional period.
    seq = history + cycle
    for i, e in enumerate(history):
        f = seq[i + p]
        t = path - 1 + i
        position = (f[0] - e[0], f[1] - e[1]) == (dx, dy)
        heading = position and f[2] == e[2]
        all_state = heading and f[3] == e[3]
        for when, ok in ((path, position), (pose, heading), (full, all_state)):
            if t >= when - 1:
                assert ok == (t >= when)
    classes = Counter((x + y, x % abs(dx)) for x, y, _, _ in cycle)
    turns = "".join(word[c] for _, _, _, c in cycle)
    offsets = [x + y for x, y, _, _ in cycle]
    bounds = [
        min(v) if i % 2 == 0 else max(v)
        for i, v in enumerate(
            ([a for a, _, _, _ in cycle],) * 2 + ([b for _, b, _, _ in cycle],) * 2
        )
    ]
    support_before = sum(v != 0 for v in before)
    assert before[(start[1] + mid) * side + start[0] + mid] != 0
    if visit_match:
        assert sum(v != 0 for v in board) - support_before == len(classes)
    report = dict(
        word=word,
        number=number,
        path=path,
        pose=pose,
        full=full,
        period=p,
        east=dx,
        north=dy,
        entrance=start,
        entrance_colour=cycle[0][3],
        area_at_full=support_before,
        extrema=bounds,
        clockwise_winding=(turns.count("R") - turns.count("L")) // 4,
        transverse_min=min(offsets),
        transverse_max=max(offsets),
        sites_in_first_period=len(sites),
        translation_classes=len(classes),
        maximum_visits=max(classes.values()),
        position_ray_checks=tests,
        visit_flag_translation=visit_match,
    )
    return report, before, cycle


if __name__ == "__main__":
    r, _, _ = witnesses()
    s = json.dumps(r, indent=2) + "\n"
    if (here / "verified.json").is_file():
        assert s == (here / "verified.json").read_text()
    print(s, end="")
