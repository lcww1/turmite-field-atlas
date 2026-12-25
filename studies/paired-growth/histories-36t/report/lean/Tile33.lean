import Barrier33

/- Locality of a jump table on the upper half. The reduced walk resets
   at a downward crossing. Correspondence with the physical walk is a
   separate reflection hypothesis. A jump ends BEFORE reading outside. -/
namespace Tile33
open West Paint Barrier33

def patch (x y : Int) : Prop := -1 ≤ x ∧ x ≤ 1 ∧ 0 ≤ y ∧ y ≤ 1
def here (p : Pose) : Prop := member patch p
def reset (p : Pose) : Pose := if p.2.1 < 0 then H else p
def plus (p : Pose) : Nat := if p.2.1 < 0 then 1 else 0
def agree (a b : Board) := ∀ x y, patch x y → a x y = b x y

/-- Reduced departures in reverse order, number of downward crossings. -/
inductive Local (a : Board) : Board → Pose → List Pose → Nat → Prop where
  | beginAt : Local a a H [] 0
  | next {b : Board} {p : Pose} {l : List Pose} {n : Nat}
      (prev : Local a b p l n) (inside : here p) :
      Local a (update b p) (reset (F b p)) (p :: l) (n + plus (F b p))

variable {a b d : Board} {q : Pose} {l : List Pose} {n : Nat}

/-- Any other exterior gives exactly the same exit, lengths, reset
    positions and updated patch. Exterior digits are unchanged. -/
theorem reuse (s : Local a b q l n) (same : agree a d) :
    ∃ e, Local d e q l n ∧ agree b e ∧ ∀ x y, ¬patch x y → e x y = d x y := by
  induction s with
  | beginAt => exact ⟨_,.beginAt,same,fun _ _ _ => rfl⟩
  | @next b p l n _ h ih =>
    obtain ⟨e,u,v,w⟩ := ih
    have eq : val b p = val e p := v _ _ h
    have step : F b p = F e p := by rw [F,F,eq]
    rw [step]
    refine ⟨_,.next u h,?_,?_⟩
    · intro x y inside
      simp only [update,put,eq,v _ _ inside]
    · intro x y outside
      have ne : ¬(x=p.1 ∧ y=p.2.1) := by
        rintro ⟨rfl,rfl⟩
        exact outside h
      simp [update,put,ne,w _ _ outside]

def exit (a b : Board) (q : Pose) (l : List Pose) (n : Nat) :=
  Local a b q l n ∧ ¬here q

theorem firstExit (s : exit a b q l n) (same : agree a d) :
    ∃ e, exit d e q l n ∧ agree b e ∧ ∀ x y, ¬patch x y → e x y = d x y := by
  obtain ⟨e,u,v,w⟩ := reuse s.1 same
  exact ⟨e,⟨u,s.2⟩,v,w⟩

#print axioms firstExit
end Tile33
