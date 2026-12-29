from table import *
from bisect import bisect_right

sides = [[(0, 0)] for _ in range(4)]
for row in rows("views"):
    t, d, n = map(int, row[:3])
    sides[d].append((t, n))
for side in sides:
    side.sort()


def cap(x, y, h, t):
    def lim(j):
        a = sides[(1 - j) % 4]
        return a[bisect_right(a, (t, 10**6)) - 1][1] - [y, x, -y, -x][j % 4]

    return min(lim(h), lim(h + 1) - 4)


direct = F + "3551000246" + "522542225422352666306331054203331443142"
L = {int(t) - 92 for t, w in rows("history") if w == direct}
with open("plan", "w") as file:
    for t in sorted(set(stripe) | {k for k in L if cases[k][5] >= 1000}):
        x, y, h, w, p, n, b, r, z, d, m, q = cases[t]
        end = max(n, m, cap(x, y, h, r)) + 7
        print(t, x, y, h, n, b, r, z, d, m, end, int(t in L and n >= 1000), file=file)
assert len(L) == 526
with open("all_direct", "w") as f:
    for t in sorted(L):
        print(t, *cases[t][:3], cases[t][5], file=f)
