"""Validate the most deeply penetrating turn within the square certificate."""

from pathlib import Path
import sys, os, csv

sys.path.insert(0, str(Path(os.environ["BRIDGE"]) / "src"))
sys.path.insert(0, "square")
import bridge as br
from query import field, T, X, Y, turn, dx, dy, L, R, B, U, at, steps


def walk(g, begin=0, end=steps):
    x, y, d = X, Y, 0
    for t in range(end + 1):
        i = at(x, y)
        c = g[i] & 7
        if t >= begin:
            yield t, x, y, d, c
        g[i] = 8 + (c + 1) % 8
        d = (d + turn[c]) % 4
        x += dx[d]
        y += dy[d]


peak = max(walk(field()), key=lambda e: min(e[1] - L, R - e[1], e[2] - B, U - e[2]))
m = 4096
offset = peak[0] - m // 2
assert offset > 0 and offset + m < steps
seq = list(walk(field(), offset, offset + m))
board = {}
for t, x, y, d, c in seq:
    board.setdefault((x, y), c)


def state(q):
    i, x, y, d, c = seq[q]
    assert board[x, y] == c
    return br.normalise(
        dict(
            format=br.FORMAT,
            rule="LRRRRLLR",
            step=T + i,
            head=[x, y, d, 1],
            cells=[[u, v, a] for (u, v), a in board.items() if a],
        )
    )


seed = state(0)
output = Path(sys.argv[1])
output.mkdir(parents=True)
br.dump(output / "seed.json", seed)
phases = sorted(set(range(0, m + 1, 256)) | set(range(m // 2 - 32, m // 2 + 33)))
pr, records = br.run_cpu(seed, [T + offset + q for q in phases], output)
assert pr["status"] == "PASS"
states = {s["state"]["step"]: s["state"] for s in records}
with (output / "matched.csv").open("w") as f:
    writer = csv.writer(f, lineterminator="\n")
    writer.writerow(["moves", "offset", "state_sha256"])
    for q, (t, x, y, d, c) in enumerate(seq):
        if q in phases:
            expected = state(q)
            val = br.compare(expected, states[T + t])
            assert val["status"] == "PASS", val
            pr, actual = br.run_golly(seed, T + t, output, label="golly" + str(q))
            assert pr["status"] == "PASS"
            val = br.compare(expected, actual)
            assert val["status"] == "PASS", val
            writer.writerow([T + t, q, val["golly_sha256"]])
        board[x, y] = (c + 1) % 8
print(
    "Square trial",
    T + offset,
    "to",
    T + offset + m,
    "peak",
    peak,
    "matched",
    len(phases),
)
