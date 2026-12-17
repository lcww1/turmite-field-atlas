/-!
Kernel reduction of extracted long-gap rows. A record includes the opening
and closing clocks and the raw terminal counts. The initial accumulator of
a block is the last (area, cumulative charge) pair of the preceding block.
A failed test produces none, which persists through subsequent additions.
-/
namespace CheckCharge
structure Row where
  m : Nat
  a : Nat
  b : Nat
  width : Nat
  east : Nat
  row : Nat
  outward : Nat
  rowNet : Int
  variation : Nat
  rho : Nat
  finalRho : Nat

abbrev Acc := Option (Nat × Nat)

def advance : Acc → Row → Acc
  | none, _ => none
  | some (last,before), r =>
    let twice := 2*r.east + r.row + r.rowNet.natAbs + 2*r.outward
    let fee := r.width*(4*r.width + twice)
    let total := before + fee
    if last < r.m ∧ r.a + r.m < r.b ∧
       r.variation + r.finalRho = twice + r.rho ∧
       (twice > 2*r.m ↔ r.m=64) ∧
       (r.east+r.row+r.outward > r.m ↔ r.m=64 ∨ r.m=94) ∧
       r.width*twice ≤ 2*r.m*r.m ∧
       r.width*r.width ≤ 2*r.m ∧
       (r.b-r.a)*(r.b-r.a) ≤ 32*r.m*r.m*r.m ∧
       r.b-r.a ≤ fee ∧
       total ≤ 2*r.m*r.m
    then some (r.m,total) else none

def run (x : Acc) (rows : List Row) := rows.foldl advance x

theorem chain (xs ys : List Row) (a b c : Acc)
    (first : run a xs = b) (second : run b ys = c) :
    run a (xs ++ ys) = c := by
  unfold run at *
  rw [List.foldl_append,first,second]

theorem persistent_failure (rows : List Row) : run none rows = none := by
  induction rows with
  | nil => rfl
  | cons r rs ih => exact ih
#print axioms chain
#print axioms persistent_failure
end CheckCharge

