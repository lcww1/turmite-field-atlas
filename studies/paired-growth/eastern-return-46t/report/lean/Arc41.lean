import Prepare41

namespace Arc41
open Seam41
variable {V : Type} {f g : V → V} {v u w : V} {l : List V}

/-- Two paths with the same departure list and endpoint must have the
same starting vertex, even if the list is empty. -/
theorem startEq (a : path f v l w) (b : path g u l w) : v = u := by
  cases l with
  | nil => exact a.trans b.symm
  | cons z l => exact a.1.symm.trans b.1

/-- For a specified arc, equality of the ordered path is equivalent to
agreement of the successor maps on every departure vertex. -/
theorem samePath (a : path f v l w) :
    path g v l w ↔ ∀ z ∈ l, g z = f z := by
  induction l generalizing v with
  | nil =>
    simp only [path] at a
    simp [path,a]
  | cons z l ih =>
    have e : z = v := a.1
    subst v
    have p : path f (f z) l w := a.2
    constructor
    · intro b
      have q : path g (g z) l w := b.2
      have h : g z = f z := startEq q p
      rw [h] at q
      exact List.forall_mem_cons.mpr ⟨h, (ih p).mp q⟩
    · intro b
      obtain ⟨h,k⟩ := List.forall_mem_cons.mp b
      refine ⟨rfl, ?_⟩
      rw [h]
      exact (ih p).mpr k

/-- The directed arc leaves b, traverses Y and ends at a. If no secondary
switch changes b or an internal successor then the original arc works in
the intermediate map as well. The outgoing edge at a is immaterial. -/
theorem beforePair {a b : V} {Y : List V} (p : path f (f b) Y a)
    (stable : ∀ z ∈ b :: Y, g z = f z) : path g (g b) Y a :=
  ((samePath (g := g) (show path f b (b :: Y) a from ⟨rfl,p⟩)).mpr stable).2
end Arc41
