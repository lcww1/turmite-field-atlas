import Last32

/- A direct checker for the two colours obtained by removing incoming
   edges to home and target. The remaining possible swaps need only
   respect the labels of their two sources. -/
namespace Colour32
open Survival
variable {α : Type} {h t : α} {f : α → α} {lab : α → Bool} {yes : Bool}

structure Split (f : α → α) (h t : α) (lab : α → Bool) (yes : Bool) : Prop where
  one : lab h = true
  zero : lab t = false
  along : ∀ u, f u ≠ h → f u ≠ t → lab (f u) = lab u
  entry : ∀ u, f u = t → lab u = yes

theorem resolves (part : Split f h t lab yes) (cy : Cyclic f) :
    Reaches f h t ↔ yes = true := by
  constructor
  · intro path
    cases yes with
    | true => rfl
    | false =>
      have closed : ∀ z, lab z = true → lab (f z) = true := by
        intro z on
        by_cases a : f z=h
        · rw [a,part.one]
        by_cases b : f z=t
        · rw [part.entry z b] at on; contradiction
        · rw [part.along z a b,on]
      have bad := stays (S:=fun z => lab z=true) closed path part.one
      rw [part.zero] at bad
      contradiction
  · intro y
    apply Classical.byContradiction
    intro none
    let S (u : α) := lab u=false ∧ Reaches f t u
    have forward : ∀ u, S u → S (f u) ∧ f u ≠ t := by
      rintro u ⟨off,way⟩
      have more : Reaches f t (f u) := link way ⟨_,.step (.nil _)⟩
      have ne : f u ≠ t := by
        intro back
        rw [part.entry u back,y] at off
        contradiction
      have away : f u ≠ h := fun e => none (reverse cy (e ▸ more))
      exact ⟨⟨(part.along u away ne).trans off,more⟩,ne⟩
    have init := forward t ⟨part.zero,⟨_,.nil _⟩⟩
    have closed : ∀ u, S u ∧ u ≠ t → S (f u) ∧ f u ≠ t := fun u hu => forward u hu.1
    exact (stays (S:=fun u => S u ∧ u ≠ t) closed (cy t) init).2 rfl

theorem robust {σ : α → α} (part : Split f h t lab yes)
    (preserve : ∀ u, lab (σ u) = lab u)
    (cy : Cyclic (f ∘ σ)) : Reaches (f ∘ σ) h t ↔ yes=true := by
  apply resolves (lab:=lab) _ cy
  exact ⟨part.one,part.zero,fun u a b => (part.along (σ u) a b).trans (preserve u),
    fun u eq => (preserve u).symm.trans (part.entry (σ u) eq)⟩
#print axioms robust
end Colour32
