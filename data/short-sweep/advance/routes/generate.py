"""Emit transparent Lean layers and polynomial-size proof terms.

All the entries and intermediate counts become kernel obligations.
Python is outside the trusted proof base.
"""

from routes import *
import sys


def boolean(x):
    return "true" if x else "false"


def pin(p):
    h, x, d, m = p
    return f"⟨⟨{h},{x},Dir.{'NESW'[d]}⟩,{boolean(m)}⟩"


def ports(u):
    return "[\n  " + ",\n  ".join(f"({pin(p)},{pin(q)})" for p, q in u) + "]"


def layer(r, y=0):
    blocks = []
    v = ""
    size = 0
    for x, h, g, m in r:
        right = boolean((g - h) % 4 == 1)
        pt = pin((y, x, h, m))
        if g < 2:
            v += f".more {pt} {right} ("
            size += 1
        else:
            blocks.append(v + f".last {pt} {right}" + ")" * size)
            size = 0
            v = ""
    assert size == 0
    return "[\n  " + ",\n  ".join(blocks) + "]"


def array(names):
    return (
        "[\n  "
        + ",\n  ".join(", ".join(names[k : k + 10]) for k in range(0, len(names), 10))
        + "]"
    )


def output(name, s):
    p = ROOT / "lean" / (name + ".lean")
    if "--check" in sys.argv:
        assert s == p.read_text(), p
    else:
        p.write_text(s)
    print(name, len(s), "characters", flush=True)


def data():
    table = {}
    parts = {}
    for name in profiles:
        t, e = build(name)
        for k, v in t.items():
            assert table.setdefault(k, v) == v
        parts[name] = e
    basic = len(parts["base"])
    assert (
        parts["first"][:basic]
        == parts["second"][:basic]
        == parts["third"][:basic]
        == parts["base"]
    )
    assert parts["second"][basic + 12 :] == parts["third"][basic:]
    extra = dict(
        Core=parts["base"],
        Left=parts["first"][basic:],
        Right=parts["second"][basic : basic + 12],
        Return=parts["third"][basic:],
    )
    names = defaultdict(list)
    lines = [
        """import DCert

/-! Concrete edge templates shared among three longer opening families. -/
namespace Diagonal.Choice.Detour.Network
set_option maxRecDepth 8192
set_option maxHeartbeats 40000000
def chart : Table"""
    ]
    for u in sorted(table):
        if u:
            lines.append(f"| {u} => {ports(table[u])}")
    lines.append("| _ => []\n")
    for name, group in extra.items():
        for i, (u, v, a, b, s, m, r) in enumerate(group):
            k = f"row{name}{i}"
            lines.append(
                f"def {k} : Edge := ⟨{u},{v},{a},{b},{s},{boolean(m)},{layer(r)}⟩\n"
            )
            names[name].append(k)
    lines.append("end Diagonal.Choice.Detour.Network\n")
    output("RowBank", "\n".join(lines))
    for name, labels in [
        ("First", ["Core", "Left"]),
        ("Second", ["Core", "Right", "Return"]),
        ("Third", ["Core", "Return"]),
    ]:
        names0 = sum((names[k] for k in labels), [])
        pr = profiles[name.lower()]
        formula = " || ".join(f"i=={i}" for i, c in enumerate(pr) if c == "R")
        lines = [
            f"""import RowBank

/-! Literal palette condition {pr} and a bound at every period. -/
namespace Diagonal.Choice.Detour.Network.{name}
set_option maxRecDepth 8192
set_option maxHeartbeats 50000000

def pattern : Profile := ⟨fun i => {formula}, {len(pr)}⟩
def bank : List Edge := {array(names0)}

theorem checked : bank.all (Edge.test pattern chart)=true := by decide +kernel

theorem certified : Valid pattern chart bank :=
  ⟨by decide +kernel, by decide +kernel, List.all_eq_true.mp checked⟩

theorem separate : bank.Pairwise Distinct := by decide +kernel

theorem all_periods {{m : Nat}} {{f : Policy}} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) (p : Nat) :
    Many f m (3+p) (tally bank p 1 0 p) :=
  count_all hm ext periodic certified separate p

theorem every_path {{m : Nat}} {{f : Policy}} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) {{p n : Nat}} (pack : Paths bank 1 0 p n) :
    Many f m (3+p) n :=
  multiplicity hm ext periodic certified pack

end Diagonal.Choice.Detour.Network.{name}
#print axioms Diagonal.Choice.Detour.Network.{name}.all_periods
"""
        ]
        output(name, "".join(lines))
        if "--data" not in sys.argv:
            counts(name, names0)


def tag(r):
    return 2 ** len(r) + sum(
        ((g - h) % 4 == 1) << i for i, (_, h, g, m) in enumerate(r)
    )


def counts(name, names):
    targets = {
        "First": [360, 424, 552, 808],
        "Second": [424, 552, 808],
        "Third": [368, 480, 460, 908],
        "Joined": [852, 908, 932],
    }[name]
    if name == "Joined":
        from link import Full

        g = Full()
    else:
        g = Routes(name.lower())
    lines = [
        f"""import {name}

/-! Positive branches of the dynamic programme. -/
namespace Diagonal.Choice.Detour.Network.{name}
set_option maxRecDepth 8192
set_option maxHeartbeats 5000000
"""
    ]
    names0 = {(0, 0, 0): "done"}
    used = set(range(len(g.edges))) if name == "Joined" else set()

    def prove(u, z, p):
        if (u, z, p) in names0:
            return names0[u, z, p]
        branches = []
        for i, v, w, dx, row, d in g.options(u, z):
            price = p - len(row)
            if not g.count(v, w, price):
                continue
            if i not in used:
                used.add(i)
                a, b, _, m = g.edges[i][2:6]
                lines.append(
                    f"theorem r{i} : Rule bank {u} {v} {a} {b} {boolean(m)} {len(row)} {tag(row)} :=\n  rule {names[i]} (List.getElem_mem (l:=bank) (n:={i}) (by decide))"
                )
            child = prove(v, w, price)
            branches.append((tag(row), f"(lift r{i} {d} (by decide) {child})"))
        branches.sort()
        node = f"w{len(names0)}"
        if len(branches) == 1:
            body = "onePath " + branches[0][1]
        else:
            assert branches
            body = "single " + branches.pop()[1]
            while branches:
                body = (
                    "insert " + branches.pop()[1] + "\n    (" + body + ") (by decide)"
                )
            body = "forget (" + body + ")"
        lines.append(
            f"theorem {node} : Paths bank {u} {z} {p} {g.count(u, z, p)} :=\n  {body}"
        )
        names0[u, z, p] = node
        return node

    titles = []
    for n in targets:
        assert g.ways(n) > 0
        t = prove(1, 0, n - 3)
        lines.append(f"""
theorem count{n} {{m : Nat}} {{f : Policy}} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) : Many f m {n} {g.ways(n)} :=
  every_path hm ext periodic {t}
""")
        titles.append(f"#print axioms Diagonal.Choice.Detour.Network.{name}.count{n}")
    lines.append("end Diagonal.Choice.Detour.Network." + name)
    doc = "\n".join(lines + titles) + "\n"
    if name == "Joined":
        doc = doc.replace("pattern.Supports", "Third.pattern.Supports")
    output(name + "Counts", doc)


if __name__ == "__main__":
    data()
