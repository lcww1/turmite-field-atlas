"""A fixed two-state family with exactly checked local choices."""

from forty import *
from generate import boolean, tag, layer, ports, array, output


def generate_switch():
    T, edges = packets()
    lines = [
        """import DCert

/-! Interfaces reconstructed from the two fresh 372/1092 records. -/
namespace Diagonal.Choice.Detour.Network.Forty
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000

def pattern : Profile := ⟨fun i => i==2 || i==4 || i==5 || i==9, 15⟩

def table : Table"""
    ]
    for i in sorted(T):
        if i:
            lines.append(f"| {i} => {ports(T[i])}")
    lines.append("| _ => []\n")
    names = []
    for i, (u, v, a, b, dx, m, r) in enumerate(edges):
        assert a == b == 0 and not m
        names.append("sw" + str(i))
        lines.append(f"def sw{i} : Edge := ⟨{u},{v},0,0,{dx},false,{layer(r)}⟩")
    lines.append(f"""def bank : List Edge := {array(names)}
theorem checked : bank.all (Edge.test pattern table)=true := by decide +kernel
theorem certified : Valid pattern table bank :=
  ⟨by decide +kernel, by decide +kernel, List.all_eq_true.mp checked⟩
theorem separate : bank.Pairwise Distinct := by decide +kernel
""")
    for i, (u, v, a, b, dx, m, r) in enumerate(edges):
        lines.append(
            f"theorem r{i} : Rule bank {u} {v} 0 0 false {len(r)} {tag(r)} :=\n  rule sw{i} (List.getElem_mem (l:=bank) (n:={i}) (by decide))"
        )

    def path(ids, rest="done"):
        for i in reversed(ids):
            rest = f"(onePath (lift r{i} 0 (by decide) {rest}))"
        return rest

    def select(i, j, s, t):
        if tag(edges[i][-1]) > tag(edges[j][-1]):
            return select(j, i, t, s)
        return f"forget (insert (lift r{i} 0 (by decide) {s}) (single (lift r{j} 0 (by decide) {t})) (by decide))"

    lines.append(f"""
theorem tail : Paths bank 11 0 172 1 ∧ Paths bank 31 0 172 1 :=
  ⟨{path(range(18, 32))},
   {path([45, 46, *range(20, 32)])}⟩

theorem middle (n : Nat) :
    (Paths bank 10 0 (194+40*n) (2*2^n) ∧ Paths bank 30 0 (194+40*n) (2*2^n)) ∧
    (Paths bank 8 0 (199+40*n) (2*2^n) ∧ Paths bank 28 0 (199+40*n) (2*2^n)) := by
  induction n with
  | zero =>
    rw [show 2*2^(0:Nat)=(1:Nat)+1 by decide]
    exact ⟨⟨{select(15, 17, "tail.1", "tail.2")},
      {select(42, 44, "tail.1", "tail.2")}⟩,
      ⟨{select(10, 12, "tail.1", "tail.2")},
      {select(37, 39, "tail.1", "tail.2")}⟩⟩
  | succ n ih =>
    have a := {path([13], "ih.1.1")}
    have b := {path([40], "ih.1.2")}
    rw [show 194+40*(n+1)=20+(20+(194+40*n)) by omega,
      show 199+40*(n+1)=25+(20+(194+40*n)) by omega,
      show 2*2^(n+1)=2*2^n+2*2^n by rw [Nat.pow_succ];omega]
    exact ⟨⟨{select(14, 16, "a", "b")},
      {select(41, 43, "a", "b")}⟩,
      ⟨{select(9, 11, "a", "b")},
      {select(36, 38, "a", "b")}⟩⟩

theorem core (n : Nat) : Paths bank 4 0 (287+40*n) (8*2^n) := by
  have a := {path([8], "(middle n).2.1")}
  have b := {path([35], "(middle n).2.2")}
  have c := {select(6, 7, "a", "b")}
  have d := {select(33, 34, "a", "b")}
  have x := {path([5], "c")}
  have y := {path([32], "d")}
  rw [show 287+40*n=16+(21+(23+(28+(199+40*n)))) by omega,
      show 8*2^n=2*2^n+2*2^n+(2*2^n+2*2^n) by omega]
  exact {select(3, 4, "x", "y")}

theorem two_series {{m : Nat}} {{f : Policy}} (hm : 0<m) (ext : pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) (n : Nat) :
    Many f m (332+40*n) (8*2^n) ∧ Many f m (380+40*n) (8*2^n) := by
  have a := multiplicity hm ext periodic certified {path([0, 1, 2], "(core n)")}
  have b := multiplicity hm ext periodic certified {path([0, 47, 48, 49, 50, 51, 52], "(core n)")}
  constructor
  · rw [show 3+(9+(17+(16+(287+40*n))))=332+40*n by omega] at a
    exact a
  · rw [show 3+(9+(15+(18+(12+(6+(14+(16+(287+40*n))))))))=380+40*n by omega] at b
    exact b

def word13 : Policy := fun i => pattern.opening (i%13)
theorem fits : pattern.Supports word13 := by
  constructor
  · have q : ∀ i : Fin 9, word13 i.val=opening i.val := by decide +kernel
    exact fun i h => q ⟨i,h⟩
  · have q : ∀ i : Fin 15, word13 i.val=pattern.opening i.val := by decide +kernel
    exact fun i h => q ⟨i,h⟩

theorem thirteen (n : Nat) :
    Many word13 13 (332+40*n) (8*2^n) ∧ Many word13 13 (380+40*n) (8*2^n) :=
  two_series (by decide) fits (by intro i; simp [word13]) n

end Diagonal.Choice.Detour.Network.Forty
#print axioms Diagonal.Choice.Detour.Network.Forty.two_series
#print axioms Diagonal.Choice.Detour.Network.Forty.thirteen
""")
    output("Forty", "\n".join(lines))


if __name__ == "__main__":
    generate_switch()
