import Forward
namespace Survival
inductive Heading | north | east | south | west
open Heading
def cw : Heading → Heading
  | north => east | east => south | south => west | west => north
def ccw : Heading → Heading
  | north => west | west => south | south => east | east => north
def opposite (d : Heading) := cw (cw d)
def turn (right : Bool) (d : Heading) := if right then cw d else ccw d

/-- A turn reversal exchanges the two exits. -/
theorem exchange (right : Bool) (d : Heading) :
    turn (!right) (opposite d) = turn right d := by
  cases d <;> cases right <;> rfl

variable {α : Type} {f g : α → α} {home a b x y : α} {s t w : List α}

/-- If a new exit of the home circuit jumps onto the target circuit,
    the unchanged part up to the target is followed exactly. -/
theorem singleJoin (lead : Path f home s x) (rest : Path f (f y) t a)
    (unchanged : SameOn f g s) (e : g x = f y) (stable : SameOn f g t) :
    Path g home (s ++ x :: t) a := by
  apply concat (keep lead unchanged)
  apply Path.step
  rw [e]
  exact keep rest stable

/-- A switch outside the home circuit cannot give access to a new pose. -/
theorem singleMiss (c : Path f home w home) (hne : w ≠ []) (ha : a ∉ w)
    (same : SameOn f g w) : ¬ Reaches g home a :=
  misses (keep c same) hne ha

/-- Any number of changes outside the arc preserve the entire directed
    segment and, on cyclic fields, simultaneous membership. -/
theorem intactPair (cy : Cyclic g) (arc : Path f a s b) (stable : SameOn f g s) :
    Path g a s b ∧ (Reaches g home a ↔ Reaches g home b) := by
  have u := keep arc stable
  have r : Reaches g a b := ⟨s,u⟩
  exact ⟨u,fun h => link h r, fun h => link h (reverse cy r)⟩

/-- A local exchange and an intact physical suffix imply the precise
    redirection used by the first-cut theorem. -/
theorem toSuffix (p : Path f (f y) t home) (absent : a ∉ t)
    (e : g x = f y) (same : SameOn f g t) : Redirect g home a x :=
  ⟨t, e.symm ▸ keep p same, absent⟩
#print axioms exchange
#print axioms singleJoin
#print axioms singleMiss
#print axioms intactPair
#print axioms toSuffix
end Survival
