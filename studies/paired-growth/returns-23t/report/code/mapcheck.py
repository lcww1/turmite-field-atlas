"""Regenerate the bit-packed map from the frozen starting ledger."""

from guards import *


def render():
    d = digitfield(cuts(R, seed("../reference/twenty-one-trillion"))[1])
    st = build(d, True)
    guard = st["guard"]
    region = st["allowed"]
    need(len(guard) == 820 and len(region) == 8532, "masks")

    def line(y):
        value = 0
        for x in range(-44, 49):
            lo = sum(1 << h for h in range(4) if (x, y, h) in guard)
            hi = sum(16 << h for h in range(4) if (x, y, h) in region)
            w = lo + hi + (256 * d[ix((x, y))] if lo else 0)
            value += w << (12 * (x + 44))
        return value

    def row(i, j):
        if i + 1 == j:
            return str(line(i - 50))
        m = (i + j) // 2
        return f"(if n<{m} then {row(i, m)} else {row(m, j)})"

    text = (
        """import MapCheck
/- Generated from the home four moves before 21 trillion. The walk to this ledger is a
   separate computation. Only guarded digits must match the table. -/
namespace Saved21
open MapCheck West Paint Nested Passage
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
def field (n : Nat) : Nat :=
  """
        + row(0, 100)
        + "\n"
    )
    return text


if __name__ == "__main__":
    p = Path("report/lean/Saved21.lean")
    text = render()
    if "--sample" in sys.argv:
        text += "example : line field 51 := by decide +kernel\nend Saved21\n"
        Path("work/Sample.lean").write_text(text)
    else:
        text += """private theorem next {n : Nat} (p : ∀ j<n, line field j) (r : line field n) :
    ∀ j<n+1, line field j := by
  intro j small
  by_cases eq : j=n
  · exact eq.symm ▸ r
  exact p j (by omega)
private theorem rows0 : ∀ j<0, line field j := by intro j h;omega
"""
        for i in range(100):
            text += f"""private theorem row{i} : line field {i} := by decide +kernel
private theorem rows{i + 1} : ∀ j<{i + 1}, line field j := next rows{i} row{i}
"""
        text += """theorem verified : Verified field :=
  ⟨rows100,by decide +kernel,by decide +kernel⟩
theorem separated {a : Board} (r : Reach a H) (fit : fits field a)
    {n : Nat} (f : first a (guard field) n) :
    ∃ i m, i<m ∧ m<n ∧ (atMove a i).2=(atMove a n).2 ∧ (atMove a m).2=H :=
  distinctTrips verified fit r f
theorem initialDigit {a : Board} (r : Reach a H) (fit : fits field a)
    {n : Nat} (f : first a (guard field) n) :
    5≤val a (atMove a n).2 ∧ val a (atMove a n).2<10 :=
  bounded verified fit (candidateAt r (closed verified fit) (mirrored verified)
    (upperCheck verified) f)
#print axioms verified
#print axioms separated
#print axioms initialDigit
end Saved21
"""
        if "--generate" in sys.argv:
            p.write_text(text)
        else:
            need(p.read_text() == text, "map changed")
