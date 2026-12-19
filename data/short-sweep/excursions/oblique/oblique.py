#!/usr/bin/env python3
"""Period-independent strip tests. No trajectory or horizon is an input."""
from math import gcd

# Each of the first k entries at a fresh axis-aligned cut must return.
COSTS = {'LRL': 14, 'LRR': 14, 'LRLL': 14, 'LRRR': 14, 'LLLRR': 26,
         'LLRRL': 21, 'LRRLL': 14, 'LLRRR': 18, 'LRRRL': 14}


def prefix(w, c, budget):
    """Longest prefix of w repeated forever with at most budget copies of c."""
    laps, spare = divmod(budget, w.count(c))
    size = laps * len(w)
    for symbol in w:
        if symbol == c:
            if spare == 0:
                return size
            spare -= 1
        size += 1
    raise AssertionError('missing letter')


def one_side(w, A, B, W):
    """Incidence recursion from a boundary at depth zero. i = 0 for L."""
    H, V, F = {}, {}, {}
    for d in range(W + 1):
        for i, c in enumerate('LR'):
            I = H.get((1-i, d-A), 0)
            J = V.get((1-i, d-B), 0)
            K = prefix(w, c, I+J)
            H[i, d], V[i, d] = K-I, K-J
            F[i, d] = K
    return F


def strip_cap(w, A, B, W, k=0):
    """Upper bound on P/g for exact extent W. Zero means impossible.

    If k is positive the result uses the corresponding fresh-entry theorem.
    """
    assert set(w) == set("LR") and 1 <= A <= B and gcd(A, B) == 1 and W >= 0
    delta = gcd(2, A+B)
    F = one_side(w, A, B, W)
    totals = [[0]*(2*B) for _ in range(2)]
    for h in range(W+1):
        for i in range(2):
            totals[i][h % (2*B)] += min(F[i, h], F[i, W-h])
    best = 0
    for phase in range(delta):
        # For odd A,B each extreme level has a single bad letter.
        allowed = phase if w[0] == "R" else 1-phase
        if delta == 2 and (allowed != 0 or W % 2 != 0):
            continue
        caps = []
        for r in range(phase, 2*B, delta):
            q = min(totals[0][r], totals[1][(r+B) % (2*B)])
            caps.append(q)
        if min(caps) >= 2*k+1:
            best = max(best, delta * sum(caps))
    return best


def depth_check(w, k):
    """For a compulsory interior site in every sufficiently distant column."""
    c, m = ('R', 4) if w in ('LRL', 'LRRRL') else ('L', 3)
    F = one_side(w, 1, 1, m-1)
    values = [F['LR'.index(c), j] for j in range(m)]
    cap = 2 * sum(values[::-2])
    assert cap < 2*k+1
    return c, m, values, cap


def main():
    for w, k in COSTS.items():
        c, m, _, _ = depth_check(w, k)
        assert strip_cap(w, 1, 1, 1, k) == 0
    print('A,B,' + ','.join(COSTS))
    for A, B in ((1,1), (1,2), (1,3), (1,7), (2,3), (3,5), (5,7),
                 (7,11), (7,31), (13,14), (49,99)):
        row = []
        for w, k in COSTS.items():
            c, m, _, _ = depth_check(w, k)
            lower = 2*B + 2*m*A - gcd(2, A+B)
            W = lower
            while strip_cap(w, A, B, W, k) == 0:
                W += 1
            row.append(W)
        print(A, B, *row, sep=',')


if __name__ == '__main__':
    main()
