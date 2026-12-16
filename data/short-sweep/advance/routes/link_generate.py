"""Generate the four re-entry templates, 32 base cases and coordinate proof data."""

from link import *
from generate import tag, layer, ports, boolean, array, output
import csv, sys


def names0():
    table, edges = reconnect()
    i = 0
    groups = [("Core", 157), ("Return", 29), ("Splice", 4)]
    names = [f"row{k}{i}" for k, n in groups for i in range(n)]
    assert len(edges) == len(names)
    return table, edges, names


def network():
    table, edges, names = names0()
    s = [
        """import Third

/-! Reconnect the 908 tail to state 31 instead of always terminating. -/
namespace Diagonal.Choice.Detour.Network.Joined
set_option maxRecDepth 8192
set_option maxHeartbeats 50000000
def table : Table"""
    ]
    for i in [907, 908, 909]:
        s.append(f"| {i} => {ports(table[i])}")
    s.append("| i => chart i")
    for k, (u, v, a, b, dx, m, r) in zip(names[-4:], edges[-4:]):
        s.append(f"def {k} : Edge := ⟨{u},{v},{a},{b},{dx},{boolean(m)},{layer(r)}⟩")
    s.append(f"""def bank : List Edge := {array(names)}
theorem checked : bank.all (Edge.test Third.pattern table)=true := by decide +kernel
theorem certified : Valid Third.pattern table bank :=
  ⟨by decide +kernel, by decide +kernel, List.all_eq_true.mp checked⟩
theorem separate : bank.Pairwise Distinct := by decide +kernel

theorem every_path {{m : Nat}} {{f : Policy}} (hm : 0<m) (ext : Third.pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) {{p n : Nat}} (pack : Paths bank 1 0 p n) :
    Many f m (3+p) n :=
  multiplicity hm ext periodic certified pack

theorem all_periods {{m : Nat}} {{f : Policy}} (hm : 0<m) (ext : Third.pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) (p : Nat) :
    Many f m (3+p) (tally bank p 1 0 p) :=
  count_all hm ext periodic certified separate p
""")
    for i, (name, (u, v, a, b, dx, m, row)) in enumerate(zip(names, edges)):
        s.append(
            f"theorem r{i} : Rule bank {u} {v} {a} {b} {boolean(m)} {len(row)} {tag(row)} :=\n  rule {name} (List.getElem_mem (l:=bank) (n:={i}) (by decide))"
        )
    s.append(
        "end Diagonal.Choice.Detour.Network.Joined\n#print axioms Diagonal.Choice.Detour.Network.Joined.all_periods\n"
    )
    output("Joined", "\n".join(s))


if __name__ == "__main__":
    from generate import counts

    network()
    counts("Joined", [])
