"""Independent audit from literal blank replay. The input is exactly eight million
consecutive old codes and incoming headings immediately before detection."""

import numpy as np
from pathlib import Path
import csv, sys, hashlib, zlib
import exitproof as proof

D = proof.D
L = 8000000
P = proof.P
T = proof.T
raw = Path(sys.argv[1]).read_bytes()
if sys.argv[1].endswith(".zlib"):
    raw = zlib.decompress(raw)
assert len(raw) == L
buf = np.frombuffer(raw, dtype=np.uint8)
phase = buf & 3
old = (buf >> 2) & 7
assert (buf < 64).all() and np.all(((buf >> 2) >= 8) | ((buf >> 2) == 0))
h = np.append(phase, np.uint8(proof.h0))
assert np.all(((phase + np.choose(old, [3, 1, 1, 3, 1, 3, 3, 1])) % 4) == h[1:])


def coord(final, steps):
    u = np.empty(L + 1, dtype=np.int32)
    u[L] = final
    u[:L] = (
        final
        - np.cumsum(np.asarray(steps, dtype=np.int8)[h[1:]][::-1], dtype=np.int32)[::-1]
    )
    return u


x, y = coord(proof.x0, proof.X), coord(proof.y0, proof.Y)
c = np.append(old, np.uint8(0))
mismatch = (x[P:] - x[:-P] != 8) | (y[P:] - y[:-P] != -8)
assert not mismatch[-P:].any() and not (h[P:] != h[:-P])[-P:].any()
records = []
for name, fail in [
    ("path", mismatch),
    ("pose", mismatch | (h[P:] != h[:-P])),
    ("full", mismatch | (h[P:] != h[:-P]) | (c[P:] != c[:-P])),
]:
    i = int(np.flatnonzero(fail)[-1])
    first = T - L + i + 1
    assert first == 3623949267462 + (name != "path")
    pair = [(int(x[j]), int(y[j]), int(h[j]), int(c[j])) for j in (i, i + P)]
    row = dict(
        test=name,
        first=first,
        failure=first - 1,
        x=pair[0][0],
        y=pair[0][1],
        heading=pair[0][2],
        read=pair[0][3],
        other=first - 1 + P,
        tx=pair[1][0],
        ty=pair[1][1],
        th=pair[1][2],
        tc=pair[1][3],
    )
    records.append({k: str(v) for k, v in row.items()})
    print(name, first, pair)
assert sorted(records, key=lambda r: r["test"]) == sorted(
    csv.DictReader(open(D / "onsets.csv")), key=lambda r: r["test"]
)
i = 3623949267461 - (T - L)
start = T - L + i
approach = list(csv.DictReader(open(D / "approach-periods.csv")))
assert len(approach) == 3162
for j, r in enumerate(approach, i):
    expected = list(
        map(
            int,
            [T - L + j, x[j], y[j], h[j], 0 if buf[j] >> 2 == 0 else (c[j] or 8), c[j]],
        )
    )
    assert expected == [
        int(r[k]) for k in ["t", "x", "y", "heading", "code", "read"]
    ], (j, r, expected)
assert not (c[P:] != c[:-P])[i + 2 :].any()
for j in range(1, P + 1):
    # At the checkpoint the next P physical steps must also agree with the final P literal moves.
    assert x[L - j] + 8 == x[L - j - P] + 16 and y[L - j] - 8 == y[L - j - P] - 16
check = proof.certify()
seed = __import__("json").loads((D / "seed.json").read_text())
board = {(u, v): z for u, v, z in seed["cells"]}
u, v, d = seed["head"][:3]
for j in range(L - P, L):
    a = board.get((u, v), 0)
    assert (x[j] + 8, y[j] - 8, h[j], c[j]) == (u, v, d, a)
    board[u, v] = (a + 1) % 8
    d = (d + (1 if proof.w[a] == "R" else -1)) % 4
    u += proof.X[d]
    v += proof.Y[d]
assert (u, v, d) == (proof.x0 + 8, proof.y0 - 8, proof.h0)
print("Verified 8M move tail", hashlib.sha256(raw).hexdigest())
if len(sys.argv) == 3:
    packed = zlib.compress(raw, 9)
    assert zlib.decompress(packed) == raw
    Path(sys.argv[2]).write_bytes(packed)
