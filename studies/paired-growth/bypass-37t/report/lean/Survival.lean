import Std
namespace Survival
variable {α : Type} {f g : α → α} {a b c home : α} {xs ys : List α}

/-- xs lists the departure poses, including a if the path is nonempty. -/
inductive Path (f : α → α) : α → List α → α → Prop
  | nil (a : α) : Path f a [] a
  | step {a b : α} {xs : List α} :
      Path f (f a) xs b → Path f a (a :: xs) b

def Reaches (f : α → α) (a b : α) := ∃ us, Path f a us b
/-- Every individual step can be followed forward back to its source. -/
def Cyclic (f : α → α) := ∀ x, Reaches f (f x) x
def SameOn (f g : α → α) (xs : List α) := ∀ p ∈ xs, g p = f p

theorem concat (p : Path f a xs b) (q : Path f b ys c) :
    Path f a (xs ++ ys) c := by
  induction p with
  | nil => exact q
  | step _ ih => exact Path.step (ih q)

theorem link (p : Reaches f a b) (q : Reaches f b c) : Reaches f a c := by
  obtain ⟨_, p⟩ := p
  obtain ⟨_, q⟩ := q
  exact ⟨_,concat p q⟩

theorem reverse (cy : Cyclic f) (p : Reaches f a b) : Reaches f b a := by
  obtain ⟨_, p⟩ := p
  induction p with
  | nil => exact ⟨[],Path.nil _⟩
  | step _ ih => exact link ih (cy _)

theorem keep (p : Path f a xs b) (ok : SameOn f g xs) : Path g a xs b := by
  induction p with
  | nil => exact Path.nil _
  | @step a b xs _ ih =>
    apply Path.step
    rw [ok a (List.mem_cons_self ..)]
    exact ih (fun y hy => ok y (List.mem_cons_of_mem _ hy))

/-- An intact directed arc in either direction certifies membership. -/
theorem survives (cy : Cyclic g) (p : Path f a xs b) (q : Path f b ys a)
    (intact : SameOn f g xs ∨ SameOn f g ys) : Reaches g a b := by
  rcases intact with s|s
  · exact ⟨_,keep p s⟩
  · exact reverse cy ⟨_,keep q s⟩

/-- It suffices to keep a single arc at every intermediate field. -/
theorem throughout {G : Nat → α → α} {n : Nat}
    (cy : ∀ i ≤ n, Cyclic (G i)) (p : Path f a xs b) (q : Path f b ys a)
    (ok : ∀ i ≤ n, SameOn f (G i) xs ∨ SameOn f (G i) ys) :
    ∀ i ≤ n, Reaches (G i) a b := by
  intro i h
  exact survives (cy i h) p q (ok i h)

/-- One altered departure pose on a shared circuit cannot separate the targets. -/
theorem together (cy : Cyclic g) (p : Path f a xs b) (q : Path f b ys a)
    (apart : ∀ u ∈ xs, u ∉ ys) (z : α)
    (only : ∀ u ∈ xs ++ ys, u ≠ z → g u = f u) :
    Reaches g home a ↔ Reaches g home b := by
  have intact : SameOn f g xs ∨ SameOn f g ys := by
    by_cases m : z ∈ xs
    · right
      intro u hu
      apply only u (List.mem_append.mpr (.inr hu))
      intro e
      exact apart z m (e ▸ hu)
    · left
      intro u hu
      apply only u (List.mem_append.mpr (.inl hu))
      intro e
      exact m (e ▸ hu)
  have r := survives cy p q intact
  exact ⟨fun h => link h r, fun h => link h (reverse cy r)⟩

theorem stays {S : α → Prop} (closed : ∀ z, S z → S (g z))
    (p : Reaches g a b) (ha : S a) : S b := by
  obtain ⟨_, p⟩ := p
  induction p with
  | nil => exact ha
  | step _ ih => exact ih (closed _ ha)

/-- A closed component still excluding home cannot be reached from home. -/
theorem sealed {S : α → Prop} (cy : Cyclic g)
    (closed : ∀ z, S z → S (g z)) (ha : S a) (out : ¬ S home) : ¬ Reaches g home a :=
  fun h => out (stays closed (reverse cy h) ha)

theorem separate {S T : α → Prop} (cy : Cyclic g)
    (ha : S a) (hb : T b) (noS : ¬ S home) (noT : ¬ T home)
    (intact : (∀ z, S z → S (g z)) ∨ (∀ z, T z → T (g z))) :
    ¬ (Reaches g home a ∧ Reaches g home b) := by
  intro both
  rcases intact with u|u
  · exact sealed cy u ha noS both.1
  · exact sealed cy u hb noT both.2
#print axioms throughout
#print axioms together
#print axioms separate
end Survival
