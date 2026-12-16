"""Emit literal finite witnesses. The generated values are untrusted suggestions.
All logical checks, including the blank prefix, are performed in Lean.
"""

from pathlib import Path
import sys
from itertools import groupby

first = 500195
span = 19344
word = "LLRLRRLLL"
WIDTH = 480
CHUNK = 896
GROUP = 20


def slot(x, y):
    assert -48 <= x < 252 and -248 <= y < 232
    return (x + 48) * WIDTH + y + 248


def emit(value):
    return 'grid! "' + value.hex().lstrip("0") + '"' if any(value) else "0"


def trace():
    field = bytearray(300 * WIDTH)
    x = y = d = seen = 0
    for t in range(first + span + 1):
        k = slot(x, y)
        u = field[k]
        yield (t, x, y, d, seen, u, field)
        if t == first + span:
            break
        seen += not u
        field[k] += 1
        d = (d + (1 if word[u % 9] == "R" else -1)) % 4
        x += (0, 1, 0, -1)[d]
        y += (1, 0, -1, 0)[d]


def point(x, y, d, seen, field):
    return f"⟨{slot(x, y)}, {d}, {emit(field[::-1])}, {seen}⟩"


def join(terms, op):
    if len(terms) == 1:
        return terms[0]
    j = len(terms) // 2
    return f"({op} {join(terms[:j], op)} {join(terms[j:], op)})"


def preamble(imports):
    return (
        "".join("import " + m + "\n" for m in imports)
        + """
namespace StripMotion.Triangle
open StripGeometry
set_option maxRecDepth 65536
set_option maxHeartbeats 64000000
"""
    )


def prefix(root):
    states = []
    for t, x, y, d, seen, u, field in trace():
        if t == first or t % CHUNK == 0:
            states.append((t, point(x, y, d, seen, field)))
        if t == first:
            assert (x, y, d, seen) == (238, -239, 1, 66721)
            break
    modules = []
    for i in range(0, len(states) - 1, GROUP):
        m = f"Prefix{i // GROUP:03d}"
        modules.append(m)
        j = min(i + GROUP, len(states) - 1)
        heading = preamble(["Replay", "HexData"]) + f"namespace {m}\n"
        with (root / (m + ".lean")).open("w") as f:
            f.write(heading)
            for k in range(i, j + 1):
                f.write(f"def p{k} : Point := {states[k][1]}\n")
            terms = []
            for k in range(i, j):
                length = states[k + 1][0] - states[k][0]
                f.write(
                    f"theorem h{k} : Goes p{k} p{k + 1} {length} := checked (by decide +kernel)\n"
                )
                terms.append(f"h{k}")
            f.write(
                f"theorem lap : Goes p{i} p{j} {states[j][0] - states[i][0]} := {join(terms, 'append')}\n"
            )
            f.write(f"end {m}\nend StripMotion.Triangle\n")
    (root / "prefix.list").write_text("\n".join(modules) + "\n")
    with (root / "Entrance.lean").open("w") as f:
        f.write(preamble(modules))
        f.write(f"def prefixEnd : Point := {modules[-1]}.p{len(states) - 1}\n")
        f.write(
            f"theorem arrived : Goes start prefixEnd {first} := {join([m + '.lap' for m in modules], 'append')}\n"
        )
        f.write(
            "end StripMotion.Triangle\n#print axioms StripMotion.Triangle.arrived\n"
        )


# Each cut is a seam, chosen where the actual walk crosses it cleanly.
cuts = [
    (-70, -1, -126),
    (-72, -2, -126),
    (-72, -2, -126),
    (-71, -2, -126),
    (-70, -2, -125),
    (-72, -2, -126),
]


def section(q, row):
    x, y, *_ = q
    v, u, d = cuts[row]
    if x >= 220:
        return "low" if y < v else "vert" if y < v + 12 else "high"
    return (
        "low"
        if y < d
        else "back"
        if y < d + 6
        else "inner"
        if y < u
        else "down"
        if y < u + 6
        else "high"
    )


