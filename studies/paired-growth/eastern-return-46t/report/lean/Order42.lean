import Labels42
/- The old upper paths go from the two upward crossings to the two
   downward crossings. Close each exit to its ORIGINAL input. A secondary
   exchange either splits one cycle or joins two cycles on this closure.
   The geometric and path decomposition hypotheses are explicit. -/
namespace Order42

inductive Counts : Nat → Nat → Prop where
  | initial : Counts 0 2
  | split {k c} : Counts k c → Counts (k+1) (c+1)
  | join {k c} : Counts k (c+2) → Counts (k+1) (c+1)

theorem parity {k c : Nat} (h : Counts k c) : c % 2 = k % 2 := by
  induction h with
  | initial => decide
  | split _ ih => omega
  | join _ ih => omega

/-- k upper secondary switches, p extra upper loops, s total switches and
    c intermediate circuits on the whole union. keep means that the upper
    path from H still exits at A. With the original pairing, closing the
    two paths gives two circuits plus p. With exchanged ends, one plus p. -/
theorem route (k p s c : Nat) (keep : Bool)
    (switches : s = 2+2*k) (circuits : c = 2+2*p)
    (h : Counts k (p + if keep then 2 else 1)) :
    (keep = true ↔ (k+p)%2 = 0) ∧
    (keep = true ↔ c%4 = s%4) ∧
    (keep = true ∧ c = 2 ↔ p = 0 ∧ k%2 = 0) ∧
    (keep = true ∧ c = 2 ↔ c = 2 ∧ s%4 = 2) := by
  have hp := parity h
  cases keep <;> simp at hp ⊢ <;> omega

/- A binary assignment to the upper paths is pinned to zero at both
    entrances. After tail exchanges a nonzero fixed labelling exists
    exactly when an additional component avoids both entrances. -/
open Labels42
theorem noFreeLoop {V : Type} (g : V → V) (h u : V) :
    (∀ F : V → Bool, Constant g F → F h = false → F u = false → ∀ v, F v = false)
       ↔ ∀ v, Linked g h v ∨ Linked g u v := by
  constructor
  · intro z v
    let F := fun x => outside g h x && outside g u x
    have f : Constant g F := by
      intro x
      simp only [F, indicator h x, indicator u x]
    have a : F h = false := by
      simp [F,show outside g h h = false from outside_iff.mpr (.refl h)]
    have b : F u = false := by
      simp [F,show outside g u u = false from outside_iff.mpr (.refl u)]
    have q := z F f a b v
    rw [← outside_iff, ← outside_iff]
    change (outside g h v && outside g u v) = false at q
    cases e : outside g h v <;> simp_all
  · intro cov F f a b v
    rcases cov v with p|p
    · exact (sameLabel p F f).symm.trans a
    · exact (sameLabel p F f).symm.trans b

-- Two upper exchanges. The first has both tails on the home path.
-- The other has one tail on each path. The homogeneous equations are
-- [0 t; t 1] * [x y] = 0 where t records strict betweenness.
def mixed (t x y : Bool) : Prop :=
  (t && y) = false ∧ ((t && x) != y) = false
theorem mixedTest (t : Bool) :
    (∀ x y, mixed t x y → x = false ∧ y = false) ↔ t = true := by
  cases t <;> simp only [mixed] <;> decide

-- With two internal exchanges, crossing of the endpoint pairs is the
-- off-diagonal bit. Both diagonal entries are zero.
def internal (t x y : Bool) : Prop :=
  (t && y) = false ∧ (t && x) = false
theorem internalTest (t : Bool) :
    (∀ x y, internal t x y → x = false ∧ y = false) ↔ t = true := by
  cases t <;> simp only [internal] <;> decide

-- Derive the mixed equations directly from the two prefix parity tests.
def before (a b : Nat) : Bool := decide (a < b)
def between (l r x : Nat) : Bool := decide (l < x ∧ x < r)

theorem betweenBit (l r x : Nat) (lr : l < r) (xl : x ≠ l) (xr : x ≠ r) :
    (before x l != before x r) = between l r x ∧
    (before l x != before r x) = between l r x := by
  unfold before between
  rcases Nat.lt_or_ge x l with h|h
  · simp [h,show x < r by omega,show ¬l < x by omega,show ¬r < x by omega]
  rcases Nat.lt_or_ge x r with e|e
  · simp [show l < x by omega,e,show ¬x < l by omega,show ¬r < x by omega]
  · simp [show l < x by omega,show r < x by omega,show ¬x < l by omega,show ¬x < r by omega]
end Order42

