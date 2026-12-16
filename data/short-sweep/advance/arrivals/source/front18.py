"""Bound the first discovery from a literal eighteen-colour checkpoint.

Run in the sweep directory. Import the exact integer site inequalities from the
sibling growth study, changing only the literal turn sequence, then filter exits
by the entire possible sequence of prior turns at each proposed terminal cell.
"""

import csv
import ctypes as C
import ctypes.util
from pathlib import Path
import struct
import sys
import zlib

import deadline

if not __debug__:
    raise RuntimeError("Enable assertions")
WORD = "LLRLRRLLLLLLLLLLLR"
N = len(WORD)
assert N == 18


def old_colour(n, phase, incoming):
    assert n == N
    return (incoming + (1 if WORD[phase % n] == "R" else -1)) % 4


def load(path):
    raw = Path(path).read_bytes()
    head = f"SW12-1 {WORD}\n".encode()
    assert raw.startswith(head)
    assert zlib.crc32(raw[:-4]) == int.from_bytes(raw[-4:], "little")
    t, n, x, y, d, l, r, b, u, h = struct.unpack_from("<QQ7i4xQ", raw, len(head))
    at = len(head) + 56 + h
    lib = C.CDLL(ctypes.util.find_library("zstd") or "/opt/homebrew/lib/libzstd.dylib")
    dec = lib.ZSTD_decompress
    dec.argtypes = C.c_void_p, C.c_size_t, C.c_void_p, C.c_size_t
    dec.restype = C.c_size_t
    g = {}
    for j in range(b, u + 1, 64):
        k = struct.unpack_from("<Q", raw, at)[0]
        width = r - l + 1
        m = width * min(u - j + 1, 64)
        a = C.create_string_buffer(m)
        assert at + 8 + k <= len(raw) - 4
        assert dec(a, m, raw[at + 8 : at + 8 + k], k) == m
        at += 8 + k
        for i, c in enumerate(a.raw):
            assert c <= N
            if c:
                g[l + i % width, j + i // width] = c
    assert len(g) == n and at + 4 == len(raw)
    assert (x + y) % 2 == d % 2 == t % 2 and sum(g.values()) % N == t % N
    return (None, t, x, y, d), g


def exits(pt, g, side=False):
    # Cache keys in the older study refer to a single literal word per size.
    prev = deadline.output
    deadline.lower.cache_clear()
    deadline.output = old_colour
    try:
        domain = deadline.Domain(N, pt, g, side)
        pairs = domain.prepare("all")
        _, _, seed = domain.sweep(pairs)
        total, _, (arcs, limit) = domain.sweep(pairs, seed, mass=True)
    finally:
        deadline.output = prev
        deadline.lower.cache_clear()
    start = pt[2:4]
    ids = {v: i for i, v in enumerate(domain.N)}
    result = {}
    for i, dirs in domain.border.items():
        p = domain.N[i]
        a = sum(p) % 2
        available = [0] * 4
        for h in (a, a + 2):
            prev = deadline.neighbour(p, h + 2)
            if prev in ids:
                available[h] = arcs[4 * ids[prev] + h]
            if p == start and h == pt[-1]:
                available[h] += 1
        targets = {v: deadline.neighbour(p, v) for v in dirs}
        for loc in targets.values():
            result.setdefault(loc, False)
        # If both exits are out of bounds there can be no earlier departure
        # here. Otherwise the inward heading is unique. Every preceding local
        # colour therefore fixes the required incoming direction as well.
        # For a fixed terminal colour, a shorter congruent history consumes
        # weakly fewer such arrivals. Testing one full cycle suffices.
        for m in range(min(N, limit[i] + 1)):
            turn = old_colour(N, domain.phases[i] + m, 0)
            for v, loc in targets.items():
                if available[(v - turn) % 4] > 0:
                    result[loc] = True
            if len(dirs) == 2:
                break
            inward = (next(iter(dirs)) + 2) % 4
            h = (inward - turn) % 4
            if available[h] == 0 or arcs[4 * i + inward] <= m:
                break
            available[h] -= 1
    assert any(result.values())
    return total, result


def study(root, dest, when):
    data = []
    rows = []
    for t in when:
        pt, g = load(root / f"{t}.snap")
        assert t == pt[1]
        wait, hits = exits(pt, g)
        row = (
            t,
            len(g) + int(pt[2:4] not in g),
            *pt[2:],
            len(hits),
            sum(hits.values()),
            wait,
        )
        print(*row, flush=True)
        rows.append(row)
        for xy in sorted(hits):
            data.append((t, *xy, int(hits[xy])))
    dest.mkdir(parents=True, exist_ok=True)
    for name, fields, rs in [
        ("frontier", "clock area x y direction neighbours retained upper_wait", rows),
        ("exits", "clock x y retained", data),
    ]:
        with (dest / f"{name}.csv").open("w", newline="") as f:
            w = csv.writer(f, lineterminator="\n")
            w.writerow(fields.split())
            w.writerows(rs)


if __name__ == "__main__":
    when = [int(v) for v in sys.argv[3:]] or [a * 10**10 for a in range(1, 101)]
    study(Path(sys.argv[1]), Path(sys.argv[2]), when)