def routes(root):
    log = []
    for t, x, y, d, seen, u, field in trace():
        if t >= first:
            log.append((x, y, d, seen))
    starts = [
        next(j for j, r in enumerate(log) if r[0] == col) for col in range(238, 245)
    ]
    assert starts[0] == 0 and starts[-1] == span
    pieces = []
    for i in range(6):
        row = []
        for part, group in groupby(
            range(starts[i], starts[i + 1]), lambda j: section(log[j], i)
        ):
            group = list(group)
            row.append((part, group[0], group[-1] + 1))
        assert [p for p, _, _ in row] == [
            "low",
            "vert",
            "high",
            "down",
            "inner",
            "back",
            "low",
        ]
        pieces.append(row)
    steps = {j for row in pieces for _, j, _ in row} | {span}
    with (root / "States.lean").open("w") as f:
        f.write(preamble(["Finite", "HexData"]))
        for t, x, y, d, seen, u, field in trace():
            if t - first in steps:
                f.write(f"def b{t - first} : Point := {point(x, y, d, seen, field)}\n")
        for i, (v, a, b) in enumerate(cuts):
            f.write(
                f"def seam{i} : Cut := ⟨{v},{a},{b},by decide,by decide,by decide⟩\n"
            )
        f.write("end StripMotion.Triangle\n")
    fixed = {}
    for i, row in enumerate(pieces):
        slim = []
        for part, a, b in row:
            for j in range(a, b, 650):
                slim.append((part, j, min(j + 650, b)))
                if j not in steps:
                    fixed[j] = i
        pieces[i] = slim
    with (root / "Midpoints.lean").open("w") as f:
        f.write(preamble(["States", "Shape"]))
        for t, x, y, d, seen, u, field in trace():
            if t - first in fixed:
                f.write(f"def b{t - first} : Point := {point(x, y, d, seen, field)}\n")
        f.write("end StripMotion.Triangle\n")
    for i, row in enumerate(pieces):
        with (root / f"Lane{i}.lean").open("w") as f:
            f.write(preamble(["Midpoints"]))
            names = []
            for part, j, k in row:
                duration = k - j
                fresh = log[k][3] - log[j][3]
                names.append(f"pass{j}")
                f.write(f"""theorem pass{j} : Lane seam{i} (Part.{part}.fromCorner) b{j} b{k}
    {duration} (Part.{part}.last 1*{duration}) {fresh} (Part.{part}.last 1*{fresh}) Part.{part}.toCorner :=
  Lane.check seam{i} .{part} b{j} b{k} {duration} {fresh}
    (by decide +kernel) (by decide +kernel) (by decide +kernel)
""")
            a, b = starts[i : i + 2]
            j = sum(k - m for p, m, k in row if p in ("vert", "down", "back"))
            h = sum(
                log[k][3] - log[m][3]
                for p, m, k in row
                if p in ("vert", "down", "back")
            )
            f.write(f"""theorem row{i} : Lane seam{i} .low b{a} b{b}
    {b - a} {j} {log[b][3] - log[a][3]} {h} .low :=
  {join(names, "Lane.join")}

theorem seamCheck{i} : Periodic (inflate b{a}) :=
  periodic b{a} (by decide +kernel)
end StripMotion.Triangle
""")
    with (root / "Columns.lean").open("w") as f:
        f.write(preamble([f"Lane{i}" for i in range(6)]))
        f.write(f"""theorem seamCheck6 : Periodic (inflate b{span}) :=
  periodic b{span} (by decide +kernel)
""")
        terms = [
            f"(Lane.standard row{i} seamCheck{i} seamCheck{i + 1})" for i in range(6)
        ]
        f.write(f"""theorem lap : Lane std .low b0 b{span} 19344 480 3027 72 .low :=
  {join(terms, "Lane.join")}
end StripMotion.Triangle
#print axioms StripMotion.Triangle.lap
""")

    modules = []
    for start in range(142, 252, 10):
        end = start + 10
        name = f"Compare{start}"
        modules.append(name)
        with (root / (name + ".lean")).open("w") as f:
            f.write(preamble(["States"]))
            names = []
            for k in range(start, end):
                names.append(f"checked{k}")
                f.write(
                    f"theorem checked{k} : RangeOK b0 b{span} {k} {k + 1} := RangeOK.verify (by decide +kernel)\n"
                )
            f.write(
                f"theorem band{start} : RangeOK b0 b{span} {start} {end} := {join(names, 'RangeOK.join')}\nend StripMotion.Triangle\n"
            )
    (root / "closure.list").write_text("\n".join(modules) + "\n")
    with (root / "Comparison.lean").open("w") as f:
        f.write(preamble(modules))
        f.write(f"""theorem closed : Anchor (inflate b0) (inflate b{span}) :=
  anchored {join(["band" + str(i) for i in range(142, 252, 10)], "RangeOK.join")}
end StripMotion.Triangle
#print axioms StripMotion.Triangle.closed
""")


if __name__ == "__main__":
    dest = Path(sys.argv[1])
    if "prefix" in sys.argv[2:] or len(sys.argv) == 2:
        prefix(dest)

    if "routes" in sys.argv[2:] or len(sys.argv) == 2:
        routes(dest)
