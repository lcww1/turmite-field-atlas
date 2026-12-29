from broad import *

with open("postplan", "w") as out:
    for t, a in sorted(cases.items()):
        if a[4] != P or a[7] >= 10**11:
            continue
        x, y, h, f, p, n, b, r, z, d, m, q = a
        when, count = follow(t) or (10**11, -1)
        print(t, x, y, h, r, z, d, n, m, int(b in (U, V)), when, count, file=out)
