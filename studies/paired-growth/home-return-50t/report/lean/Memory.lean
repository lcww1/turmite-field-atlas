import SwitchCut

/- Liam Welsh, 24 December 2026. For RLLLLRRRRR at a step of a
   completing trip. A target is linked when its frozen forward walk
   reaches H. This is home-cycle membership on a finite cycle.
   No bound on the size of the board or on the wait is assumed. -/
namespace Memory
open West Flow Paint SwitchCut
open Survival (Path Reaches link)
variable {a b c : Board} {p z q u : Pose} {l xs ys : List Pose}

def linkedHome (b : Board) (z : Pose) := Reaches (F b) z H

/-- A physical departure with the remaining trip through the next home. -/
inductive Move : Board → Pose → Board → Prop where
  | physical {s : Board} {p : Pose} {a : Board} {l ys : List Pose}
      (r : Reach s H) (tr : Trip s a p l) (more : p ≠ H ∨ l = [])
      (tail : Tail (update a p) (F a p) ys) : Move a p (update a p)

theorem directed (st : Move a p b) :
    b = update a p ∧ legal p ∧ linkedHome a p ∧ linkedHome b (F a p) := by
  cases st with
  | @physical s p a l ys r tr more tail =>
    obtain ⟨i, labels⟩ := atHome r
    refine ⟨rfl,(track labels tr).current,?_,⟨ys,remaining r (.next tr more) tail⟩⟩
    by_cases here : p=H
    · exact ⟨[], by rw [here]; exact .nil _⟩
    · exact ⟨_,remaining r tr (.more here tail)⟩

/-- A point on the target route that changes successor must be reached
    through the departure site. -/
theorem localChange (st : Move a p b) (e : F b q ≠ F a q) : same q p := by
  have eq := (directed st).1
  rw [eq] at e
  by_cases h : same q p
  · exact h
  · exact False.elim (e (by unfold F; rw [away a h]))

/-- Before a switch the departing pose flows home. If the other incoming
    pose changes successor, that pose flows home afterwards. -/
theorem other (st : Move a p b) (ok : legal q) (ne : q ≠ p)
    (e : F b q ≠ F a q) : linkedHome b q := by
  have h := localChange st e
  obtain ⟨_,hp,_,⟨ys,ret⟩⟩ := directed st
  have flip : ¬ (left (val b q) ↔ left (val a p)) := by
    intro h0
    apply e
    unfold F
    have eq : val a q = val a p := atCell h
    rw [eq]
    exact Paint.keep q h0
  have eq : F b q = F a p := swap ok hp h ne flip
  refine ⟨q::ys,.step ?_⟩
  rw [eq]
  exact ret

def follow (a : Board) (z : Pose) : Nat → Pose
  | 0 => z
  | i+1 => F a (follow a z i)

theorem forward (a : Board) (z : Pose) (i : Nat) :
    Reaches (F a) z (follow a z i) := by
  induction i with
  | zero => exact ⟨[], .nil _⟩
  | succ i ih => exact link ih ⟨[_],.step (.nil _)⟩

theorem reachable_iff : Reaches (F a) z q ↔ ∃ i, follow a z i=q := by
  constructor
  · rintro ⟨xs, tr⟩
    have shift : ∀ i z, follow a (F a z) i = follow a z (i+1) := by
      intro i
      induction i with
      | zero => intro z; rfl
      | succ i ih => intro z; exact congrArg (F a) (ih z)
    induction tr with
    | nil => exact ⟨0,rfl⟩
    | @step v w _ _ ih =>
      obtain ⟨i,hi⟩ := ih
      exact ⟨i+1,(shift i v).symm.trans hi⟩
  · rintro ⟨i,rfl⟩
    exact forward a z i

/-- No access on either side of a physical step forces exact equality
    of the entire ordered frozen route, including repeated occurrences. -/
theorem stable (st : Move a p b) (ok : legal z)
    (old : ¬linkedHome a z) (new : ¬linkedHome b z) :
    ∀ i, follow a z i = follow b z i := by
  have valid0 : ∀ i, legal (follow a z i) := by
    intro i
    induction i with
    | zero => exact ok
    | succ i ih => exact valid a _ ih
  intro i
  induction i with
  | zero => rfl
  | succ i ih =>
    rw [follow,follow,← ih]
    by_cases e : F b (follow a z i) = F a (follow a z i)
    · exact e.symm
    · have ne : follow a z i ≠ p := by
        intro eq
        have reaches := forward a z i
        rw [eq] at reaches
        exact old (link reaches (directed st).2.2.1)
      have v := forward b z i
      rw [← ih] at v
      exact False.elim (new (link v (other st (valid0 i) ne e)))

/-- Some visit to the cutting site lies on the new disconnected route. -/
theorem cut (st : Move a p b) (before : linkedHome a z)
    (after : ¬linkedHome b z) : ∃ i, same (follow b z i) p := by
  by_cases hit : ∃ i, same (follow b z i) p
  · exact hit
  · have eq : ∀ i, follow a z i = follow b z i := by
      intro i
      induction i with
      | zero => rfl
      | succ i ih =>
        rw [follow,follow,ih]
        by_cases e : F b (follow b z i) = F a (follow b z i)
        · exact e.symm
        · exact False.elim (hit ⟨i,localChange st e⟩)
    obtain ⟨i,v⟩ := reachable_iff.mp before
    exact False.elim (after (reachable_iff.mpr ⟨i,(eq i).symm.trans v⟩))

/-- Consecutive physical writes with no connection to home. -/
inductive Apart (z : Pose) : Board → Board → Prop where
  | start {a : Board} (no : ¬linkedHome a z) : Apart z a a
  | next {a b c : Board} {p : Pose} (prior : Apart z a b) (st : Move b p c)
      (no : ¬linkedHome c z) : Apart z a c

theorem unchanged (ok : legal z) (wait : Apart z a b) :
    ¬linkedHome b z ∧ ∀ i, follow a z i = follow b z i := by
  induction wait with
  | start h => exact ⟨h,fun _ => rfl⟩
  | next _ st h ih => exact ⟨h, fun i => (ih.2 i).trans (stable st ok ih.1 h i)⟩

def radius (p : Pose) : Int := max (p.1.natAbs : Int) (max p.2.1 (-1-p.2.1))

/-- After a cut, every disconnected continuation still visits the cutting
    cell. Thus the minimum radius on a finite target loop is bounded by
    the radius of that cell. -/
theorem retained (ok : legal z) (st : Move a p b) (before : linkedHome a z)
    (after : ¬linkedHome b z) (wait : Apart z b c) :
    ∃ i, same (follow c z i) p ∧ radius (follow c z i) = radius p := by
  obtain ⟨i,h⟩ := cut st before after
  refine ⟨i,?_⟩
  rw [← (unchanged ok wait).2 i]
  exact ⟨h, by simp only [radius,h.1,h.2]⟩

#print axioms stable
#print axioms retained
end Memory
