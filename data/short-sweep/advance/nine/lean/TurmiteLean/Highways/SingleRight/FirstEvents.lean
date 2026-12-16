import TurmiteLean.Highways.SingleRight.OnsetCriteria

/-!
# Earliest translation at any positive lag

If a path has translated with some lag since s, equalities observed far
along the path can be pulled back through that translation to s. The same
argument applies to headings and reads when the candidate also repeats those
observables. Thus three local failures of a known eventual lag can exclude
all earlier starts, even those using other lags or other displacements.
-/
namespace TurmiteLean.Highways.SingleRight

open KernelMachine.Literal

def RepeatsFrom {α : Type} (f : Nat → α) (s q : Nat) : Prop :=
  ∀ i, s ≤ i → f (i+q) = f i

def PoseFrom (X : Nat → State) (s q : Nat) (E : Cell) : Prop :=
  PathFrom X s q E ∧ RepeatsFrom (fun t => (X t).heading) s q

def FullFrom (X : Nat → State) (s q : Nat) (E : Cell) : Prop :=
  PoseFrom X s q E ∧ RepeatsFrom (fun t => (X t).read) s q

structure FirstEvents (X : Nat → State) (p : Nat) (D : Cell) (g : Gates) : Prop where
  path : PathFrom X g.position p D
  pose : PoseFrom X g.heading p D
  full : FullFrom X g.symbol p D
  first_path : ∀ s q E, 0 < q → PathFrom X s q E → g.position ≤ s
  first_pose : ∀ s q E, 0 < q → PoseFrom X s q E → g.heading ≤ s
  first_full : ∀ s q E, 0 < q → FullFrom X s q E → g.symbol ≤ s

namespace FirstEvents

variable {p q s U : Nat} {D E : Cell} {X : Nat → State}

private theorem retract {R : Nat → Prop} (hq : 0 < q)
    (late : ∀ t, U ≤ t → R t)
    (pull : ∀ t, s ≤ t → R (t+q) → R t) :
    ∀ t, s ≤ t → R t := by
  have aux (k : Nat) : ∀ t, s ≤ t → U ≤ t+k → R t := by
    induction k with
    | zero => intro t _ h; exact late t h
    | succ k ih =>
      intro t a b
      exact pull t a (ih (t+q) (by omega) (by omega))
  exact fun t h => aux U t h (by omega)

theorem path_pull (hq : 0 < q) (early : PathFrom X s q E)
    (late : PathFrom X U p D) : PathFrom X s p D := by
  apply retract (s := s) (R := fun t => (X (t+p)).cell = shift (X t).cell D) hq late
  intro t lo h
  rw [show t+q+p = t+p+q by omega, early _ (by omega), early t lo] at h
  simp only [shift,Prod.mk.injEq] at h
  apply Prod.ext <;> simp only [shift] <;> omega

theorem value_pull {α : Type} {f : Nat → α} (hq : 0 < q)
    (early : RepeatsFrom f s q) (late : RepeatsFrom f U p) :
    RepeatsFrom f s p := by
  apply retract (s := s) (R := fun t => f (t+p) = f t) hq late
  intro t lo h
  rw [show t+q+p = t+p+q by omega, early _ (by omega), early t lo] at h
  exact h

theorem of_interval {g : Gates} {L : Nat}
    (start : L < g.position) (a : g.position ≤ g.heading)
    (b : g.heading ≤ g.symbol) (stop : g.symbol ≤ U)
    (interval : ∀ t, L ≤ t → t < U → AtGates g D t (X t) (X (t+p)))
    (highway : Highway (fun i => X (U+i)) p D) :
    FirstEvents X p D g := by
  have path : PathFrom X g.position p D := by
    intro i hi
    by_cases h : i < U
    · exact (interval i (by omega) h).positions.1 hi
    · obtain ⟨j,rfl⟩ := Nat.exists_eq_add_of_le (Nat.le_of_not_lt h)
      simpa only [Nat.add_assoc] using highway.events.path j (Nat.zero_le _)
  have facing : RepeatsFrom (fun t => (X t).heading) g.heading p := by
    intro i hi
    by_cases h : i < U
    · exact (interval i (by omega) h).headings.1 hi
    · obtain ⟨j,rfl⟩ := Nat.exists_eq_add_of_le (Nat.le_of_not_lt h)
      simpa only [Nat.add_assoc] using highway.events.heading j
  have symbols : RepeatsFrom (fun t => (X t).read) g.symbol p := by
    intro i hi
    by_cases h : i < U
    · exact (interval i (by omega) h).reads.1 hi
    · obtain ⟨j,rfl⟩ := Nat.exists_eq_add_of_le (Nat.le_of_not_lt h)
      simpa only [Nat.add_assoc] using highway.events.read j
  refine ⟨path,⟨fun i h => path i (by omega),facing⟩,
    ⟨⟨fun i h => path i (by omega),fun i h => facing i (by omega)⟩,symbols⟩,?_,?_,?_⟩
  · intro s q E pos early
    apply Classical.byContradiction; intro e
    exact (interval (g.position-1) (by omega) (by omega)).positions.2
      (by omega) (path_pull pos early path _ (by omega))
  · intro s q E pos early
    apply Classical.byContradiction; intro e
    exact (interval (g.heading-1) (by omega) (by omega)).headings.2
      (by omega) (value_pull pos early.2 facing _ (by omega))
  · intro s q E pos early
    apply Classical.byContradiction; intro e
    exact (interval (g.symbol-1) (by omega) (by omega)).reads.2
      (by omega) (value_pull pos early.2 symbols _ (by omega))

end FirstEvents
end TurmiteLean.Highways.SingleRight
