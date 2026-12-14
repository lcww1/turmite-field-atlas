"""Independent check of the five packet lists by integer division on affine parameters.
This file does not import the searcher, forward checker or general walkers.
"""

import json
from collections import Counter
from pathlib import Path

if not __debug__:
    raise RuntimeError("keep assertions enabled")
TRIANGLE = ((0, 0), (1, 0), (0, 1))


def value(expr, u, v):
    assert len(expr) == 3 and all(type(x) == int for x in expr)
    a, b, c = expr
    return a + b * u + c * v


def nonnegative(triple):
    # f is affine in the two free nonnegative integers.
    a, b, c = triple
    assert a >= 0 and b >= a and c >= a, triple


def divisible(triple, moduli):
    a, b = divmod(triple[0], moduli[0])
    assert not b
    assert all(x == a * n for x, n in zip(triple, moduli, strict=True)), (
        triple,
        moduli,
    )


def chop(q, pos, head, L, right, before):
    # Trace exactly four successive left turns, cutting the final partial cycle.
    # Store positions as complex integer pairs. No large integer enters a coordinate.
    assert L >= 0
    z, d = pos, head
    pats = []
    for i in range(4):
        pats.append((z, d))
        d = d * 1j
        z += d
    assert z == pos and d == head and len({v for v, _ in pats}) == 4
    reads = []
    for i, (z, d) in enumerate(pats):
        skip = (L + 3 - i) // 4
        plus = int(i == L % 4 and right)
        reads.append((z, before[z] + q[z], skip, plus))
        q[z] += skip + plus
    z, d = pats[L % 4]
    if right:
        d = d * (-1j)
        z += d
    return z, d, reads


def execute(delays, finish, prior):
    q = Counter()
    pos = 0j
    head = 1j
    data = []
    for d in delays:
        pos, head, row = chop(q, pos, head, d, True, prior)
        data.extend(row)
    pos, head, row = chop(q, pos, head, finish, False, prior)
    data.extend(row)
    assert sum(q.values()) == sum(delays) + len(delays) + finish
    assert min(q.values()) >= 0
    return pos, head, q, data


def no_hit(sites, amounts, moduli, sym):
    # No residue sym occurs in [site,site+amount).
    # Both floors below must be the same integer, uniformly on both endpoints.
    q = (sites[0][0] - 1 - sym) // moduli[0]
    for labels in sites:
        nonnegative([x - 1 - sym - q * n for x, n in zip(labels, moduli, strict=True)])
        nonnegative(
            [
                sym + (q + 1) * n - x - c
                for x, c, n in zip(labels, amounts, moduli, strict=True)
            ]
        )


def inspect(samples, moduli, r, repeated):
    counts = [s[2] for s in samples]
    endadj = {}
    for z in counts[0]:
        delta = [g[z] for g in counts]
        if repeated:
            # For a repeated packet, remove integral multiples of the word length
            # before comparing its first and last copy.
            dn = moduli[1] - moduli[0]
            assert dn > 0
            slope = (delta[1] - delta[0]) // dn
            s = delta[0] - moduli[0] * slope
            assert all(d == s + n * slope for d, n in zip(delta, moduli, strict=True))
            endadj[z] = [s * (i - 1) for i in r]
        else:
            endadj[z] = [0, 0, 0]
    rows = list(zip(*(s[3] for s in samples), strict=True))
    checked = 0
    for row in rows:
        z, _, _, right = row[0]
        assert all(i == z and e == right for i, _, _, e in row)
        left = [l for _, _, l, _ in row]
        nonnegative(left)
        if not any(left) and not right:
            continue
        first = [c for _, c, _, _ in row]
        last = [x + y for x, y in zip(first, endadj[z], strict=True)]
        if any(left):
            no_hit((first, last), left, moduli, 2)
            no_hit((first, last), left, moduli, -1)
        if right:
            special = (first[0] + left[0]) % moduli[0]
            assert special in (2, moduli[0] - 1)
            beta = 2 if special == 2 else -1
            k = (first[0] + left[0] - beta) // moduli[0]
            for labels in (first, last):
                assert all(
                    x + y == k * n + beta
                    for x, y, n in zip(labels, left, moduli, strict=True)
                )
        checked += 1
    return checked, endadj


def anchors(doc, j, k):
    if j is None:
        return Counter()
    a = (j - 20) // 2
    b = k - j
    assert a >= 0 and b >= 0
    table = doc["anchor" + str(j % 2)]
    out = Counter()
    for x, y, s, t, r in table:
        assert all(type(i) == int for i in (x, y, s, t, r))
        assert abs(x) <= 10 and abs(y) <= 10 and complex(x, y) not in out
        out[complex(x, y)] = s + t * a + r * b
    return out


def phases(name):
    for u, v in TRIANGLE:
        if name == "start":
            yield 20 + u, None, 20
        else:
            j = 20 + int(name[-1]) + 2 * u
            if name.startswith("step"):
                yield j + 1 + v, j, j + 1
            else:
                yield j, j, None


