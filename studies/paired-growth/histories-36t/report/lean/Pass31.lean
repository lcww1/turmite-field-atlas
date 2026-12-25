import FirstRead31

/- Liam Welsh. The winning pass continues through all tied minima.
   In particular, the first switch cannot divert this pass at its own site.
   Departures in the continuation are listed in forward order. -/
namespace Pass31
open West Paint FirstRead31 Chains31 Read30 Budget27 Survival
variable {a b : Board} {p q t : Pose} {l xs : List Pose} {S : Pose → Prop}

def once (xs : List Pose) := xs.Pairwise (fun u v => ¬same v u)
def readAt (a : Board) (n : Nat) (z : Pose) := (val a z + n)%10

theorem sweep {n : Nat} (walk : Path (F a) q xs t) (simple : once xs)
    (ready : ∀ z ∈ xs, val a z < 10 ∧ n < due (val a z) ∧ val b z = readAt a n z) :
    play b q xs.length = (xs.map (fun z => (z,readAt a n z)), t) := by
  induction walk generalizing b with
  | nil => rfl
  | @step u v us _ ih =>
    have hp := List.pairwise_cons.mp simple
    have h := ready u (by simp)
    have go : F b u = F a u := by
      apply Paint.keep
      rw [h.2.2]
      exact (Frozen30.digit h.1 (Nat.le_of_lt h.2.1)).mpr h.2.1
    have rest := ih (b := update b u) hp.2 (by
      intro z hz
      rw [away _ (hp.1 z hz)]
      exact ready z (List.mem_cons_of_mem _ hz))
    change ((u,val b u) :: (play (update b u) (F b u) us.length).1,
      (play (update b u) (F b u) us.length).2) = _
    rw [go,rest,h.2.2]
    rfl

/-- The original cost list tells exactly which reads flip their turn.
    The only extra requirement is the chosen simple path suffix from q. -/
theorem pass (w : Prefix S a p b q l) (hq : S q) (valid : val a q < 10)
    (turn : val b q = 0 ∨ val b q = 4)
    (path : Path (F a) q xs t) (distinct : once xs)
    (part : ∀ z ∈ xs, S z ∧ val a z < 10 ∧ (z=q ∨ Chain S a p q z)) :
    let n := visits q l
    play b q xs.length = (xs.map (fun z => (z,readAt a n z)), t) ∧
    ∀ z ∈ xs, (readAt a n z = 0 ∨ readAt a n z = 4) ↔ due (val a z) = due (val a q) := by
  have clock : visits q l + 1 = due (val a q) := by
    rw [written w.walk valid] at turn
    exact (hit valid (w.safe q hq)).mp turn
  have ready : ∀ z ∈ xs, val a z < 10 ∧ visits q l < due (val a z) ∧
      val b z = readAt a (visits q l) z := by
    intro z hz
    obtain ⟨s,v,d⟩ := part z hz
    have sameCount : visits z l = visits q l := d.elim (by rintro rfl; rfl) (downstream w)
    rw [← sameCount]
    exact ⟨v,w.safe _ s,written w.walk v⟩
  refine ⟨sweep path distinct ready, ?_⟩
  intro z hz
  have h := ready z hz
  rw [readAt,hit h.1 h.2.1, clock, eq_comm]

#print axioms pass
end Pass31
