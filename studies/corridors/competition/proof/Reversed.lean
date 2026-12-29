import Constraints

/- Enter from the opposite heading on a left digit. The comparison tape is
   used in the proof only. The physical ant always moves on the given tape. -/
namespace Launch
open Diagonal
set_option maxRecDepth 6000
set_option maxHeartbeats 6000000

def reversePose : Pose := ((0,0),1)
def reversed : List Event := ((0,0),false) :: plan.tail
def virtual (g : Tape) : Tape := fun z => if z=(0,0) then 2 else g z

theorem virtualValid {g : Tape} (v : valid g) : valid (virtual g) := by
  intro z
  unfold virtual
  split
  · decide
  · exact v _

theorem flipped (g : Tape) :
    reads g reversed = true ↔ right (g (0,0)) = false ∧ reads (virtual g) plan = true := by
  have u : ∀ c, atSite (0,0) c reversed = (!right c) := by
    intro c
    change (right c == false && true) = (!right c)
    cases right c <;> decide
  have w (z : Cell) (h : z ≠ (0,0)) :
      atSite z (g z) reversed = atSite z (virtual g z) plan := by
    change atSite z (g z) (((0,0),false)::plan.tail) =
        atSite z (virtual g z) (((0,0),true)::plan.tail)
    simp only [atSite,h,Ne.symm h,ite_false,virtual]
  rw [factor,factor]
  constructor
  · intro a
    have b := a (0,0)
    rw [u,Bool.not_eq_true'] at b
    refine ⟨b,?_⟩
    intro z
    by_cases e : z=(0,0)
    · subst z;rfl
    · rw [←w z e];exact a _
  · rintro ⟨b,a⟩ z
    by_cases e : z=(0,0)
    · subst z;rw [u,b];rfl
    · rw [w z e];exact a _

theorem reversedPhysical {g : Tape} (a : reads g reversed = true) :
    walk g reversePose 42 = (finish g path,target) := by
  let f : Tape := fun z => if z=(0,0) then 4 else model z
  have b : reads f reversed = true := by decide +kernel
  have c : follows f reversePose path = true := by decide +kernel
  have xs : reversed.map Prod.fst = path := by decide +kernel
  rw [←xs] at c
  have d := compare reversed a b c
  rw [xs] at d
  have e := sound d
  rwa [show path.length=42 by rfl] at e

theorem sameTail {g : Tape} (v : valid g) (n : Nat) :
    Runs (after (virtual g)) n ↔ Runs (after g) n := by
  have agree (z : Cell) (h : z.2 ≥ 0) : after (virtual g) z = after g z := by
    have e : diag 1 z ≠ (0,0) := by intro k; have p := congrArg Prod.snd k; simp [diag] at p;omega
    unfold after
    rw [counted (virtualValid v),counted v]
    simp [virtual,e]
  have ed : ∀ z ∈ edge, z.2 ≥ 0 := by decide +kernel
  have eq (i : Nat) (z : Cell) (h : z ∈ edge) :
      shift (after (virtual g)) i z = shift (after g) i z := by
    apply agree
    have := ed z h
    unfold diag;omega
  have c : Core (after (virtual g)) ↔ Core (after g) := by
    have a : ∀ z ∈ core, z.2 ≥ 0 := by decide +kernel
    constructor <;> intro p z hz <;> specialize p z hz <;> rwa [agree z (a z hz)] at *
  have l : Last (shift (after (virtual g)) n) ↔ Last (shift (after g) n) := by
    constructor <;> intro p z hz <;> specialize p z hz <;> rwa [eq n z hz] at *
  have k (i : Nat) : Keep (shift (after (virtual g)) i) ↔ Keep (shift (after g) i) := by
    constructor <;> intro p z hz <;> specialize p z hz <;> rwa [eq i z hz] at *
  simp only [exact_test (maintain (virtualValid v)),exact_test (maintain v),c,l,k]

theorem reversedChain {g : Tape} (v : valid g) (n : Nat) :
    (reads g reversed = true ∧ Runs (after g) n) ↔
    (right (g (0,0)) = false ∧ Runs (virtual g) (n+1)) := by
  change _ ↔ (_ ∧ reads (virtual g) plan = true ∧ Runs (after (virtual g)) n)
  rw [flipped, sameTail v, and_assoc]

#print axioms reversedPhysical
#print axioms reversedChain
end Launch
