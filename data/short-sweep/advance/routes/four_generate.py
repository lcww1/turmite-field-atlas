"""Translate rigid departure blocks into four-lane proof data."""

from four import *
from generate import pin, layer, ports
from forty import pins, upper
import sys


def plain(rows):
    return [[(x, h, g, False) for x, h, g in row] for row in rows]


def generate():
    lines = [
        """import FSigns
/-! Literal rows of the drift-four switch. -/
namespace SweepFour
set_option maxRecDepth 65536
set_option maxHeartbeats 30000000
"""
    ]
    start = ".halt " + pin((0, -4, 2, False))
    for x, h, g in reversed(ground):
        start = ".more " + pin((0, x, h, False)) + " false (" + start + ")"
    lines.append(f"def floorRow : Layer := [{start}]")

    def packets(name, data, begin=0):
        names = []
        if begin:
            names.append("floorRow")
        for j, r in enumerate(plain(data), begin):
            label = f"{name}{j}"
            names.append(label)
            lines.append(f"def {label} : Layer := {layer(r, j)}")
        lines.append(f"def {name} : List Layer := [{', '.join(names)}]")

    packets("startRows", raw[1:10], 1)
    packets("closeRows", raw[24:])
    for i, j in product(range(2), repeat=2):
        packets(f"body{i}{j}", pair(i, j))
    for k, j in enumerate([9, 11]):
        lines.append(f"def port{k} : List Request := {ports(pins(upper(raw[j])))}")
    lines.append("""def gate (i : Bool) := if i then port1 else port0
def stage (i j : Bool) :=
  if i then (if j then body11 else body10)
  else (if j then body01 else body00)
def root : List Request := [(⟨origin,false⟩, ⟨endpoint,false⟩)]

def OK (ls : List Layer) (u v : List Request) (c l : Nat) :=
  inspect ls 0 u (Frame.adjustPorts ⟨l,0,0⟩ v)=true ∧ cost ls=c ∧ ls.length=l
instance (ls : List Layer) (u v : List Request) (c l : Nat) : Decidable (OK ls u v c l) := by
  unfold OK; infer_instance

theorem part1 : OK startRows root (gate false) 364 10 := by decide +kernel
theorem part2 : ∀ i j, OK (stage i j) (gate i) (gate j) 80 2 := by decide +kernel
theorem part3 : OK closeRows (gate true) [] 660 19 := by decide +kernel
theorem separate : ∀ i j k, code (stage i j) = code (stage i k) → j=k := by decide +kernel

theorem marker_length : (symbol closeRows0).length=47 := by decide +kernel
theorem atFloor : symbol floorRow = [(0,false),(0,false),(1,false),(-2,false),(-2,false),(-1,false)] :=
  by decide +kernel

end SweepFour
""")
    txt = "\n\n".join(lines)
    p = ROOT / "fourlean/FData.lean"
    if "--check" in sys.argv:
        assert txt == p.read_text()
    else:
        p.write_text(txt)


if __name__ == "__main__":
    generate()
