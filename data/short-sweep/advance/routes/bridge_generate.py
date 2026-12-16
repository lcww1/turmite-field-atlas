"""Generate the two newly identified separated 40-move families."""

from stretch import *
from generate import tag, layer, ports, array, output
from forty import pins, upper


def generate(p):
    a, b, z, start, end = PATCH[p]
    w, t, r, cut, rows = OBS[p]
    word = w[: max(r) + 1]
    assert start == 0
    pre, post = rows[1:a], rows[b:]
    lead = sum(map(len, pre))
    tail = sum(map(len, post))
    base = lead + 3 + 40 + tail
    table = {0: [], 1: build("base")[0][1]}
    table[2] = pins(upper(shifted(p, 0, 0)[-1]))
    table[3] = pins(upper(shifted(p, 0, 1)[-1]))
    edges = []

    def part(u, v, rs):
        ids = []
        for i, r in enumerate(rs):
            target = v
            if i + 1 < len(rs):
                target = len(table)
                table[target] = pins(upper(r))
            edge = (u, target, 0, 0, 0, False, tuple((x, h, g, False) for x, h, g in r))
            check_edge(edge, table, word)
            ids.append(len(edges))
            edges.append(edge)
            u = target
        return ids

    pref = part(1, 2, pre)
    suffix = part(2 + end, 0, post)
    body = {
        (i, j): part(2 + i, 2 + j, shifted(p, i, j))
        for i, j in product(range(2), repeat=2)
    }
    policy = " || ".join("i==" + str(k) for k, c in enumerate(word) if c == "R")
    family = f"Gate{p}"
    lines = [
        f"""namespace Diagonal.Choice.Detour.Network.{family}
set_option maxRecDepth 8192
set_option maxHeartbeats 14000000

def pattern : Profile := ⟨fun i => {policy}, {len(word)}⟩

def table : Table"""
    ]
    for i in sorted(table):
        if i:
            lines.append(f"| {i} => {ports(table[i])}")
    lines.append("| _ => []\n")
    names = []
    for i, (u, v, a, b, dx, m, r) in enumerate(edges):
        names.append("sw" + str(i))
        lines.append(f"def sw{i} : Edge := ⟨{u},{v},0,0,{dx},false,{layer(r)}⟩")
    lines.append(f"""def bank : List Edge := {array(names)}
theorem checked : bank.all (Edge.test pattern table)=true := by decide +kernel
theorem certified : Valid pattern table bank :=
  ⟨by decide +kernel, by decide +kernel, List.all_eq_true.mp checked⟩
""")
    for i, (u, v, a, b, dx, m, r) in enumerate(edges):
        lines.append(
            f"theorem r{i} : Rule bank {u} {v} 0 0 false {len(r)} {tag(r)} :=\n  rule sw{i} (List.getElem_mem (l:=bank) (n:={i}) (by decide))"
        )

    def path(ids, rest="done"):
        for i in reversed(ids):
            rest = f"(onePath (lift r{i} 0 (by decide) {rest}))"
        return rest

    def select(u):
        parts = []
        for v, h in enumerate(("ih.1", "ih.2")):
            i, j = body[u, v]
            parts.append(
                (tag(edges[i][-1]), f"(lift r{i} 0 (by decide) {path([j], h)})")
            )
        parts.sort()
        return f"forget (insert {parts[0][1]} (single {parts[1][1]}) (by decide))"

    c = tail + 40
    lines.append(f"""
theorem tail : Paths bank {2 + end} 0 {tail} 1 := {path(suffix)}

theorem middle (n : Nat) :
    Paths bank 2 0 ({c}+40*n) (2^n) ∧ Paths bank 3 0 ({c}+40*n) (2^n) := by
  induction n with
  | zero => exact ⟨{path(body[0, end], "tail")}, {path(body[1, end], "tail")}⟩
  | succ n ih =>
    rw [show {c}+40*(n+1)=20+(20+({c}+40*n)) by omega,
      show 2^(n+1)=2^n+2^n by rw [Nat.pow_succ];omega]
    exact ⟨{select(0)}, {select(1)}⟩

theorem series {{m : Nat}} {{f : Policy}} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) (n : Nat) :
    Many f m ({base}+40*n) (2^n) := by
  have a := multiplicity hm ext periodic certified {path(pref, "(middle n).1")}
  convert a using 1
  omega

def exampleWord : Policy := fun i => pattern.opening (i%{len(word)})
theorem fits : pattern.Supports exampleWord := by
  constructor
  · have q : ∀ i : Fin 9, exampleWord i.val=opening i.val := by decide +kernel
    exact fun i h => q ⟨i,h⟩
  · have q : ∀ i : Fin {len(word)}, exampleWord i.val=pattern.opening i.val := by decide +kernel
    exact fun i h => q ⟨i,h⟩

theorem shortest (n : Nat) : Many exampleWord {len(word)} ({base}+40*n) (2^n) :=
  series (by decide) fits (by intro i; simp [exampleWord]) n

end Diagonal.Choice.Detour.Network.{family}
#print axioms Diagonal.Choice.Detour.Network.{family}.series
#print axioms Diagonal.Choice.Detour.Network.{family}.shortest
""")
    expr = f"({c}+40*n)"
    for i in reversed(pref):
        expr = f"({len(edges[i][-1])}+{expr})"
    return (
        "\n".join(lines)
        .replace(
            "  convert a using 1\n  omega",
            f"  rw [show 3+{expr}={base}+40*n by omega] at a\n  exact a",
        )
        .replace("shortest", "exampleSeries")
    )


if __name__ == "__main__":
    output("Bridge", "import DCert\n\n" + generate(588) + "\n" + generate(808))
