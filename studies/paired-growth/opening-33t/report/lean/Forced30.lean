import Frozen30

/- Liam Welsh. Pruning a candidate whose arrival has a forced predecessor.
   Counts are by cell, irrespective of heading. Work through the read at q,
   before the next write. -/
namespace Forced30
open West Flow Paint Budget27 Read30
variable {a b : Board} {u v p q : Pose} {l : List Pose}

structure Arrow (a : Board) (p u v : Pose) : Prop where
  away : ¬same v p
  legalFrom : legal u
  digit : val a u < 10
  next : F a u = v

/-- Throughout the prefix the other heading into the second cell is
    excluded. The first cell still has its initial turn. Every arrival
    at the second cell has already cost a departure at the first. -/
theorem count (edge : Arrow a p u v) (w : Steps a p b q l)
    (ok : ∀ z ∈ l, legal z)
    (only : ∀ z ∈ q::l, same v z → z = v)
    (safe : visits u l < due (val a u)) :
    visits v l ≤ visits u l ∧ (same v q → visits v l < visits u l) := by
  induction w with
  | start => exact ⟨Nat.le_refl _,fun h => False.elim (edge.away h)⟩
  | @more c z l prev ih =>
    have lt : visits u l < due (val a u) := by rw [visits] at safe; omega
    obtain ⟨le,strict⟩ := ih (fun x h => ok x (List.mem_cons_of_mem _ h))
      (fun x h => only x (List.mem_cons_of_mem _ h)) lt
    have step : visits v (z::l) ≤ visits u l := by
      rw [visits]
      by_cases hit : same v z
      · unfold same at hit
        rw [ite_eq_left hit]
        exact strict hit
      · unfold same at hit
        rw [ite_eq_right hit,Nat.add_zero]
        exact le
    constructor
    · exact Nat.le_trans step (by rw [visits]; omega)
    intro arrive
    have toV := only _ (by simp) arrive
    have arrow : F c u = v := by
      rw [←edge.next]
      apply Paint.keep
      rw [written prev edge.digit]
      exact (Frozen30.digit edge.digit (Nat.le_of_lt lt)).mpr lt
    have eq := Paint.inject c edge.legalFrom (ok z (by simp)) (arrow.trans toV.symm)
    subst z
    simpa [visits] using Nat.lt_succ_of_le step

/-- A strict predecessor with no larger initial cost excludes the
    downstream site from being the first switch. No visit is promised. -/
theorem notFirst (edge : Arrow a p u v) (w : Steps a p b q l)
    (ok : ∀ z ∈ l, legal z) (only : ∀ z ∈ q::l, same v z → z = v)
    (safe : visits u l < due (val a u)) (le : due (val a u) ≤ due (val a v))
    (arrive : same v q) : 0 < visits u l ∧ visits v l + 1 < due (val a v) := by
  have h := (count edge w ok only safe).2 arrive
  omega

/-- The two local arrows at this home, in the study's coordinates. -/
theorem localArrows (n : val a (46,11,1) = 7) (s : val a (46,10,2) = 7)
    (e : val a (48,9,3) = 8) (t : val a (48,10,0) = 8) :
    Arrow a H (46,11,1) (46,10,2) ∧ Arrow a H (48,9,3) (48,10,0) ∧
    due (val a (46,11,1)) = due (val a (46,10,2)) ∧
    due (val a (48,9,3)) = due (val a (48,10,0)) := by
  refine ⟨⟨by unfold same H; decide,by unfold legal; decide,by omega,?_⟩,
          ⟨by unfold same H; decide,by unfold legal; decide,by omega,?_⟩,by rw [n,s],by rw [e,t]⟩
  · rw [F,n]; rfl
  · rw [F,e]; rfl

#print axioms count
#print axioms notFirst
#print axioms localArrows
end Forced30
