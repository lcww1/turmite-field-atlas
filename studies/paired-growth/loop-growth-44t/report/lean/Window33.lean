import Batch33
import Opening

/- A certificate for presence or absence of even a transient connection
   anywhere inside a window. Arrival at H closes the last trip. -/
namespace Window33
open West Flow Paint Axis SwitchCut Memory Budget27 Read30 Frozen30 Batch33
variable {a b c : Board} {p q z : Pose} {l : List Pose}

/-- There is a current trip starting at the most recent home. -/
theorem segment (r : Reach a H) (s : Steps a H b p l) :
    ∃ start xs, Reach start H ∧ Trip start b p xs ∧ (p ≠ H ∨ xs=[]) := by
  induction s with
  | start => exact ⟨_,[],r,.beginTrip,.inr rfl⟩
  | @more c q l _ ih =>
    obtain ⟨u,v,h,w,go⟩ := ih
    have tr := Trip.next w go
    by_cases e : F c q = H
    · have real := Earlier.realAt h tr
      rw [e] at real ⊢
      exact ⟨_,[],real,.beginTrip,.inr rfl⟩
    · exact ⟨u,_,h,tr,.inl e⟩

/-- If every initial target cell is under budget throughout a window,
    no membership change can have occurred. The assumption about the
    remaining tail guarantees that each write belongs to a completing trip. -/
theorem quiet (r : Reach a H) (s : Steps a H b p l)
    (complete : ∃ ys, Tail b p ys)
    (ok : legal z) (off : ¬linkedHome a z)
    (low : ∀ i, visits (follow a z i) l < due (val a (follow a z i))) :
    Off z a b l := by
  induction s with
  | start => exact .start off
  | @more c q l prev ih =>
    obtain ⟨ys,back⟩ := complete
    have endq : ∃ xs, Tail c q xs := by
      by_cases e : q=H
      · rw [e];exact ⟨[],.done c⟩
      · exact ⟨_,.more e back⟩
    have silent := ih endq (by
      intro i
      have h := low i
      rw [visits] at h
      omega)
    obtain ⟨u,v,h,w,go⟩ := segment r prev
    have m : Move c q (update c q) := .physical h w go back
    refine .write silent m ?_
    intro positive
    obtain ⟨i,e,n⟩ := (join_iff ok silent m (fun _ => smallDigits r _ _)).mp positive
    have cap := low i
    unfold same at e
    rw [visits,ite_eq_left e] at cap
    exact (Nat.ne_of_lt cap) n

/-- A check by departure counts at two home boundaries alone. Endpoint
    disconnection is weaker. An intervening join followed by loss fails
    this strict inequality at a cell on the original detached route. -/
theorem window (r : Reach a H) (s : Steps a H b H l)
    (ok : legal z) (off : ¬linkedHome a z) :
    Off z a b l ↔
    ∀ i, visits (follow a z i) l < due (val a (follow a z i)) := by
  refine ⟨?_,quiet r s ⟨[],.done b⟩ ok off⟩
  intro no i
  obtain ⟨small,e⟩ := Budget27.remaining ok no i (smallDigits r _ _)
  have pos : ∀ x < 10, 0 < due x := by
    intro x hx
    unfold due
    split <;> (try split) <;> omega
  have h := pos _ small
  omega

/-- Conditional on a frozen home loop with enough budget for n copies,
    its whole interval can be classified before executing the writes. -/
theorem forecast (r : Reach a H) (ok : legal z) (off : ¬linkedHome a z)
    (walk : Static a H H l) (n : Nat)
    (allow : ∀ v, n * visits v l ≤ due (val a v)) :
    ∃ b, Steps a H b H (copies l n) ∧
      (Off z a b (copies l n) ↔
        ∀ i, n * visits (follow a z i) l < due (val a (follow a z i))) := by
  obtain ⟨b,w⟩ := (batch walk (colours r).1 (fun _ => smallDigits r _ _) n).mpr allow
  refine ⟨b,w,?_⟩
  rw [window r w ok off]
  simp only [times]

#print axioms window
#print axioms forecast
end Window33
