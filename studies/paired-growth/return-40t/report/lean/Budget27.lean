import Memory

/- Liam Welsh. Countdown at a target circuit while it is cut off.
   This theorem is about a first link, even if it disappears before
   the end of its trip. It makes no stochastic assumptions. -/
namespace Budget27
open West Flow Paint Memory
open Survival (link)
variable {a b c : Board} {z p q : Pose} {l : List Pose}

def due (v : Nat) := if v=0 then 1 else if v≤4 then 5-v else 11-v

def visits (q : Pose) : List Pose → Nat
  | [] => 0
  | p::xs => visits q xs + if q.1=p.1 ∧ q.2.1=p.2.1 then 1 else 0

/-- Store the departures in reverse order. -/
inductive Off (z : Pose) (a : Board) : Board → List Pose → Prop
  | start (no : ¬linkedHome a z) : Off z a a []
  | write {b c : Board} {l : List Pose} {p : Pose} (xs : Off z a b l)
      (st : Move b p c) (no : ¬linkedHome c z) : Off z a c (p::l)

theorem apart (xs : Off z a b l) : Apart z a b := by
  induction xs with
  | start h => exact .start h
  | write _ st h ih => exact .next ih st h

theorem heading (p : Pose) (d : Nat) :
    (nextPose p d).2.2 = (p.2.2 + if 1 ≤ d ∧ d ≤ 4 then 3 else 1) % 4 := by
  rcases p with ⟨x,y,j⟩
  simp only [nextPose];split <;> simp_all <;> omega

theorem flip_iff (st : Move b p c) (cell : same q p) (small : val b q<10) :
    F c q ≠ F b q ↔ due (val b q) = 1 := by
  have val' : val c q = (val b q+1)%10 := by
    rw [(directed st).1, atCell cell, change, atCell (b:=b) cell]
  constructor
  · intro e
    have bad : ¬ (left (val c q) ↔ left (val b q)) :=
      fun h => e (Paint.keep _ h)
    unfold left at bad
    unfold due
    split <;> (try split) <;> omega
  · intro eq h
    have f := congrArg (fun v : Pose => v.2.2) h
    simp only [F,heading] at f
    unfold due at eq
    split at f <;> split at f <;> split at eq <;> (try split at eq) <;> omega

theorem remaining (ok : legal z) (xs : Off z a b l) (i : Nat)
    (small : val a (follow a z i)<10) :
    val b (follow a z i)<10 ∧
    visits (follow a z i) l + due (val b (follow a z i)) = due (val a (follow a z i)) := by
  induction xs with
  | start => exact ⟨small,by simp [visits]⟩
  | @write b c l p prior st no ih =>
    let q := follow a z i
    have pre := unchanged ok (apart prior)
    have eq : F c q = F b q := by
      have h := stable st ok pre.1 no
      change F c (follow a z i) = F b (follow a z i)
      rw [pre.2 i]
      exact (congrArg (F c) (h i)).trans ((h (i+1)).symm)
    change val c q<10 ∧ visits q (p::l) + due (val c q) = due (val a q)
    change val b q<10 ∧ visits q l + due (val b q) = due (val a q) at ih
    by_cases cell : same q p
    · have more := mt (flip_iff st cell ih.1).mpr (fun h => h eq)
      have val' : val c q = (val b q+1)%10 := by
        rw [(directed st).1, atCell cell, change, atCell (b:=b) cell]
      unfold same at cell
      rw [visits,ite_eq_left cell,val']
      have down : due ((val b q+1)%10) + 1 = due (val b q) := by
        unfold due at more ⊢
        split at more <;> (try split at more) <;>
          split <;> (try split) <;> (try split) <;> (try split) <;> omega
      omega
    · rw [(directed st).1,away b cell]
      unfold same at cell
      rw [visits, ite_eq_right cell, Nat.add_zero]
      exact ih

theorem join_iff (ok : legal z) (xs : Off z a b l) (st : Move b p c)
    (small : ∀ i, val a (follow a z i)<10) :
    linkedHome c z ↔ ∃ i, same (follow a z i) p ∧
      visits (follow a z i) l + 1 = due (val a (follow a z i)) := by
  have pre := unchanged ok (apart xs)
  constructor
  · intro yes
    have ex : ∃ i, F c (follow a z i) ≠ F b (follow a z i) := by
      apply Classical.byContradiction
      intro no
      have keep : ∀ i, follow c z i = follow b z i := by
        intro i
        induction i with
        | zero => rfl
        | succ i ih =>
          rw [follow,follow,ih,←pre.2 i]
          exact Classical.byContradiction fun ne => no ⟨i,ne⟩
      obtain ⟨i,hi⟩ := reachable_iff.mp yes
      exact pre.1 (reachable_iff.mpr ⟨i,(keep i).symm.trans hi⟩)
    obtain ⟨i,hi⟩ := ex
    have cell := localChange st hi
    obtain ⟨tiny,left'⟩ := remaining ok xs i (small i)
    exact ⟨i,cell,by rwa [(flip_iff st cell tiny).mp hi] at left'⟩
  · rintro ⟨i,cell,last⟩
    apply Classical.byContradiction
    intro no
    obtain ⟨tiny,left'⟩ := remaining ok xs i (small i)
    have bad := (flip_iff st cell tiny).mpr (by omega)
    have h := stable st ok pre.1 no
    rw [pre.2 i] at bad
    exact bad ((congrArg (F c) (h i)).trans ((h (i+1)).symm))

/-- While either target is still off, the arriving direction at any
    site of its orbit is unavailable to the physical walker. Consequently,
    even for the union of several such targets, a physical access can
    use only the free heading of a singly occupied site. -/
theorem unoccupied (ok : legal z) (xs : Off z a b l) (st : Move b p c) (i : Nat) :
    follow a z i ≠ p := by
  intro eq
  have pre := unchanged ok (apart xs)
  have r := forward b z i
  rw [←pre.2 i,eq] at r
  exact pre.1 (link r (directed st).2.2.1)

theorem oneHeading (ok : legal z) (xs : Off z a b l) (st : Move b p c)
    (i : Nat) (cell : same p (follow a z i)) (other : legal q)
    (near : same p q) (free : p≠q) : follow a z i = q := by
  have good : ∀ j, legal (follow a z j) := by
    intro j
    induction j with
    | zero => exact ok
    | succ j ih => exact valid a _ ih
  exact Paint.triple (directed st).2.1 (good i) other cell near
    (Ne.symm (unoccupied ok xs st i)) free

#print axioms oneHeading
#print axioms remaining
#print axioms join_iff
end Budget27
