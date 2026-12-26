import Memory

/- Two sufficient certificates for retaining a pose at least as far
   inward as the previous closest one. Neither certificate requires
   tracing the new circuit. -/
namespace AccessRadius
open West Flow Paint Memory
variable {original a b c : Board} {z p : Pose} {n : Nat}

def prefixIntact (original c : Board) (z : Pose) (n : Nat) :=
  ∀ j, j < n → (left (val c (follow original z j)) ↔ left (val original (follow original z j)))

theorem preserve (sameTurns : prefixIntact original c z n) :
    follow c z n = follow original z n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [follow,follow,ih (fun j hj => sameTurns j (by omega))]
    exact Paint.keep _ (sameTurns n (by omega))

/-- Compare to any chosen pose on the old circuit. In particular choose
    the first pose of minimum radius. A last cut within that radius, or
    retention of all earlier turns, rules out outward movement. -/
theorem twoTests (ok : legal z) (st : Move a p b)
    (before : linkedHome a z) (after : ¬linkedHome b z) (wait : Apart z b c)
    (w : radius p ≤ radius (follow original z n) ∨ prefixIntact original c z n) :
    ∃ j, radius (follow c z j) ≤ radius (follow original z n) := by
  rcases w with near|intact
  · obtain ⟨j,_,eq⟩ := retained ok st before after wait
    exact ⟨j,eq ▸ near⟩
  · exact ⟨n,by rw [preserve intact]; exact Int.le_refl _⟩

#print axioms preserve
#print axioms twoTests
end AccessRadius