def run(doc, name):
    phases3 = list(phases(name))
    boards = [anchors(doc, j, k) for k, j, _ in phases3]
    moduli = [6 * k + 3 for k, j, _ in phases3]
    final = [anchors(doc, end, k) for k, j, end in phases3]
    may = set()
    must = set()
    tested = 0
    spec = doc[name]
    for index, (copies, packet) in enumerate(spec["groups"]):
        last_group = index + 1 == len(spec["groups"])
        reps = [value(copies, u, v) for u, v in TRIANGLE]
        nonnegative([r - 1 for r in reps])
        samples = []
        for (u, v), s in zip(TRIANGLE, boards, strict=True):
            tail = value(spec["tail"], u, v) if last_group else 0
            delays = [value(expr, u, v) for expr in packet]
            assert all(
                expr[1] % 4 == 0 and expr[2] % 4 == 0
                for expr in [*packet, spec["tail"]]
            )
            pos, head, q, data = execute(delays, tail, s)
            assert (pos, head) == (
                (-6 + 10j if name.startswith("end") and last_group else 0j),
                1j,
            )
            samples.append((pos, head, q, data))
        if name.startswith("end") and last_group:
            assert reps == [1, 1, 1]
        checks, correction = inspect(samples, moduli, reps, reps != [1, 1, 1])
        tested += checks
        for z in samples[0][2]:
            gains = [s[2][z] for s in samples]
            nonnegative(gains)
            if any(gains):
                may.add(z)
            if gains[0] > 0:
                must.add(z)
            if not (-7 <= z.real <= 6 and -6 <= z.imag <= 6) and any(gains):
                assert name.startswith("end") and reps == [1, 1, 1]
            for g, one, adj in zip(boards, gains, correction[z], strict=True):
                g[z] += one + adj
    assert must == may
    if name.startswith("end"):
        for z in set().union(*boards):
            if not (-7 <= z.real <= 6 and -6 <= z.imag <= 6):
                assert all(s[z] == boards[0][z] for s in boards)
    else:
        for z in set().union(*boards, *final):
            divisible([s[z] - g[z] for s, g in zip(boards, final, strict=True)], moduli)
    return boards[0], must, tested


def product(a, b):
    # Polynomial coefficients in the order 1,u,v,u²,uv,v².
    x, y, z = a
    r, s, t = b
    return (x * r, x * s + y * r, x * t + z * r, y * s, y * t + z * s, z * t)


def duration(spec):
    coeff = [spec["tail"][0], spec["tail"][1], spec["tail"][2], 0, 0, 0]
    for copies, word in spec["groups"]:
        total = [
            len(word) + sum(w[0] for w in word),
            sum(w[1] for w in word),
            sum(w[2] for w in word),
        ]
        coeff = [x + y for x, y in zip(coeff, product(copies, total), strict=True)]
    return coeff


def verify():
    doc = json.loads(Path(__file__).with_name("schedule.json").read_text())
    coords = {
        "start": (20, 1, 0),
        "step0": (21, 2, 1),
        "step1": (22, 2, 1),
        "end0": (20, 2, 0),
        "end1": (21, 2, 0),
    }
    results = {}
    for name, k in coords.items():
        r = run(doc, name)
        a, b, c = (
            (3052, 1920, 960)
            if name == "start"
            else ((144, 96, 48) if name.startswith("step") else (2012, 120, 24))
        )
        lin = product(k, [1, 0, 0])
        sq = product(k, k)
        expected = [b * x + c * y for x, y in zip(lin, sq, strict=True)]
        expected[0] += a
        assert expected == duration(doc[name])
        terms = [
            sum(rep[i] * len(items) for rep, items in doc[name]["groups"])
            for i in range(3)
        ]
        c0, slope = (
            (542, 320)
            if name == "start"
            else ((24, 16) if name.startswith("step") else (334, 8))
        )
        assert terms == [c0 + slope * k[0], slope * k[1], slope * k[2]]
        results[name] = r
        print(name, r[2], "integer quotient tests, clock coefficients", expected)
    assert [
        3052 + 2012 - 20 * 144,
        1920 + 120 - 20 * 96 + 144,
        960 + 24 - 20 * 48 + 96,
        48,
    ] == [2184, 264, 120, 48]
    sites = results["start"][1]
    assert len(sites) == 82
    assert all(-7 <= z.real <= 6 and -6 <= z.imag <= 6 for z in sites)
    for m in ("step0", "step1"):
        assert results[m][1] <= sites
    # Independent direct literal simulation for the reference mouth.
    pos = 0j
    h = 1j
    g = Counter()
    for _ in range(2804):
        c = g[pos] % 14
        g[pos] += 1
        h *= -1j if c in {2, 13} else 1j
        pos += h
    assert pos == -6 + 10j and h == 1j and len(g) == 402 and max(z.imag for z in g) < 10
    for m in ("end0", "end1"):
        out, scope, _ = results[m]
        assert scope | sites == set(g)
        exterior = {
            z: c for z, c in g.items() if not (-7 <= z.real <= 6 and -6 <= z.imag <= 6)
        }
        assert len(exterior) == 220 and all(out[z] == c for z, c in exterior.items())
    assert sum(r[2] for r in results.values()) == 13611
    print("Whole exterior and first y=10 agree in both parity branches.")


if __name__ == "__main__":
    verify()
