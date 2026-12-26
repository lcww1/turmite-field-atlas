import Chains31
/- Liam Welsh. Remove the unrecorded part of the home cycle.
   Every retained vertex has a finite nonempty path to the next retained
   vertex, with no retained interior points. Reassigning outgoing edges
   inside this set commutes with the reduction. -/
namespace Collapse31
open Survival
variable {α : Type} {S : α → Prop} {f g : α → α} {x y h : α}

/-- Start just after the first step from a retained vertex. -/
inductive Skip (S : α → Prop) (f : α → α) : α → α → Prop where
  | done {x : α} (kept : S x) : Skip S f x x
  | along {x y : α} (outside : ¬ S x) (more : Skip S f (f x) y) : Skip S f x y

def Reduced (S : α → Prop) (f g : α → α) : Prop :=
  ∀ x, S x → Skip S f (f x) (g x)

theorem finish (s : Skip S f x y) : S y := by
  induction s with
  | done k => exact k
  | along _ _ ih => exact ih

theorem traverse (s : Skip S f x y) : Reaches f x y := by
  induction s with
  | done _ => exact ⟨[],.nil _⟩
  | along _ _ ih =>
    obtain ⟨l,p⟩ := ih
    exact ⟨_,.step p⟩

theorem shrink {l : List α} (s : Skip S f x y) (k : S h) (p : Path f x l h) :
    ∃ m, Path f y m h ∧ m.length ≤ l.length := by
  induction s generalizing l with
  | done _ => exact ⟨l,p,Nat.le_refl _⟩
  | along off _ ih =>
    cases p with
    | nil => exact False.elim (off k)
    | step p =>
      obtain ⟨m,a,b⟩ := ih p
      exact ⟨m,a,Nat.le_succ_of_le b⟩

theorem project {l : List α} (s : Reduced S f g) (a : S x) (b : S h)
    (p : Path f x l h) : Reaches g x h := by
  generalize bound : l.length = n
  induction n using Nat.strongRecOn generalizing x l with
  | ind n ih =>
    cases p with
    | nil => exact ⟨[],.nil _⟩
    | step p =>
      obtain ⟨m,t,le⟩ := shrink (s _ a) b p
      have lt : m.length < n := by simp only [List.length_cons] at bound; omega
      obtain ⟨_,walk⟩ := ih m.length lt (finish (s _ a)) t rfl
      exact ⟨_,.step walk⟩

theorem expand {l : List α} (s : Reduced S f g) (a : S x)
    (p : Path g x l h) : Reaches f x h := by
  induction p with
  | nil => exact ⟨[],.nil _⟩
  | step _ ih =>
    have next := s _ a
    obtain ⟨_,walk⟩ := link (traverse next) (ih (finish next))
    exact ⟨_,.step walk⟩

theorem unchanged {k : α → α} (s : Skip S f x y)
    (e : ∀ u, ¬ S u → k u = f u) : Skip S k x y := by
  induction s with
  | done a => exact .done a
  | along a _ ih =>
    apply Skip.along a
    rw [e _ a]
    exact ih

/-- A succession of swaps is one such map σ. No global periodicity
    or time bound is needed. -/
theorem rewire {σ : α → α} (s : Reduced S f g)
    (inside : ∀ u, S u → S (σ u)) (outside : ∀ u, ¬ S u → σ u = u) :
    Reduced S (f ∘ σ) (g ∘ σ) := by
  intro z hz
  apply unchanged (s _ (inside z hz))
  intro u hu
  simp [outside u hu]

theorem exactLink {σ : α → α} (s : Reduced S f g)
    (inside : ∀ u, S u → S (σ u)) (outside : ∀ u, ¬ S u → σ u = u)
    (a : S x) (b : S h) :
    Reaches (f ∘ σ) x h ↔ Reaches (g ∘ σ) x h := by
  have m := rewire s inside outside
  constructor
  · rintro ⟨_,p⟩
    exact project m a b p
  · rintro ⟨_,p⟩
    exact expand m a p

#print axioms rewire
#print axioms exactLink
end Collapse31
