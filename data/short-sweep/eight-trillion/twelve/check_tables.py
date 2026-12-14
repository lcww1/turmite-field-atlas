"""Independent integer checks of the reported tables and late sign changes.

This short check does not validate blank ancestry. The complete replay and
induction are in Lean. Here the reference band is replayed with an ordinary
dictionary of integer labels, using a separate one-block comparison.
"""

import csv
import itertools
import re
import sys
from math import isqrt
from pathlib import Path

if not __debug__:
    raise RuntimeError("run with assertions enabled")
N = 12
DATA = Path(__file__).resolve().parent
MAIN = Path(sys.argv[1])
PRE = "Tk" if N == 12 else ""
WORD = "LR" + "L" * (N - 4) + "RL"
TAG = "Twelve" if N == 12 else "Sixteen"
F = (MAIN / (TAG + ".lean")).read_text()
segments = re.findall(r"band.segment (\(.+?\)) (s\d+) (s\d+) (\d+)", F)
assert len(segments) == 17 and [i for i, c in enumerate(WORD) if c == "R"] == [1, N - 2]
turn = ((0, 1), (1, 0), (0, -1), (-1, 0))
if N == 12:
    stride, ox, oy = 94, 47, 46
    x, y = -40, 44
    t0, a0, d = 17582860, 7725, 2828
    frame = (-45, 44, -44, 44)
    expected = (337537, 7292576027455, 7292586829460, 2025375)
    slope = 704
else:
    stride, ox, oy = 68, 34, 33
    x, y = -28, 32
    t0, a0, d = 124255940, 3884, 2012
    frame = (-32, 31, -31, 32)
    expected = (2389238, 365346372209171, 365346372209181, 5)
    slope = 500

packed = int(re.findall("0x[0-9a-f]+", F)[1], 16)
labels = {
    (a - ox, b - oy): (packed >> (3 * (a + stride * b))) % 8
    for a in range(stride)
    for b in range(2 * oy + 1 + (1 if N == 16 else 0))
}
heading = g = 0
observations = []
L, R, B, U = frame
for i, (q, s, t, n) in enumerate(segments):
    assert (i % 2 == 1) == (not q.startswith("(.fixed"))
    for j in range(int(n)):
        old = labels[x, y]
        assert 0 <= old <= 4
        g += int(old == 0)
        observations.append((i, x, y, heading, old, g, L, R, B, U))
        labels[x, y] += 1
        heading = (heading + (1 if WORD[old] == "R" else -1)) % 4
        x += turn[heading][0]
        y += turn[heading][1]
        L, R, B, U = min(x, L), max(x, R), min(y, B), max(y, U)
assert len(observations) == d and g == slope + 16
assert (x, y, heading) == (observations[0][1] - 2, observations[0][2] + 2, 0)


def start(j):
    return t0 + (d - 64) * j + 64 * j * j


def query(t):
    j = (isqrt((d - 64) ** 2 + 256 * (t - t0)) - (d - 64)) // 128
    assert start(j) <= t < start(j + 1)
    offset = t - start(j)
    a = a0 - 1 + slope * j + 16 * j * j
    used = 0
    for i, (q, _, _, n) in enumerate(segments):
        n = int(n)
        copies = 1 + (i % 2) * j
        before = observations[used - 1][5] if used else 0
        gain = observations[used + n - 1][5] - before
        if copies > 1:
            assert (n, gain) == (16, 4)
        if offset >= copies * n:
            offset -= copies * n
            a += copies * gain
            used += n
            continue
        k, r = divmod(offset, n)
        _, x, y, heading, v, g, L, R, B, U = observations[used + r]
        partial = a + k * gain + g - before
        side = 2 * j
        dx, dy = [
            (-side, side),
            (4 * k - side, side),
            (side, side),
            (side, side - 4 * k),
            (side, -side),
            (side - 4 * k, -side),
            (-side, -side),
            (-side, 4 * k - side),
        ][i % 8]
        return (
            t,
            partial,
            x + dx,
            y + dy,
            heading,
            L - side,
            R + side,
            B - side,
            U + side,
            v,
        )
    raise AssertionError(t)


with (DATA / "samples.csv").open() as f:
    reader = csv.reader(f)
    assert next(reader) == [
        "t",
        "A",
        "x",
        "y",
        "d",
        "west",
        "east",
        "south",
        "north",
        "raw",
    ]
    sample_count = 0
    for row in reader:
        z = tuple(map(int, row))
        assert query(z[0]) == z
        sample_count += 1
print("Sample rows checked", sample_count)

correction = [4 * z[5] - i for i, z in enumerate(observations)]
assert (min(correction), max(correction)) == (-2, 56)
offset = t0 - 4 * (a0 - 1)
j = (offset - max(correction)) // 52 + 1
assert j == (offset - min(correction)) // 52
before = offset - 52 * j
assert before > 0 and 52 > before
# Scan each repeated strip once and account for its
# internal transitions and the boundary at each further copy.
count = 0
prior = False
first = last = None
k = 0
elapsed = start(j)
for i, (_, _, _, n) in enumerate(segments):
    m = int(n)
    copies = 1 + (i % 2) * j
    arr = [v > before for v in correction[k : k + m]]
    inner = sum(a != b for a, b in itertools.pairwise(arr))
    count += (
        int(prior != arr[0]) + copies * inner + (copies - 1) * int(arr[-1] != arr[0])
    )
    if first is None and any(arr):
        first = elapsed + arr.index(True)
    if not all(arr):
        last = elapsed + m * copies - 1 - arr[::-1].index(False)
    elapsed += m * copies
    prior = arr[-1]
    k += m
assert elapsed == start(j + 1)
assert (j, first, last, count) == expected
assert 4 * query(first)[1] > first and 4 * query(last)[1] <= last
assert 4 * query(first - 1)[1] <= first - 1 and 4 * query(last + 1)[1] > last + 1
print("Block, first positive, final nonpositive, changes", j, first, last, count)
