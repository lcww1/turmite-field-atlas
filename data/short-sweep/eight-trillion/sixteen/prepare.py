"""Generate the component modules. Lean checks their individual claims."""

from pathlib import Path
import sys

out = Path(sys.argv[1])
slices = []


def fold(terms):
    if len(terms) == 1:
        return terms[0]
    m = len(terms) // 2
    return f"(chain {fold(terms[:m])} {fold(terms[m:])})"


def group(rows):
    left = rows[0][0]
    right = rows[-1][0]
    module = "Part" + str(len(slices)).zfill(4)
    lines = [
        "import KernelMove",
        "namespace Blank16." + module,
        "set_option maxRecDepth 400000",
        "set_option maxHeartbeats 800000000",
    ]
    terms = []
    for i, (t, s) in enumerate(rows):
        lines.append(f"def g{i} : Code := {s}")
        if i:
            lines.append(
                f"theorem e{i} : Done g{i - 1} {t - rows[i - 1][0]} g{i} := ⟨by decide +kernel⟩"
            )
            terms.append("e" + str(i))
    lines += [
        f"theorem packet : Done g0 {right - left} g{len(rows) - 1} :=\n  {fold(terms)}",
        "end Blank16." + module,
    ]
    (out / (module + ".lean")).write_text("\n".join(lines) + "\n")
    slices.append((module, left, right))


rows = []
marks = {
    124245760: "origin",
    124253146: "pre",
    124254056: "thirty",
    124254974: "thirtyOne",
    124255940: "edge",
}
stops = {}
for ln in sys.stdin:
    t, j, g = ln.split()
    pair = f"({g},{j})"
    t = int(t)
    rows.append((t, pair))
    if t in marks:
        stops[t] = pair
    if len(rows) > 16 or t in marks:
        group(rows)
        rows = rows[-1:]
assert len(rows) == 1 and rows[0][0] == 124255940 and len(stops) == 5
lines = ["import " + m for m, l, r in slices] + [
    "namespace Blank16",
    "set_option maxRecDepth 400000",
    "set_option maxHeartbeats 800000000",
]
for t, m in marks.items():
    lines.append(f"def {m} : Code := {stops[t]}")
prev = 0
for t, m in marks.items():
    name = "start" if prev == 0 else marks[prev]
    pieces = [i + ".packet" for i, l, r in slices if l >= prev and r <= t]
    lines.append(
        f"theorem to{m.capitalize()} : Done {name} {t - prev} {m} :=\n  {fold(pieces)}"
    )
    prev = t
lines.extend(
    [
        "theorem whole : Done start 124255940 edge :=\n  "
        + fold(["to" + m.capitalize() for m in marks.values()]),
        "end Blank16",
        "#print axioms Blank16.whole",
    ]
)
(out / "Replay.lean").write_text("\n".join(lines) + "\n")
print(len(slices), "groups through", prev, file=sys.stderr)
