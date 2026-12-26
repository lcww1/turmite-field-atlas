import Std
/- A skip lemma for the changed-history test. A pose determines the source
   of the immediately preceding move. The inverse heading depends on the
   decremented count at that source. Clocks may differ at re-entry. -/
namespace Shell39
variable {Pose Site : Type}
abbrev Field (Site : Type) := Site → Nat
variable (src : Pose → Site) (back : Pose → Nat → Pose) (inner : Site → Prop)
noncomputable def dec (g : Field Site) (x : Site) : Field Site := by
  classical
  exact fun y => if x = y then g y - 1 else g y

/-- Each move spends one departure. The predicate restricts its source. -/
inductive Leg (src : Pose → Site) (back : Pose → Nat → Pose) (ok : Site → Prop) :
    Nat → Pose → Field Site → Pose → Field Site → Prop where
  | stop (p : Pose) (g : Field Site) : Leg src back ok 0 p g p g
  | more {n p g q h} (allowed : ok (src p)) (positive : 0 < g (src p))
      (tail : Leg src back ok n (back p (g (src p) - 1)) (dec g (src p)) q h) :
      Leg src back ok (n+1) p g q h

noncomputable def mix (g d : Field Site) : Field Site := by
  classical
  exact fun y => if inner y then g y else d y

theorem moveMix (g d : Field Site) (x : Site) (atSource : inner x) :
    dec (mix inner g d) x = mix inner (dec g x) d := by
  funext y
  by_cases h : x = y
  · subst y
    simp [dec, mix, atSource]
  · simp [dec, mix, h]

/-- The entire reference leg can be reused with any exterior. Its duration,
    final pose and internal counts agree. Exterior counts stay as supplied. -/
theorem transplant {n p g q h}
    (leg : Leg src back inner n p g q h) (d : Field Site) :
    Leg src back inner n p (mix inner g d) q (mix inner h d) := by
  induction leg with
  | stop => exact .stop _ _
  | @more n p g q h allowed pos _ ih =>
    have eq : mix inner g d (src p) = g (src p) := by simp [mix, allowed]
    apply Leg.more allowed
    · rwa [eq]
    · rw [eq, moveMix inner g d _ allowed]
      exact ih

theorem duration {n p g q h} (leg : Leg src back inner n p g q h)
    (d : Field Site) (t u : Nat) (ht : n ≤ t) (hu : n ≤ u) :
    Leg src back inner n p (mix inner g d) q (mix inner h d) ∧
    (((u-n : Nat) : Int) - ((t-n : Nat) : Int) = (u : Int) - (t : Int)) :=
  ⟨transplant src back inner leg d, by omega⟩

/-- Any subset of directed transitions used by a forced suffix must fit
    inside the total budget. In particular a negative entry is conclusive. -/
theorem budget {α : Type} [DecidableEq α] (full pre suffix : List α)
    (history : full = pre ++ suffix) (e : α) (total : Nat) (eq : full.count e = total) :
    suffix.count e ≤ total := by
  rw [history, List.count_append] at eq
  omega
#print axioms transplant
#print axioms duration
#print axioms budget
end Shell39
