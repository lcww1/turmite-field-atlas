"""Encode finite band totals only, without importing trajectory assumptions."""
import csv
import sys
from pathlib import Path
with Path(sys.argv[1]).open() as f:
    rows=list(csv.DictReader(f))
print("""/-! Arithmetic audit on the extracted doubling-band totals.
This file proves neither the origin of the rows nor a uniform bound. -/
namespace LLRR.Bands

structure Totals where
  n : Nat
  w : Nat
  p : Nat
  r : Nat
  x : Nat
  z : Nat
  neg : Nat
  fee : Nat
  eastDebt : Nat
  otherDebt : Nat

def checks (b : Totals) : Bool :=
  decide (b.w^2 ≤ 4*b.n ∧ 64*b.p^2 ≤ 9*b.n^3 ∧ 2*b.fee ≤ 3*b.n^2 ∧
          b.p = b.r+b.x+b.z ∧ b.neg = 0 ∧
          (2048 ≤ b.n → 2*b.x ≤ 3*b.r ∧ 2*b.z ≤ 3*b.r ∧ 256*b.r^2 ≤ b.n^3 ∧
            16*b.p^2 ≤ b.n^3 ∧ b.fee ≤ b.n^2 ∧
            b.eastDebt ≤ b.n ∧ b.otherDebt ≤ b.n))

def recorded : List Totals := [""")
for j,r in enumerate(rows):
    print("  ⟨"+", ".join(r[k] for k in ['lo','max_span','P','R','X','Z','neg','fee','east_debt','out_debt'])+"⟩"+("," if j<len(rows)-1 else "]"))
print("""
set_option maxRecDepth 8192 in
set_option maxHeartbeats 500000 in
theorem all_checks :
    recorded.map Totals.n = (List.range 17).map (fun i => 2^(i+7)) ∧
    recorded.all checks = true := by decide

#print axioms all_checks
end LLRR.Bands""")
