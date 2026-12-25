import Bridge
/- A complete detector. It suffices to keep the original detached route
   and test its cells at writes on the actual trip. -/
namespace Memory
open West Flow Paint Axis SwitchCut
variable {z p q : Pose} {a b c : Board}

theorem altered (st : Move a p b) (ok : legal q) (same0 : same q p) :
    F b q ≠ F a q ↔ val a p=0 ∨ val a p=4 := by
  have small : val a p < 10 := by
    cases st with
    | physical r tr more tail => exact smallDigits (Earlier.realAt r tr) _ _
  have eq : val b q = (val a p+1)%10 := by rw [atCell same0,(directed st).1,change]
  unfold F
  rw [eq,atCell (b:=a) same0]
  constructor
  · intro different
    by_cases yes : val a p=0 ∨ val a p=4
    · exact yes
    · exact False.elim (different (Paint.keep _ (by unfold left; omega)))
  · intro hit same1
    have eqh := congrArg (fun s : Pose => s.2.2) same1
    obtain ⟨x,y,h⟩ := q
    have lim : h<4 := ok.1
    rcases hit with e|e <;> rw [e] at eqh <;>
      rcases show h=0 ∨ h=1 ∨ h=2 ∨ h=3 by omega with rfl|rfl|rfl|rfl <;>
      simp [nextPose] at eqh

/-- The route just before the opening must contain the other legal heading
    at the written site. Conversely a switch there forces the connection. -/
theorem test (st : Move a p b) (ok : legal z) (old : ¬linkedHome a z) :
    linkedHome b z ↔ (val a p=0 ∨ val a p=4) ∧
      ∃ i, same (follow a z i) p ∧ follow a z i ≠ p := by
  have valid0 : ∀ i, legal (follow a z i) := by
    intro i
    induction i with
    | zero => exact ok
    | succ i ih => exact valid a _ ih
  constructor
  · intro yes
    have ex : ∃ i, F b (follow a z i) ≠ F a (follow a z i) := by
      apply Classical.byContradiction
      intro no
      have eq (i) : follow b z i = follow a z i := by
        induction i with
        | zero => rfl
        | succ i ih =>
          rw [follow,follow,ih]
          exact Classical.byContradiction fun h => no ⟨i,h⟩
      obtain ⟨i,h⟩ := reachable_iff.mp yes
      exact old (reachable_iff.mpr ⟨i,(eq i).symm.trans h⟩)
    obtain ⟨i,change0⟩ := ex
    have xy := localChange st change0
    refine ⟨(altered st (valid0 i) xy).mp change0,i,xy,?_⟩
    intro eq
    have f := forward a z i
    rw [eq] at f
    exact old (Survival.link f (directed st).2.2.1)
  · rintro ⟨hit,i,xy,_⟩
    apply Classical.byContradiction
    intro no
    have h := stable st ok old no
    have same1 := h (i+1)
    rw [follow,follow,←h i] at same1
    exact (altered st (valid0 i) xy).mpr hit same1.symm

theorem first (ok : legal z) (silent : Apart z a b) (st : Move b p c) :
    linkedHome c z ↔ (val b p=0 ∨ val b p=4) ∧
      ∃ i, same (follow a z i) p ∧ follow a z i ≠ p := by
  obtain ⟨old,eq⟩ := unchanged ok silent
  rw [test st ok old]
  simp only [eq]

#print axioms first
end Memory
