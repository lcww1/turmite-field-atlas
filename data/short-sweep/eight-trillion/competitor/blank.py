"""Independent literal sixteen-letter replay, exact onsets and forward proof."""

import csv
from collections import Counter
from pathlib import Path

word = "LLRLRRLRLLLLRRRR"
path, pose, full = 6428691, 6428692, 6428692
dx, dy = -6, 6
period = 1392


def verify():
    assert sum((c == "R") << i for i, c in enumerate(word)) == 61620
    d = 0
    tape = Counter()
    x = y = 0
    events = []
    for t in range(full + period):
        c = tape[x, y] % len(word)
        if t == full:
            before = tape.copy()
        if t >= path - 1:
            events.append((x, y, d, c))
        tape[x, y] += 1
        d = (d + (1 if word[c] == "R" else -1)) % 4
        x += (0, 1, 0, -1)[d]
        y += (1, 0, -1, 0)[d]
    events.append((x, y, d, tape[x, y] % len(word)))
    U = full - path + 1
    with open(Path(__file__).with_name("period-1392.csv")) as f:
        assert [tuple(map(int, r)) for r in list(csv.reader(f))[1:]] == [
            (i, *v) for i, v in enumerate(events[U:-1])
        ]
    for i in range(U + 1):
        a, b, h, c = events[i]
        q = events[i + period]
        for k, clock in [(2, path), (3, pose), (4, full)]:
            assert ((a + dx, b + dy, h, c)[:k] == q[:k]) == (path - 1 + i >= clock)
    turns = "".join(word[c] for x, y, d, c in events[U:-1])
    assert len(turns) == period and (turns * 2).index(turns, 1) == period
    checks = 0
    # The finite bound includes every cell written in the first period.
    top = max(y for x, y in tape)
    for x, y, d, c in set(events[U:-1]):
        while y <= top:
            assert before[x, y] % 16 == tape[x + dx, y + dy] % 16
            x += dx
            y += dy
            checks += 1
    print(
        "16 letters, path",
        path,
        "pose",
        pose,
        "full",
        full,
        "period",
        period,
        "comparisons",
        checks,
    )
    print(
        "Different cells with departures at full onset",
        len(before),
        "gain per period",
        len(tape) - len(before),
    )


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions")
    verify()
