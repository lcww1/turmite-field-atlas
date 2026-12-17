/-! Arithmetic checks for the measured rows. The premises in these tables
do not themselves establish that the physical trajectory produced them. -/
namespace CheckCounts
structure Row where
  m : Nat
  a : Nat
  b : Nat
  s : Nat
  r : Nat
  d : Nat
  upper : Nat
  off : Nat
  orphans : Nat
  empty : Nat
  extra : Nat
  gate : Nat
  spill : Nat
  band : Nat
  tail : Int
  retained : Int
  center : Nat
  rho : Nat
  outward : Nat
  absTail : Nat
  neg : Nat
  east : Nat
  row : Nat
  totalWidth : Nat
  inward : Nat
  excess : Nat
  last : Nat

def test (w : Row) : Bool :=
  let u := w.m - w.s
  decide (
    w.a + w.m < w.b ∧ w.s ≤ w.m ∧ w.r%2=0 ∧
    w.upper + w.empty = w.r/2 + w.extra ∧
    w.upper = w.off + w.orphans ∧
    w.gate + w.d/2 = w.r/2 ∧ w.upper ≤ w.gate ∧
    w.center = 2*w.east + w.row ∧
    w.spill = w.inward + w.excess ∧ w.excess ≤ w.outward ∧
    2*((w.inward : Int) - w.outward) =
      w.center + (w.rho : Int) - w.last - w.tail - 2*w.retained ∧
    0 ≤ w.tail + 2*w.retained ∧ w.s ≤ 4*u ∧ 64*w.outward ≤ w.s ∧
    4*(w.center + w.rho + w.r) ≤ 7*u ∧
    w.r+w.center+w.rho+4*w.outward+w.absTail+2*w.neg ≤ 2*u ∧
    w.gate + w.spill ≤ u ∧
    w.totalWidth ≤ w.gate + w.spill + 2*w.band ∧
    w.gate + w.spill + 2*w.band ≤ 2*u ∧
    w.east+w.row+2*w.outward ≤ w.m)

theorem checked (xs : List Row) (h : xs.all test = true) :
    ∀ w ∈ xs, test w = true := List.all_eq_true.mp h
#print axioms checked
end CheckCounts

