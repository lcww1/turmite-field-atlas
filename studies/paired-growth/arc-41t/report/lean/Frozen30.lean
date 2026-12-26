import Read30

/- Liam Welsh. Compare the writing walk with the itinerary computed on
   the initial board. No assumption about return to the starting pose. -/
namespace Frozen30
open West Paint Budget27 Read30
variable {a : Board} {p q : Pose} {l : List Pose}

/-- Ordered departures on the unchanging board, stored most recent first. -/
inductive Static (a : Board) (p : Pose) : Pose → List Pose → Prop where
  | start : Static a p p []
  | more {q : Pose} {l : List Pose}
      (prev : Static a p q l) : Static a p (F a q) (q::l)

theorem digit {i n : Nat} (hi : i < 10) (le : n ≤ due i) :
    (left ((i+n)%10) ↔ left i) ↔ n < due i := by
  unfold left
  unfold due at le ⊢
  split at le <;> (try split at le) <;> split <;> (try split) <;> omega

/-- No departure count in the frozen itinerary exceeds the initial
    cost. The actual walk has the very same poses through the endpoint. -/
theorem exactPrefix (path : Static a p q l) (small : ∀ z, val a z < 10)
    (cap : ∀ z, visits z l ≤ due (val a z)) :
    ∃ b, Steps a p b q l := by
  induction path with
  | start => exact ⟨_,.start⟩
  | @more q l prev ih =>
    have prior : ∀ z, visits z l ≤ due (val a z) := by
      intro z
      specialize cap z
      rw [visits] at cap
      omega
    obtain ⟨b,w⟩ := ih prior
    have lt : visits q l < due (val a q) := by
      specialize cap q
      simp [visits] at cap
      omega
    have eq : F b q = F a q := by
      apply Paint.keep
      rw [written w (small q)]
      exact (digit (small q) (prior q)).mpr lt
    refine ⟨update b q, ?_⟩
    rw [←eq]
    exact .more w

/-- First read beyond a cost. The read pose still agrees and the next
    physical positions differ. The costs concern sites across all headings. -/
theorem firstDeparture (path : Static a p q l) (small : ∀ z, val a z < 10)
    (cap : ∀ z, visits z l ≤ due (val a z))
    (full : visits q l = due (val a q)) (dir : q.2.2 < 4) :
    ∃ b, Steps a p b q l ∧ ((F b q).1,(F b q).2.1) ≠ ((F a q).1,(F a q).2.1) := by
  obtain ⟨b,w⟩ := exactPrefix path small cap
  refine ⟨b,w,Read30.opposite dir ?_⟩
  rw [written w (small q)]
  intro agree
  exact (Nat.ne_of_lt ((digit (small q) (cap q)).mp agree)) full

#print axioms exactPrefix
#print axioms firstDeparture
end Frozen30
