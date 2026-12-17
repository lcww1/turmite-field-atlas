"""Independent colour check inside the finite square and exact limiting area."""

from polygon import *
from functools import cmp_to_key


def union(forms):
    # Sector boundaries. All outer edges lie on tau.z = den.
    rays = set(D)
    G = [g for g in forms if not g.fixed]
    for g in G:
        rays.update((primitive(g.r), primitive(g.s)))
        for j in G:
            gap = combo(g.tau, j.den, j.tau, -g.den)
            if gap != (0, 0):
                w = primitive(rot(gap))
                rays.update((w, neg(w)))

    def half(a):
        return int(a[1] < 0 or (a[1] == 0 and a[0] < 0))

    def cmp(a, b):
        return half(a) - half(b) or det(b, a)

    rays = sorted(rays, key=cmp_to_key(cmp))
    total = F(0)
    for a, b in zip(rays, rays[1:] + rays[:1]):
        assert det(a, b) > 0
        m = combo(a, 1, b, 1)
        hit = [g for g in G if all(dot(v, m) > 0 for v, _, _ in g.gates)]
        if not hit:
            continue
        best = min(hit, key=lambda g: F(dot(g.tau, m), g.den))
        for p in [a, b]:
            assert dot(best.tau, p) > 0 and all(
                dot(v, p) >= 0 for v, _, _ in best.gates
            )
            assert all(
                dot(g.tau, p) * best.den >= dot(best.tau, p) * g.den for g in hit
            )
        total += F(det(a, b) * best.den**2, 2 * dot(best.tau, a) * dot(best.tau, b))
    return total


def validate(ex):
    assert type(ex["word"]) is str and type(ex["north_in_frame"]) is int
    assert len(ex["delta"]) == 2 and len(ex["first"]) == 4
    assert all(
        type(i) is int
        for i in ex["delta"] + ex["first"] + [ex["radius"], ex["final_block"]]
    )
    assert all(type(s) is str for row in ex["rows"] for s in row)
    forms, blocks, fixed, added = prepare(ex)
    T = ex["radius"]
    assert isinstance(T, int) and T > 0
    check_cover(forms, T, ex["zones"])
    last = max(g.last(T) for g in forms)
    assert last == ex["final_block"] and last >= 0
    maxshift = max(max(abs(x), abs(y)) for *_, x, y in ex["zones"])
    t, x0, y0, h0 = ex["first"]
    x = y = 0
    h = ex["north_in_frame"]
    w = ex["word"]
    stride = 2 * T + 1
    board = bytearray(stride**2)
    centre = (stride + 1) * T
    nxt = list(range(1, len(w))) + [0]
    orig=ex["original"]
    edit,colour=ex["edit"],ex["colour"]
    assert type(edit) is int and 0<=edit<t and type(colour) is int and 0<=colour<21
    assert len(orig)==len(w)==21 and set(orig)==set(w)==set("LR")
    assert [j for j in range(21) if orig[j]!=w[j]]==[colour]
    for i in range(t):
        assert max(abs(x), abs(y)) + maxshift <= T
        k = centre + stride * x + y
        v = board[k]
        if i==edit:assert v==colour
        board[k] = nxt[v]
        h = (h + (1 if (orig if i<edit else w)[v] == "R" else -1)) % 4
        x += D[h][0]
        y += D[h][1]
    assert (x, y, h) == (x0, y0, h0)
    checks = 0
    basemax = max(max(abs(x), abs(y)) for _, _, pts in blocks for x, y, a in pts)
    for n in range(last + 1):
        for (u, v), other, points in blocks:
            du, dv = (other[0] - u, other[1] - v) if other else (0, 0)
            for j in range(n if other else 1):
                sx = n * u + j * du
                sy = n * v + j * dv
                if abs(sx) > T + basemax or abs(sy) > T + basemax:
                    continue
                for px, py, a in points:
                    x = px + sx
                    y = py + sy
                    if -T <= x <= T and -T <= y <= T:
                        k = centre + stride * x + y
                        assert board[k] == a, (w, n, x, y, a, board[k])
                        board[k] = nxt[a]
                        checks += 1
    area = union(forms)
    assert area > 0 and area == union(
        [g for g in forms if not g.fixed and g.classes == g.den]
    )
    return (
        w,
        ex["north_in_frame"],
        t,
        x0,
        y0,
        h0,
        *ex["delta"],
        fixed,
        added,
        len(forms),
        T,
        last,
        checks,
        len(ex["zones"]),
        str(area),
        str(2 * area / added),
    )


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("enable assertions")
    print(
        "rule,rotated_north,first_t,first_x,first_y,first_heading,delta_x,delta_y,fixed,additional,forms,radius,last_n,checks,sectors,scaled_area,limit"
    )
    for name in sys.argv[1:]:
        print(*validate(json.loads(Path(name).read_text())), sep=",", flush=True)
