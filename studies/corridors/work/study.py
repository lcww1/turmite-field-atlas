from examples import *
import csv, collections as C


def rows(n):
    return (list(map(int, l.split())) for l in raw(n).splitlines())


def write(fn, header, values):
    with open(fn, "w", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(header.split())
        w.writerows(values)


def summary():
    S = {
        r[2]: r
        for r in (
            list(map(int, l.values()))
            for l in csv.DictReader(open(root / "data/strips.csv"))
        )
    }
    P = {(v[0], v[1]): v for v in S.values()}
    assert len(S) == 39404
    Z = {t: (d, x, y, p) for t, d, x, y, p in rows("bands")}
    assert len(Z) == 333980
    for t, (d, x, _, u, y, _, p, *_) in S.items():
        if p < 4:
            Z[t] = (d, x, y, p)
        assert Z[t] == (d, x, y, p)
    assert len(Z) == 334094
    V = C.defaultdict(list)
    for t, (d, x, y, p) in Z.items():
        V[d, x].append((t, y, p))
    K = C.Counter()
    hidden = []
    contact = {}
    for t, u, m, i, h, b in rows("contacts"):
        assert t not in contact
        d, x, y, p = Z[t]
        if u < 0:
            kind = "open" if u == -2 else "unready"
        elif (m, i, h) == (0, 0, 1) and b in (0, 4, 5):
            kind = "foot"
        elif (m, i, h) == (1, -1, 1):
            kind = "outer"
        else:
            kind = "other"
        contact[t] = u, m, i, h, b
        K["all", kind] += 1
        if t in S:
            z = S[t]
            assert u > 0
            K["grown" if z[20] > p else "short", kind] += 1
        if kind in ("foot", "outer"):
            dep = u + 2 * (kind == "foot")
            if p >= 3:
                a = [
                    (t1, y1, p1)
                    for t1, y1, p1 in V[d, x + 1]
                    if t1 <= dep
                    and y1 <= y - 1
                    and dep - t1 == 2 * (y - 1 - y1)
                    and y1 + 2 * p1 >= y + 2 * p + 1
                ]
                assert len(a) == 1 and dep >= t + 4 * p - 2
                t1, y1, p1 = a[0]
                if t in S and S[t][20] <= p:
                    assert u > S[t][3]
                    hidden.append(
                        ["ENWS"[d], x, y, p, S[t][20], t, u, t1, y1, p1, kind]
                    )
    assert len(contact) == len(Z) and len(hidden) == 113
    print("Contact classes", sorted(K.items()))
    write(
        "delayed.csv",
        "side level startY width nextFirst clock touch laterClock laterY laterWidth entry",
        hidden,
    )
    west = {
        x: t
        for t, (d, x, y, p) in Z.items()
        if d == 2 and x + y == 5967 and p == x - 4290
    }
    assert sorted(west) == list(range(4292, 7317))
    assert all(
        contact[west[x]] == (west[x + 1] - 2, 0, 0, 1, 0) for x in range(4292, 7315)
    )
    assert contact[west[7315]][1:] == (0, 4, 1, 0) and contact[west[7316]][1:] == (
        0,
        2,
        1,
        0,
    )
    assert all(
        contact[P[1, x][2]] == (P[1, x + 1][2] - 2, 0, 0, 1, 0) for x in range(639, 651)
    )
    assert contact[P[1, 651][2]][1:] == (0, 24, 1, 0)
    # For west, mark whether it is still the first sweep at this level.
    g = [
        [x, t, 5967 - x, x - 4290, int(t == P[2, x][2]), P[2, x][6], *contact[t]]
        for x, t in sorted(west.items())
    ]
    print(
        "West chain",
        len(g),
        "secondary",
        sum(not v[4] for v in g),
        "width at last",
        g[-1][3],
    )
    write(
        "west.csv",
        "level clock y pairs first primaryWidth touch dx dy heading below",
        g,
    )
    ee = []
    for t, d, x, y, r, u, v, c in rows("views"):
        assert c >= 0 and c != ideal(u, v) and max(abs(u), abs(v)) == r + 1
        if x == 1:
            continue
        a = P[d, x - 1]
        assert a[3] == t and a[5] == y
        if a[16]:
            continue
        s = a[19]
        assert a[20] == s // 2 + 1
        ee.append([7, t, "ENWS"[d], x, y, r, 2 * s + 2 - s % 2])
    observed = list(rows("sixteen"))
    walls = raw("walls.tsv").splitlines()[1:]
    assert len(observed) == 40860
    for (t, d, x, y, r, s, old), z in zip(observed, walls):
        assert list(map(int, z.split()))[:6] == [
            t,
            d,
            x,
            y,
            y + 2 * (s // 2) + 1,
            s // 2,
        ]
        if x > 1 and old == 0:
            ee.append([16, t, "NESW"[d], x, y, r, 2 * s + 2 - s % 2])
    hist = []
    for r in (103, 500, 1000, 1250, 1311, 1500, 1800, 1874):
        a, b = [[w[-1] for w in ee if w[0] == k and w[-2] >= r] for k in (7, 16)]
        hist.append(
            [
                r,
                len(a),
                len(set(a)),
                min(a),
                max(a),
                len(b),
                len(set(b)),
                min(b, default=None),
                max(b, default=None),
                len(set(a) & set(b)),
            ]
        )
        print("Radius", hist[-1])
    assert hist[3][1:3] == [1309] * 2 and hist[3][5:7] == [961] * 2
    assert hist[-1][1:5] == [2, 2, 7522, 7526]
    write(
        "entrances.csv",
        "rule clock side level tangent radius length",
        [v for v in ee if v[-2] >= 103],
    )
    write(
        "radii.csv",
        "radius count7 distinct7 min7 max7 count16 distinct16 min16 max16 sharedLengths",
        hist,
    )
    assert all(
        w[-1] == 4 * (w[3] - 4290) - 2
        for w in ee
        if w[0] == 7 and w[2] == "W" and 6082 <= w[3] <= 7083
    )


if __name__ == "__main__":
    summary()
