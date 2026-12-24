import Physical
namespace Survival
variable {α : Type} {home target x y : α} {f g : α → α} {xs lead : List α}

/-- A previously unreachable target is now on the route. If every changed
    departure except y bypasses it, the new route has to pass y. -/
theorem throughGain (old : ¬ Reaches f home target)
    (p : Path g home xs target) (fresh : target ∉ xs)
    (other : ∀ z ∈ xs, g z ≠ f z → z ≠ y → Redirect g home target z) :
    y ∈ xs := by
  by_cases any : ∃ z ∈ xs, g z ≠ f z
  · apply Classical.byContradiction
    intro no
    have redirect : ∀ z ∈ xs, g z ≠ f z → Redirect g home target z :=
      fun z h c => other z h c (fun e => no (e ▸ h))
    obtain ⟨_,trail,ne,miss⟩ := bypass p fresh (fun _ _ _ => rfl) redirect any
    exact misses trail ne miss ⟨xs,p⟩
  · exact False.elim (old ⟨xs,keep p (fun z m => Classical.byContradiction
      (fun c => any ⟨z,m,fun e => c e.symm⟩))⟩)

theorem forcedPredecessor (inj : Function.Injective g)
    (p : Path g home xs target) (hits : g x ∈ xs) (away : g x ≠ home) :
    x ∈ xs := by
  induction p with
  | nil => simp at hits
  | @step a b us q ih =>
    rcases List.mem_cons.mp hits with eq|m
    · contradiction
    by_cases same : g x = g a
    · exact List.mem_cons.mpr (.inl (inj same))
    · exact List.mem_cons_of_mem _ (ih m same)

/-- Follow the unique predecessors of a gain back to the arm of the square. -/
theorem backChain (inj : Function.Injective g)
    (p : Path g home xs target) (q : Path g x lead y)
    (hits : y ∈ xs) (nh : y ≠ home) (safe : home ∉ lead) : x ∈ xs := by
  induction q with
  | nil => exact hits
  | @step u v tail t ih =>
    have no : home ∉ tail := fun h => safe (List.mem_cons_of_mem _ h)
    have step : g u ≠ home := by
      cases t with
      | nil => exact nh
      | step => exact fun e => no (e ▸ List.mem_cons_self ..)
    exact forcedPredecessor inj p (ih hits nh no) step

/-- Given the local switch at y, the previous arm x lies on the opened
    prefix. The first subsequent turn change is at its other heading. -/
theorem squareCut {F : Nat → α → α} {D : Nat → α → Prop}
    {walker : α} {rest : List α} {n m : Nat}
    (old : ¬ Reaches f home target) (inj : Function.Injective (F 0))
    (p : Path (F 0) home xs target) (fresh : target ∉ xs)
    (simple : home ∉ xs.tail) (ne : target ≠ home)
    (other : ∀ z ∈ xs, F 0 z ≠ f z → z ≠ y → Redirect (F 0) home target z)
    (q : Path (F 0) x lead y) (nh : y ≠ home) (safe : home ∉ lead)
    (run : Sweep F D n home walker target rest)
    (within : m < n) (quiet : ∀ i < m, ∀ z, ¬ D i z) (switch : D m x) :
    (∀ i ≤ m, Path (F i) home xs target) ∧ ¬ Reaches (F (m+1)) home target := by
  have gain := throughGain old p fresh other
  have arm := backChain inj p q gain nh safe
  exact physicalFirstCut p simple ne fresh run within (fun i hi z _ => quiet i hi z)
    ⟨x,arm,switch⟩

/-- The reversed order turns an opening at offset one in a five-read
    trace into one at offset three. The cutting read is last both times. -/
theorem pairedDuration (first last : Nat) (spacing : last = first+4) :
    last-(first+1) = 3 ∧ last-(first+3) = 1 := by omega
#print axioms squareCut
end Survival
