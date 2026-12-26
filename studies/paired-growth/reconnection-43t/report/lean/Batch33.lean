import Frozen30

/- Liam Welsh. The exact number of copies of a frozen itinerary which
   the writing walk can execute, including the endpoint. The input list
   records departures in reverse order. No reachability assumption. -/
namespace Batch33
open West Flow Paint Budget27 Read30 Frozen30
variable {a b : Board} {p q : Pose} {l m : List Pose}

theorem validEnd (path : Static a p q l) (ok : legal p) : legal q := by
  induction path with
  | start => exact ok
  | more _ ih => exact valid _ _ ih

/-- Even if later writes could restore the old turn, the first excess
    read has already forced a different physical position. -/
theorem necessary (path : Static a p q l) (ok : legal p)
    (small : ∀ z, val a z < 10) (s : Steps a p b q l) :
    ∀ z, visits z l ≤ due (val a z) := by
  induction path generalizing b with
  | start => simp [visits]
  | @more x xs prev ih =>
    obtain ⟨c,u,eq⟩ : ∃ c, Steps a p c x xs ∧ F c x = F a x := by
      generalize F a x = y at s
      cases s with
      | more u => exact ⟨_,u,rfl⟩
    have bound := ih u
    have agree : left (val c x) ↔ left (val a x) := by
      apply Classical.byContradiction
      intro ne
      exact Read30.opposite (validEnd prev ok).1 ne
        (congrArg (fun r : Pose => (r.1,r.2.1)) eq)
    rw [written u (small x)] at agree
    have lt := (digit (small x) (bound x)).mp agree
    intro z
    rw [visits]
    split
    · rename_i h
      have e : visits z xs = visits x xs := by
        clear s prev ih u bound agree lt
        induction xs with
        | nil => rfl
        | cons _ _ ih => simp only [visits,h.1,h.2,ih]
      rw [e,atCell h]
      exact lt
    · exact bound z

def copies (l : List Pose) : Nat → List Pose
  | 0 => []
  | n+1 => l ++ copies l n

theorem count (z : Pose) (l m : List Pose) :
    visits z (l++m) = visits z l + visits z m := by
  induction l with
  | nil => simp [visits]
  | cons _ _ ih => simp only [List.cons_append,visits,ih]; omega

theorem times (z : Pose) (l : List Pose) (n : Nat) :
    visits z (copies l n) = n * visits z l := by
  induction n with
  | zero => simp [copies,visits]
  | succ _ ih => rw [copies,count,ih,Nat.succ_mul,Nat.add_comm]

theorem concat {t : Pose} (pre : Static a p q l) (post : Static a q t m) :
    Static a p t (m++l) := by
  induction post with
  | start => exact pre
  | more _ ih => exact .more ih

theorem repeatable (path : Static a p p l) (n : Nat) :
    Static a p p (copies l n) := by
  induction n with
  | zero => exact .start
  | succ _ ih => exact concat ih path

/-- One division per visited cell gives the maximal full repeat count.
    Count both incoming headings of each cell together. -/
theorem batch (path : Static a p p l) (ok : legal p)
    (small : ∀ z, val a z < 10) (n : Nat) :
    (∃ b, Steps a p b p (copies l n)) ↔
    (∀ z, n * visits z l ≤ due (val a z)) := by
  simp only [← times]
  exact ⟨fun ⟨_,s⟩ => necessary (repeatable path n) ok small s,
    exactPrefix (repeatable path n) small⟩

theorem updated (seq : Steps a p b q (copies l n)) (z : Pose)
    (small : val a z < 10) :
    val b z = (val a z + n * visits z l) % 10 := by
  rw [written seq small,times]
#print axioms batch
end Batch33
