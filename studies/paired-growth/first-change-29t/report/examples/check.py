"""Independent physical replay of four saved RLLLLRRRRR home states. Python 3.9+."""

import json, sys
from pathlib import Path
from collections import Counter

if not __debug__:
    raise SystemExit("Run without -O")
W = 134
H = 77 * W + 56
delta = (W, 1, -W, -1)
turn = (1, -1, -1, -1, -1, 1, 1, 1, 1, 1)


def replay(z):
    d = bytearray([255]) * (154 * W)
    assert len(z["grid"]) == 152
    for y, row in enumerate(z["grid"], 1):
        assert len(row) == 132 and row.isdigit()
        d[y * W + 1 : y * W + 133] = bytes(map(int, row))
    x, y, k = z["A"]
    A = H + y * W + x
    B = A - delta[k]
    P = 4 * (A + delta[k]) + k
    Q = 4 * B + k

    def cycle(p):
        seq = []
        j, h = divmod(p, 4)
        while True:
            seq.append(4 * j + h)
            h = (h + turn[d[j]]) & 3
            j += delta[h]
            if j * 4 + h == p:
                return seq
            assert len(seq) < 4 * len(d)

    def scan():
        p, q = cycle(P), cycle(Q)
        return (p, q), {u // 4 for u in p + q}, int(4 * H in p) + 2 * int(4 * H in q)

    current, cells, linked = scan()
    assert Q not in current[0] and d[A] == d[B] and not linked
    t = z["start"]
    j, h = H, 0
    first = trips = paired = joins = 0
    result = 0
    while t < z["finish"]:
        old, home = current, linked
        moves = []
        used = 0
        trips += 1
        while True:
            if j * 4 + h == P:
                used |= 1
            if j * 4 + h == Q:
                used |= 2
            v = d[j]
            d[j] = (v + 1) % 10
            if (v == 0 or v == 4) and j in cells:
                after, sites, mask = scan()
                if not first:
                    moves.append(
                        [
                            t,
                            j % W - 56,
                            j // W - 77,
                            h,
                            v,
                            linked,
                            mask,
                            *map(len, current),
                            *map(len, after),
                        ]
                    )
                current, cells, linked = after, sites, mask
            h = (h + turn[v]) & 3
            j += delta[h]
            t += 1
            if j == H and h == 0:
                break
            assert t < z["finish"]
        assert used == home
        if old != current:
            joins += int(Q not in old[0] and Q in current[0])
            if not first:
                first = trips
                change = int(old[0] != current[0]) + 2 * int(old[1] != current[1])
                assert (first, t, change, moves) == (
                    z["first_trip"],
                    z["first_home"],
                    z["changes"],
                    z["cuts"],
                )
                assert linked == 0 and used == 0 and change in (1, 2)
                ring = current[change - 1]
                if len(ring) == 8:
                    counts = Counter(u // 4 for u in ring)
                    joint, n = counts.most_common(1)[0]
                    assert n == 2 and len(counts) == 7
                    assert all(
                        turn[d[a]] != turn[d[joint]] for a in counts if a != joint
                    )
                print(
                    z["label"],
                    "first change",
                    "PQ"[change - 1],
                    "length",
                    len(ring),
                    "at",
                    t,
                    flush=True,
                )
        if used in (1, 2):
            assert t == z["finish"] and d[A] != d[B]
            result = 1 if used == 1 else -1
        else:
            paired += int(used == 3)
            assert d[A] == d[B]
    assert first and trips >= first + 3 and result
    assert (trips, result, joins, paired) == (
        z["trip"],
        z["solo"],
        z["reunions"],
        z["paired"],
    )
    print(
        "  solo",
        "P" if result == 1 else "Q",
        "after",
        trips,
        "trips, reunions",
        joins,
        "paired uses",
        paired,
        flush=True,
    )


cases = json.loads(Path(__file__).with_name("cases.json").read_text())
assert len(cases) == 4
for record in cases:
    if len(sys.argv) == 1 or record["label"].split()[-1] in sys.argv[1:]:
        replay(record)
print("Replay complete.")
