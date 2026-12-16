import Std

/- This check uses the integer values extracted from each physical gap.
   Recomputing those values from the LLRR orbit is a separate operation. -/
namespace Joint
abbrev Row := Nat × Nat × Nat × Nat × Nat
-- (opening area, L, H, W, B)
def demand (l h : Nat) := 35 * (3*l*l + 4*h*h)
def check (r : Row) : Bool :=
  let (_,l,h,w,b) := r
  decide (demand l h ≤ 132*w ∨ (l=0 ∧ h≤10 ∧ 4*((demand l h + 131)/132) ≤ b))

def paid (r : Row) : Prop :=
  let (_,l,h,w,b) := r
  demand l h ≤ 132 * max w b

theorem valid {r : Row} (ok : check r = true) : paid r := by
  obtain ⟨a,l,h,w,b⟩ := r
  simp [check] at ok
  simp only [paid]
  omega

theorem rows_paid (xs : List Row) (ok : xs.all check = true) :
    ∀ x ∈ xs, paid x := by
  intro x hx
  exact valid (List.all_eq_true.mp ok x hx)

theorem sufficient (a l h w b s : Nat)
    (budget : paid (a,l,h,w,b)) (hw : w ≤ s) (hb : b ≤ s) :
    35 * (3*l*l + 4*h*h) ≤ 132*s := by
  change demand l h ≤ 132 * max w b at budget
  exact Nat.le_trans budget (Nat.mul_le_mul_left _ (by omega))

#print axioms valid
#print axioms rows_paid
#print axioms sufficient
end Joint
