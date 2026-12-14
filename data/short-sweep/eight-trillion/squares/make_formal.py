"""Emit explicit packed checkpoints. Kernel verification never assumes generator correctness."""

from pathlib import Path
from replay import replay, VECTORS
from certify import Block
import sys


def emit(m, name, target, mask=False, shared=None):
    lines = []
    emit = lines.append
    l, r, b, u = m.C
    jl, jr, jb, ju = m.J
    a, c, e, f = m.cuts

    def pack(field):
        y = 0
        for (i, j), n in field.items():
            if jl <= i <= jr and jb <= j <= ju:
                continue
            if mask and (i, j) not in m.sites:
                continue
            assert n < 8 and l <= i <= r and b <= j <= u
            y += n << (3 * ((j - b) * (r - l + 1) + i - l))
        return hex(y)

    maskClause = "fun _ => true"
    if mask:
        bits = sum(1 << ((j - b) * (r - l + 1) + i - l) for i, j in m.sites)
        maskClause = f"fun z => decide (({hex(bits)} / 2^frame.slot z)%2 = 1)"
    emit(f"""import Rows
/-!
A finite witness for a family of prepared square walks. The packed checkpoint
values, all individual moves and all required future images are checked by
the kernel. No blank-start entrance is assumed or asserted here.
-/
namespace StripMotion.{name}
open StripGeometry
set_option maxRecDepth 32768
set_option maxHeartbeats 24000000

def layout : Plan where
  step := 2
  pos := by decide
  left := {jl}
  right := {jr}
  low := {jb}
  high := {ju}
  across := fun y => if y>{ju} then {a} else {c}
  along := fun x => if x>{jr} then {e} else {f}
  across_inner := by intro y; split <;> decide
  along_inner := by intro x; split <;> decide
  north := by intros; split <;> (try split) <;> omega
  south := by intros; split <;> (try split) <;> omega
  east := by intros; split <;> (try split) <;> omega
  west := by intros; split <;> (try split) <;> omega

def frame : Panel := ⟨{l},{b},{r - l + 1},{u - b + 1}⟩

def band : Band where
  plan := layout
  frame := frame
  margin := {jl - l}
  positive := by decide
  mask := {maskClause}
  v := fun n => decide (n={m.f // 2 - 1})
  high := {m.f}
  low := by decide

def Compatible (w : Word) := ∀ i,i≤band.high → w.cyclic i=band.v i""")
    code = m.start.copy()
    vertex = "NW"
    sections = []
    durations = []
    for idx, (i, j, side) in enumerate(m.parts + [(m.D, m.D, -1)]):
        x, y, d, _ = m.trace[i]
        dx, dy = VECTORS[d]
        emit(f"\ndef s{idx} : Packed := ⟨⟨({x},{y}),({dx},{dy})⟩,\n  {pack(code)}⟩")
        if i == m.D:
            break
        if side == -1:
            section = ".fixed " + vertex
        else:
            section = [
                ".horizontal true true",
                ".horizontal false false",
                ".vertical true false",
                ".vertical false true",
            ][side]
            vertex = ["⟨true,true⟩", "⟨false,false⟩", "SE", "NW"][side]
        sections.append(section)
        if side == -1:
            durations.append(str(j - i))
        elif side < 2:
            durations.append(f"(a+1)*{j - i}")
        else:
            durations.append(f"(b+1)*{j - i}")
        for z in range(i, j):
            t = m.trace[z][:2]
            code[t] = code.get(t, 0) + 1
    assert len(sections) == 17
    for i, sec in enumerate(sections):
        n = m.parts[i][1] - m.parts[i][0]
        emit(f"""\ntheorem seg{i} : band.segment ({sec}) s{i} s{i + 1} {n} = true := by
  decide +kernel""")
    refs = []
    for i in range(0, u - b + 1, 4):
        j = min(u - b + 1, i + 4)
        emit(
            f"theorem row{i} : band.rowTest s0 s17 {i} {j} = true := by decide +kernel"
        )
        refs.append(f"(band.verifyRows s0 s17 {i} {j} row{i})")
    ref = refs.pop()
    while refs:
        ref = "(Band.Rows.append " + refs.pop() + " " + ref + ")"
    emit(
        "theorem closed : band.closes s0 s17 = true :=\n  band.allRows s0 s17 "
        + ref
        + "\n"
    )
    for label, left, right, s, t in [
        ("early", 0, 4, "NW", "SE"),
        ("late", 4, 17, "SE", "NW"),
    ]:
        dur = " + ".join(durations[left:right])
        emit(f"""def {label} : Duration := fun a b => {dur}
theorem {label}_verified {{w : Word}} (h : Compatible w) :
    Checked layout band.P (raw w.cyclic) {s} (Packed.inflate frame s{left})
      {t} (Packed.inflate frame s{right}) {label} := by""")
        expr = f"(band.checked h seg{left})"
        for i in range(left + 1, right):
            expr = f"(Checked.seq {expr} (band.checked h seg{i}))"
        emit("  exact " + expr + "\n")
    emit(f"""def witness {{w : Word}} (h : Compatible w) : Certificate layout (raw w.cyclic) where
  P := band.P
  margin := band.margin
  nonnegative := band.positive
  outside := fun _ hz => (band.bounded hz).2.1
  inside := fun _ hz => (band.bounded hz).2.2
  blank := 0
  entrance := Packed.inflate frame s0
  exit := Packed.inflate frame s17
  corner := NW
  duration := fun a b => early a b + late a b
  positive := by decide
  checked := Checked.seq (early_verified h) (late_verified h)
  pose := by decide +kernel
  closure := fun _ hz _ e => (band.passed closed hz e).1
  compare := fun _ hz _ e => (band.passed closed hz e).2

def opposite {{w : Word}} (h : Compatible w) : (witness h).Opposite where
  northwest := rfl
  midway := Packed.inflate frame s4
  front := early
  back := late
  first := early_verified h
  second := late_verified h
  total := rfl

theorem duration (a b : Nat) : early a b + late a b={m.D}+{16 * m.f}*(a+b) := by
  unfold early late
  omega

theorem family (w : Word) (h : Compatible w) :
    ∃ seeds : Nat → State Nat,
      (∀ i,Certificate.Opposite.FiniteSeed 0 (seeds i).tape) ∧
      (∀ i z,(seeds i).tape z < w.length) ∧
      (∀ i,(seeds i).head.dir=(0,1)) ∧
      ∀ i j,i<j → ¬ Similar (fun t => (run w.physical (seeds i) t).head.loc)
                           (fun t => (run w.physical (seeds j) t).head.loc) :=
  w.transport_family (witness h) rfl (opposite h)

end StripMotion.{name}
#print axioms StripMotion.{name}.family
""")
    result = "\n".join(lines)
    if shared is not None:
        result = (
            result[: result.index("def layout")]
            + "def layout : Plan := StripGeometry."
            + shared
            + "\n\n"
            + result[result.index("def frame") :]
        )
    Path(target).write_text(result)


def generate(target, primary):
    from certify import cyclic

    target = Path(target)
    target.mkdir(exist_ok=True)
    for w, h, pad, cuts, name, shared in [
        ("LRLLLRRLRLL", 8, 3, (1, -2, 0, -1), "Small", None),
        (cyclic(14, 3), 10, 4, (1, -5, 0, -2), "East", None),
        (cyclic(12, 2), 44, 4, (-1, -39, -2, 0), "Twelve", "twelve"),
    ]:
        grid, events = replay(w, h)
        m = Block(w, grid, events[-1], pad)
        assert m.verify(cuts)
        emit(m, name, target / (name + ".lean"), name != "Small", shared)
    emit(primary, "Sixteen", target / "Sixteen.lean", True, "sixteen")


if __name__ == "__main__":
    from certify import load, cyclic

    m = load(cyclic(16, 2), sys.argv[2], 4)
    assert m.verify((-1, -6, -1, 19))
    generate(sys.argv[1], m)
