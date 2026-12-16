import Transport

/-!
The clean horizontal cuts differ by one or two lattice units between
successive columns. Periodicity at these movable seams is only required
at the six row boundaries. Its verification uses the finite reference boards.
-/
namespace StripMotion.Triangle
open StripGeometry

set_option maxHeartbeats 4000000

structure Periodic (s : State Nat) : Prop where
  V : ∀ z : Cell, 220≤z.1 → -72≤z.2 → z.2< -70 → s.tape (z.1,z.2+12)=s.tape z
  T : ∀ z : Cell, usable z → z.1<220 → z.2= -2 → s.tape (z.1+2,z.2+6)=s.tape z
  D : ∀ z : Cell, usable z → z.1<220 → -126≤z.2 → z.2< -124 →
      s.tape (z.1-2,z.2+6)=s.tape z

variable {a b : Cut} {s u : State Nat} {n : Nat} {z : Cell}

private theorem smallx (hz : usable z) (hx : z.1<220) (lo : -126≤z.2) (hi : z.2≤4)
    (out : z.2≤ -119 ∨ -2≤z.2) : 150≤z.1 ∧ z.1<200 := by
  unfold usable slope at hz
  split at hz <;> omega

theorem recut (period : Periodic s) (h : Matches a n s u) : Matches b n s u := by
  have ap:=a.sv;have at':=a.su;have ad:=a.sd
  have bp:=b.sv;have bt:=b.su;have bd:=b.sd
  refine ⟨?_,h.2⟩
  intro z hz p hp
  cases hp with
  | low k =>
    apply h.1 z hz
    by_cases hn : Part.low.has a z
    · exact .low hn
    unfold Part.has at k hn
    rcases k with k|k
    · exact (Lands.vert (z:=z) (c:=a) (by unfold Part.has;omega) 0 (Nat.zero_le n)).change
        rfl (by simp)
    · exact (Lands.dn (z:=z) (c:=a) (by unfold Part.has;omega) n (Nat.le_refl _)).change
        (by simp only;omega) rfl
  | high k =>
    apply h.1 z hz
    by_cases hn : Part.high.has a z
    · exact .high hn
    unfold Part.has at k hn
    rcases k with k|k
    · exact (Lands.vert (z:=z) (c:=a) (by unfold Part.has;omega) n (Nat.le_refl _)).change
        rfl (by simp only;omega)
    · exact (Lands.up (z:=z) (c:=a) (by unfold Part.has;omega) n (Nat.le_refl _)).change
        (by simp only;omega) rfl
  | inner k =>
    apply h.1 z hz
    by_cases hn : Part.inner.has a z
    · exact .inner hn
    unfold Part.has at k hn
    by_cases hd : z.2<a.d+6
    · exact (Lands.dn (z:=z) (c:=a) (by unfold Part.has;omega) 0 (Nat.zero_le n)).change
        (by simp) (by simp)
    · exact (Lands.up (z:=z) (c:=a) (by unfold Part.has;omega) 0 (Nat.zero_le n)).change
        (by simp) (by simp)
  | vert k i hi =>
    unfold Part.has at k
    by_cases lo : z.2<a.v
    · by_cases j : i=0
      · subst i
        apply h.1 z hz
        exact (Lands.low (n:=n) (z:=z) (c:=a) (by unfold Part.has;omega)).change rfl (by simp)
      rw [←period.V z k.1 (by omega) (by omega)]
      apply h.1 (z.1,z.2+12) (Or.inl k.1)
      exact (Lands.vert (z:=(z.1,z.2+12)) (c:=a) (by simp only [Part.has];omega) (i-1)
        (by omega : i-1≤n)).change rfl (by simp only;omega)
    by_cases high : a.v+12≤z.2
    · by_cases j : i=n
      · subst i
        apply h.1 z hz
        exact (Lands.high (n:=n) (z:=z) (c:=a) (by unfold Part.has;omega)).change rfl (by simp only;omega)
      have r:=period.V (z.1,z.2-12) k.1 (by simp only;omega) (by simp only;omega)
      simp only [Int.sub_add_cancel] at r
      rw [r]
      apply h.1 (z.1,z.2-12) (Or.inl k.1)
      exact (Lands.vert (z:=(z.1,z.2-12)) (c:=a) (by simp only [Part.has];omega) (i+1)
        (by omega : i+1≤n)).change rfl (by simp only;omega)
    exact h.1 z hz _ (.vert (by unfold Part.has;omega) i hi)
  | up k i hi =>
    unfold Part.has at k
    have x:=smallx hz k.1 (by omega) (by omega) (by omega)
    by_cases lo : z.2<a.u
    · by_cases j : i=0
      · subst i
        apply h.1 z hz
        exact (Lands.inner (n:=n) (z:=z) (c:=a) (by unfold Part.has;omega)).change (by simp) (by simp)
      rw [←period.T z hz k.1 (by omega)]
      have good : usable (z.1+2,z.2+6) := by
        simp only [usable,slope] at hz ⊢
        split at hz <;> split <;> omega
      apply h.1 _ good
      exact (Lands.up (c:=a) (z:=(z.1+2,z.2+6)) (by simp only [Part.has];omega) (i-1)
        (by omega : i-1≤n)).change (by simp only;omega) (by simp only;omega)
    by_cases high : a.u+6≤z.2
    · by_cases j : i=n
      · subst i
        apply h.1 z hz
        exact (Lands.high (n:=n) (c:=a) (z:=z) (by unfold Part.has;omega)).change (by simp only;omega) rfl
      have good : usable (z.1-2,z.2-6) := by
        simp only [usable,slope] at hz ⊢
        split at hz <;> split <;> omega
      have r:=period.T (z.1-2,z.2-6) good (by simp only;omega) (by simp only;omega)
      simp only [Int.sub_add_cancel] at r
      rw [r]
      apply h.1 _ good
      exact (Lands.up (c:=a) (z:=(z.1-2,z.2-6)) (by simp only [Part.has];omega) (i+1)
        (by omega : i+1≤n)).change (by simp only;omega) (by simp only;omega)
    exact h.1 z hz _ (.up (by unfold Part.has;omega) i hi)
  | dn k i hi =>
    unfold Part.has at k
    have x:=smallx hz k.1 (by omega) (by omega) (by omega)
    by_cases lo : z.2<a.d
    · by_cases j : i=n
      · subst i
        apply h.1 z hz
        exact (Lands.low (n:=n) (c:=a) (z:=z) (by unfold Part.has;omega)).change (by simp only;omega) rfl
      rw [←period.D z hz k.1 (by omega) (by omega)]
      have good : usable (z.1-2,z.2+6) := by
        simp only [usable,slope] at hz ⊢
        split at hz <;> split <;> omega
      apply h.1 _ good
      exact (Lands.dn (c:=a) (z:=(z.1-2,z.2+6)) (by simp only [Part.has];omega) (i+1)
        (by omega : i+1≤n)).change (by simp only;omega) (by simp only;omega)
    by_cases high : a.d+6≤z.2
    · by_cases j : i=0
      · subst i
        apply h.1 z hz
        exact (Lands.inner (n:=n) (z:=z) (c:=a) (by unfold Part.has;omega)).change (by simp) (by simp)
      have good : usable (z.1+2,z.2-6) := by
        simp only [usable,slope] at hz ⊢
        split at hz <;> split <;> omega
      have r:=period.D (z.1+2,z.2-6) good (by simp only;omega) (by simp only;omega) (by simp only;omega)
      simp only [Int.sub_add_cancel,Int.add_sub_cancel] at r
      rw [r]
      apply h.1 _ good
      exact (Lands.dn (c:=a) (z:=(z.1+2,z.2-6)) (by simp only [Part.has];omega) (i-1)
        (by omega : i-1≤n)).change (by simp only;omega) (by simp only;omega)
    exact h.1 z hz _ (.dn (by unfold Part.has;omega) i hi)
end StripMotion.Triangle
