import Read32
import Read30

/- A protected connection can give the exact time and digit of a
   physical visit on the following trip. Paths are forward lists.
   Trip and Steps store the same departures in reverse order. -/
namespace Arrival32
open West Flow Paint Survival Read30

variable {a b c : Board} {p t : Pose} {xs ys l : List Pose}

theorem advance (r : Reach a H) (path : Path (F a) p xs t)
    (tr : Trip a b p l) (past : p ≠ H ∨ l = []) (inside : H ∉ xs.tail) :
    ∃ c, Trip a c t (xs.reverse ++ l) := by
  induction path generalizing b l with
  | nil => exact ⟨b,tr⟩
  | @step q u us pi ih =>
    have next : Trip a (update b q) (F a q) (q::l) := by
      have w := Trip.next tr past
      rw [frozenStep r tr past] at w
      exact w
    cases pi with
    | nil =>
      exact ⟨_,by simpa using next⟩
    | step _ =>
      have ne : F a q ≠ H := by
        intro e
        exact inside (by simp [e])
      obtain ⟨c,w⟩ := ih next (.inl ne) (fun m => inside (List.mem_cons_of_mem _ m))
      exact ⟨c,by simpa using w⟩

theorem steps (tr : Trip a b p l) : Steps a H b p l := by
  induction tr with
  | beginTrip => exact .start
  | next _ _ ih => exact .more ih

theorem noRead (seq : Steps a p b t ys) (z : Pose)
    (disj : ∀ u ∈ ys, ¬same z u) : val b z = val a z := by
  induction seq with
  | start => rfl
  | more _ ih =>
    rw [away _ (disj _ (by simp))]
    exact ih (fun u m => disj u (List.mem_cons_of_mem _ m))

/-- The return segment and the protected arc may share a cell
    provided the return leaves its turn unchanged. Count reads of
    the target cell on both legs to calculate its digit on arrival. -/
theorem arrival (r : Reach a p) (back : Steps a p b H ys)
    (arc : Path (F a) H xs t) (inside : H ∉ xs.tail)
    (clean : ∀ z ∈ xs, (∀ u ∈ ys, ¬same z u) ∨
      (left ((val a z + Budget27.visits z ys) % 10) ↔ left (val a z))) :
    ∃ c, Trip b c t xs.reverse ∧
      val c t = (val a t + Budget27.visits t ys + Budget27.visits t xs.reverse) % 10 := by
  have reach : ∀ {b q l}, Steps a p b q l → Reach b q := by
    intro b q l s
    induction s with
    | start => exact r
    | more _ ih => exact .step ih
  have samePath : Path (F b) H xs t := by
    apply keep arc
    intro z hz
    unfold F
    rcases clean z hz with clear|unchanged
    · rw [noRead back z clear]
    · obtain ⟨_,v⟩ := (colours r).2
      rw [written back (v.2.2 z)]
      exact Paint.keep z unchanged
  obtain ⟨c,s⟩ := advance (reach back) samePath .beginTrip (.inr rfl) inside
  simp only [List.append_nil] at s
  obtain ⟨_,v⟩ := (colours r).2
  obtain ⟨_,w⟩ := atHome (reach back)
  refine ⟨c,s,?_⟩
  rw [written (steps s) (w.2.2 t),written back (v.2.2 t),Nat.mod_add_mod]

#print axioms arrival
end Arrival32
