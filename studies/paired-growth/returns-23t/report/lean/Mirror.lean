import Std
namespace Mirror
variable {α : Type} {p : Nat → α} {rev : α → α} {m : Nat}

/-- A simple reflected excursion has length 2*m. Index zero is its initial
    incoming edge. The repeated endpoint is at index 2*m. -/
structure Loop (p : Nat → α) (rev : α → α) (m : Nat) : Prop where
  length : 0 < m
  closes : p (2*m) = p 0
  reflects : ∀ i ≤ 2*m, rev (p i) = p (2*m-i)
  simple : ∀ i < 2*m, ∀ j < 2*m, p i = p j → i = j

theorem fixed (walk : Loop p rev m) (i : Nat) (pos : 0 < i)
    (inner : i < 2*m) (edge : rev (p i) = p i) : i = m := by
  have same := (walk.reflects i (by omega)).symm.trans edge
  have eq := walk.simple _ (by omega : 2*m-i < 2*m) _ inner same
  omega

/-- Write north for a vertex at y ≥ 0. A change of half between
    consecutive vertices means the incoming edge is reflection-fixed. -/
structure Halves (p : Nat → α) (rev : α → α) (m : Nat) (north : α → Prop)
    : Prop extends Loop p rev m where
  start : north (p 0)
  changes : ∀ i, i+1 < 2*m → rev (p (i+1)) ≠ p (i+1) →
    (north (p i) ↔ north (p (i+1)))

variable {north inside : α → Prop}

theorem firstHalf (walk : Halves p rev m north) {i : Nat} (hi : i < m) :
    north (p i) := by
  induction i with
  | zero => exact walk.start
  | succ i ih =>
    have neq : rev (p (i+1)) ≠ p (i+1) :=
      fun e => (by have := fixed walk.toLoop (i+1) (by omega) (by omega) e; omega)
    exact (walk.changes i (by omega) neq).mp (ih (by omega))

/-- The only return from south to north is the repeated home edge. -/
theorem northward (walk : Halves p rev m north) {i : Nat}
    (hi : i+1 ≤ 2*m) (south : ¬ north (p i)) (next : north (p (i+1))) :
    p (i+1) = p 0 := by
  by_cases last : i+1 = 2*m
  · rw [last,walk.closes]
  have far : i ≥ m := Nat.le_of_not_gt (fun h => south (firstHalf walk h))
  have ne : rev (p (i+1)) ≠ p (i+1) := by
    intro e
    have := fixed walk.toLoop (i+1) (by omega) (by omega) e
    omega
  exact False.elim (south ((walk.changes i (by omega) ne).mpr next))

/-- Applied to offsets 10 and 11 from the lower leader. The latter
    would be a northbound crossing away from home. -/
theorem blockedLower (walk : Halves p rev m north) {start : Nat}
    (within : start+11 ≤ 2*m) (south : ¬ north (p (start+10)))
    (next : north (p (start+11))) (away : p (start+11) ≠ p 0) : False :=
  away (northward walk within south next)

/-- For a reflection-invariant region the first exit is in the first half. -/
theorem firstExit (walk : Halves p rev m north)
    (symm : ∀ z, inside z ↔ inside (rev z)) {i : Nat}
    (hi : i+1 ≤ 2*m) (prior : ∀ j ≤ i, inside (p j)) (out : ¬ inside (p (i+1))) :
    i < m ∧ north (p i) := by
  have before : i < m := by
    apply Nat.lt_of_not_ge
    intro after
    have other := prior (2*m-(i+1)) (by omega)
    rw [← walk.reflects (i+1) hi] at other
    exact out ((symm _).mpr other)
  exact ⟨before,firstHalf walk before⟩
#print axioms northward
#print axioms blockedLower
#print axioms firstExit
end Mirror
