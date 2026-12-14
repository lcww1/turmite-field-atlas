"""Translate the existing candidate schedule to concrete Lean verification inputs."""

import json
import sys
from pathlib import Path

base = Path(sys.argv[1])
sys.path.insert(0, str(base / "affine"))
from collections import defaultdict

from check import ZERO, Line, U, V, anchor

D = json.loads((base / "affine/schedule.json").read_text())


def ln(a):
    return f"⟨{a.c},{a.u},{a.v}⟩"


def word(c):
    return "0x" + format(c, "x")


def pp(z):
    x, y, d = z
    u, v = ((0, 1), (1, 0), (0, -1), (-1, 0))[d]
    return f"⟨({x},{y}),({u},{v})⟩"


def grid(g):
    c = u = v = 0
    for (x, y), a in g.items():
        assert -13 <= x <= 12 and -12 <= y <= 12
        assert all(0 <= b < 65536 for b in (a.c, a.u, a.v))
        i = 16 * (x + 13 + (y + 12) * 26)
        c += a.c << i
        u += a.u << i
        v += a.v << i
    return f"⟨{word(c)},\n    {word(u)},\n    {word(v)}⟩"


def scene(g, p=(0, 0, 0)):
    return "⟨" + pp(p) + ",\n   " + grid(g) + "⟩"


def emit(l, tail=False):
    out = []
    for d in l:
        q, j = d.fourth()
        out.append("⟨" + ln(q) + f",{j},true⟩")
    if tail:
        out.append("⟨⟨0,0,0⟩,1,false⟩")
    return (
        "[\n  "
        + ",\n  ".join(",".join(out[k : k + 6]) for k in range(0, len(out), 6))
        + "]"
    )


def packet_list(name):
    groups = D[name]["groups"]
    for i, (r, p) in enumerate(groups):
        r = Line(*r)
        block = [Line(*z) for z in p]
        add_tail = i + 1 == len(groups) and D[name]["tail"] == [1, 0, 0]
        assert len(block) <= 80 or r == Line(1)
        for j in range(0, len(block), 80):
            yield r, block[j : j + 80], add_tail and j + 80 >= len(block)


def advance(p, b, tail):
    x, y, d = p
    inc = defaultdict(Line)
    vec = ((0, 1), (1, 0), (0, -1), (-1, 0))
    for i, delay in enumerate(b + ([Line(1)] if tail else [])):
        q, j = delay.fourth()
        dx, dy = vec[d]
        lx, ly = vec[d - 1]
        z = ((x, y), (x + lx, y + ly), (x + lx - dx, y + ly - dy), (x - dx, y - dy))
        for a, site in enumerate(z):
            inc[site] += q + int(a < j) + int(i < len(b) and a == j)
        x, y = z[j]
        d = (d - j) % 4
        if i < len(b):
            d = (d + 1) % 4
            x += vec[d][0]
            y += vec[d][1]
    return (x, y, d), inc


def sizes(ls):
    c = u = v = d = e = f = 0
    t = ZERO
    for r, p, tail in ls:
        a = sum(p, ZERO) + len(p) + int(tail)
        c += a.c * r.c
        u += a.c * r.u + a.u * r.c
        v += a.c * r.v + a.v * r.c
        d += a.u * r.u
        e += a.u * r.v + a.v * r.u
        f += a.v * r.v
        t += r * len(p)
    return f"⟨{c},{u},{v},{d},{e},{f}⟩ " + ln(t)


def chunks(groups):
    chunk = []
    for z in groups:
        if sum(len(p) for r, p, t in chunk) + len(z[1]) > 90:
            yield chunk
            chunk = []
        chunk.append(z)
    yield chunk


def gen(name, dest, N=None):
    ns = name.capitalize()
    n = (
        Line(N)
        if N
        else 6 * (20 + U) + 3
        if name == "start"
        else 6
        * (20 + int(name[-1]) + 2 * U + (V + 1 if name.startswith("step") else 0))
        + 3
    )
    g = (
        defaultdict(Line)
        if N or name == "start"
        else anchor(D, int(name[-1]), U, V + 1 if name.startswith("step") else ZERO)
    )
    groups = list(packet_list(name))
    acc = [
        f"import Entrance\n/-! Checked symbolic subruns of the {name} schedule. -/\nnamespace Cubic.{ns}\nset_option maxRecDepth 100000\nset_option maxHeartbeats 80000000\n"
    ]
    acc.extend([f"def modulus : Line := {ln(n)}", "def s0 : Scene := " + scene(g)])
    p = (0, 0, 0)
    proof = ""
    for i, group in enumerate(chunks(groups)):
        z = []
        for r, b, tail in group:
            before = p
            p, dl = advance(p, b, tail)
            for y, q in dl.items():
                if r == Line(1):
                    g[y] += q
                else:
                    assert p == before
                    g[y] += r * (q - n * (q.c // n.c)).c
            z.append("⟨" + ln(r) + "," + emit(b, tail) + "⟩")
        acc.append("def s" + str(i + 1) + " : Scene := " + scene(g, p))
        acc.append("def p" + str(i) + " : List Packet := [\n  " + ",\n  ".join(z) + "]")
        acc.append(
            f"theorem part{i} : Across modulus s{i} s{i + 1} {sizes(group)} :=\n  certify p{i} (by decide +kernel)"
        )
        proof = "part0" if i == 0 else f"(Across.seq {proof} part{i})"
    acc.append(
        f"def last := s{i + 1}\ntheorem verified : Across modulus s0 last {sizes(groups)} :=\n  {proof}\n"
    )
    if N:
        d = sum(r.c * (sum(a.c for a in b) + len(b) + int(t)) for r, b, t in groups)
        c = sum(r.c * len(b) for r, b, t in groups)
        acc.append(
            f"theorem passed : gate last=true := by decide +kernel\ntheorem reached : done {N} {d} {c} := finite passed verified"
        )
    acc.append(f"end Cubic.{ns}\n#print axioms Cubic.{ns}.verified\n")
    (dest / (ns + ".lean")).write_text("\n\n".join(acc))
    print(ns, len(groups), i + 1, sum(a.c > 0 for a in g.values()), sizes(groups))


def direct(N):
    from itertools import groupby

    x = y = d = 0
    counts = defaultdict(int)
    cycles = []
    current = []
    wait = 0
    for i in range(500000):
        old = counts[x, y]
        counts[x, y] += 1
        if old % N in (2, N - 1):
            current.append(wait)
            wait = 0
            d = (d + 1) % 4
        else:
            wait += 1
            d = (d - 1) % 4
        a, b = ((0, 1), (1, 0), (0, -1), (-1, 0))[d]
        x += a
        y += b
        if x == y == d == 0 and wait == 0:
            cycles.append(tuple(current))
            current = []
        if y == 10:
            assert wait == 1 and x == -6 and d == 0
            cycles.append(tuple(current))
            break
    else:
        raise ValueError("move cap")
    D[f"case{N}"] = {
        "groups": [
            [[len(list(group)), 0, 0], [[a, 0, 0] for a in delays]]
            for delays, group in groupby(cycles)
        ],
        "tail": [1, 0, 0],
    }
    gen(f"case{N}", Path(sys.argv[2]), N)


for name in ("start", "step0", "step1", "end0", "end1"):
    gen(name, Path(sys.argv[2]))

for N in [14] + [6 * k + 3 for k in range(3, 20)]:
    direct(N)
