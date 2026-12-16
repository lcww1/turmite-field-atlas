"""A second application of the four-lane argument with a longer opening."""

from stretch import *
from forty import pins, upper
from generate import layer, ports
from four_generate import plain
import sys


def checkfile(name, s):
    p = ROOT / "longlean" / name
    if "--check" in sys.argv:
        assert p.read_text() == s
    else:
        p.write_text(s)


def generate():
    src = ROOT / "fourlean"
    for p in src.glob("F*.lean"):
        s = p.read_text()
        if p.stem == "FRows":
            s = (
                s.replace(" || i==14 || i==15", " || i==15 || i==16")
                .replace(" 16, f", " 17, f")
                .replace("≤ 16", "≤ 17")
            )
        if p.stem == "FData":
            raw = OBS[2236][-1]
            lines = [s.split("def startRows1")[0].rstrip()]

            def blocks(name, rows, start=0):
                names = ["floorRow"] if start else []
                for i, r in enumerate(plain(rows), start):
                    label = name + str(i)
                    names.append(label)
                    lines.append(f"def {label} : Layer := {layer(r, i)}")
                lines.append(f"def {name} : List Layer := [{', '.join(names)}]")

            blocks("startRows", raw[1:14], 1)
            blocks("closeRows", raw[24:])
            for i, j in product(range(2), repeat=2):
                blocks(f"body{i}{j}", shifted(2236, i, j))
            for k, j in enumerate([23, 13]):
                lines.append(
                    f"def port{k} : List Request := {ports(pins(upper(raw[j])))}"
                )
            lines.append("def gate (i" + s.split("def gate (i")[1])
            s = "\n\n".join(lines).replace(
                "root (gate false) 364 10", "root (gate true) 484 14"
            )
            s = s.replace("(gate true) [] 660 19", "(gate false) [] 1352 33")
            s = s.replace(
                "Literal rows of the drift-four switch.",
                "A separated and doubled switch with a longer opening.",
            )
        if p.stem == "FProof":
            s = (
                s.split("def word16")[0]
                .replace("364-move", "484-move")
                .replace("660-move", "1352-move")
            )
            s = s.replace("first gate", "gate one").replace("second gate", "gate zero")
            s = s.replace("(gate true) 660", "(gate false) 1352").replace(
                "stage i true", "stage i false"
            )
            s = (
                s.replace("part2 i true", "part2 i false")
                .replace("740", "1432")
                .replace("1104", "1916")
            )
            s = (
                s.replace("sequence n false", "sequence n true")
                .replace("recover n false", "recover n true")
                .replace("middle ext n false", "middle ext n true")
            )
            s = s.replace("(12:Int)", "(16:Int)").replace(
                "((10:Nat):Int)", "((14:Nat):Int)"
            )
            s += """
def word17 : Policy := fun i => opening (i%17)
theorem fits17 : Extends word17 := by
  intro i h
  simp [word17,Nat.mod_eq_of_lt h]

theorem seventeen (n : Nat) : Many word17 17 (1916+80*n) (2^n) :=
  four_lanes (by decide) fits17 (by intro i; simp [word17]) n

def word20 : Policy := fun i => opening (i%20) || i%20==17 || i%20==19
theorem fits20 : Extends word20 := by
  intro i h
  have e : ∀ k : Fin 17, word20 k.val=opening k.val := by decide +kernel
  exact e ⟨i,h⟩

theorem twenty : Many word20 20 2236 16 :=
  four_lanes (by decide) fits20 (by intro i; simp [word20]) 4

end SweepFour
#print axioms SweepFour.four_lanes
#print axioms SweepFour.seventeen
#print axioms SweepFour.twenty
"""
        checkfile(
            "G" + p.name[1:],
            s.replace("SweepFour", "SweepLong").replace("import F", "import G"),
        )
    for name in ("check.sh", "lean-toolchain"):
        s = (src / name).read_text()
        if name == "check.sh":
            s = s.replace("modules=(F", "modules=(G").replace(" F", " G")
        checkfile(name, s)


if __name__ == "__main__":
    generate()
