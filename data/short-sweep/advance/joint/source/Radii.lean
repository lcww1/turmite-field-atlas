import Std

/- At each radius r, (requests, sites) counts all overflow landing points
   and all eligible light departure sites at distances at least r.
   The underlying trajectory and the cumulative counts are external.
   This predicate is the condition at retreat 0 of the packing criterion. -/
namespace Radii
abbrev Counts := Nat × Nat

def fits (q : Nat) (xs : List Counts) : Prop :=
  ∀ x ∈ xs, q * x.1 ≤ x.2

def valid (q : Nat) (xs : List Counts) : Bool :=
  xs.all fun z => decide (q * z.1 ≤ z.2)

theorem optimal {q : Nat} {chunks : List (List Counts)}
    (a : chunks.all (valid q) = true) (b : chunks.all (valid (q+1)) = false) :
    ∀ k, fits k chunks.flatten ↔ k ≤ q := by
  intro k
  constructor
  · intro h
    apply Classical.byContradiction
    intro h'
    have hk : q+1 ≤ k := by omega
    have eq : chunks.all (valid (q+1)) = true := by
      apply List.all_eq_true.mpr
      intro ys hy
      apply List.all_eq_true.mpr
      intro x hx
      exact decide_eq_true (Nat.le_trans (Nat.mul_le_mul_right x.1 hk)
        (h x (List.mem_flatten.mpr ⟨ys,hy,hx⟩)))
    simp [eq] at b
  · intro hk x hx
    obtain ⟨ys, hy, hz⟩ := List.mem_flatten.mp hx
    have ht := List.all_eq_true.mp a ys hy
    unfold valid at ht
    exact Nat.le_trans (Nat.mul_le_mul_right x.1 hk)
      (of_decide_eq_true (List.all_eq_true.mp ht x hz))

#print axioms optimal
end Radii
