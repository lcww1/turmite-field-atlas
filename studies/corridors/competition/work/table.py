import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "base"))
from audit import *

cases = {}
for name in ["watch.tsv", "late.tsv"]:
    for mode, t, *a in rows(name):
        t = int(t)
        if mode == "S":
            x, y, h, w, p, n, b = a
            cases[t] = [
                int(x),
                int(y),
                int(h),
                w,
                p,
                int(n),
                b,
                10**11,
                -1,
                -1,
                -1,
                "-",
            ]
        else:
            r, z, j, p, m, l = a
            assert cases[t][4] == p and cases[t][7] == 10**11
            cases[t][7:] = [int(r), int(z), int(j), int(m), l]


def pop(t):
    x, y, h, w, p, n, b, r, z, j, m, l = cases[t]
    return (
        "censored"
        if z == -1
        else "wrong"
        if (z, j) != (2, 1)
        else "empty"
        if not m
        else "gain"
        if m > n
        else "loss"
        if m < n
        else "same"
    )


stripe = [t for t, a in cases.items() if a[6] in (U, V)]
exact = [t for t in stripe if cases[t][4] == P]
