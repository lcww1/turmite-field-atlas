import Opening
/- General case for any number of switches in the opening trip.
   Use the old arcs, swapping the two inputs at each changed cell. -/
namespace Bridge
open West Flow Paint Axis PairBounds
open Survival (Path SameOn)
variable {a b : Board} {p q x y : Pose} {xs ys : List Pose}

def pick (a b : Board) (p q : Pose) : Prop :=
  (p=q ∧ (Paint.left (val b p) ↔ Paint.left (val a q))) ∨
  (legal p ∧ legal q ∧ same p q ∧ p≠q ∧ ¬(Paint.left (val b p) ↔ Paint.left (val a q)))

theorem redirect (h : pick a b p q) : F b p = F a q := by
  rcases h with ⟨rfl,v⟩ | ⟨u,v,pair,diff,change⟩
  · exact Paint.keep _ v
  · exact swap u v pair diff change

/-- Each step takes the successor of q in the original field and
    continues along an intact portion of one old circuit. -/
inductive Stitch (a b : Board) : Pose → List Pose → Pose → Prop where
  | stop (p : Pose) : Stitch a b p [] p
  | arc {p q x y : Pose} {xs ys : List Pose} (h : pick a b p q)
      (old : Path (F a) (F a q) xs x) (steady : SameOn (F a) (F b) xs)
      (rest : Stitch a b x ys y) : Stitch a b p (p :: (xs ++ ys)) y

theorem restored (s : Stitch a b p xs y) : Path (F b) p xs y := by
  induction s with
  | stop => exact .nil _
  | arc h old steady _ ih =>
    apply Path.step
    rw [redirect h]
    exact Survival.concat (Survival.keep old steady) ih

/-- Predict the chronological physical poses up to and including
    the first return, with the final home omitted from the list. -/
theorem exactTrip (r : Reach b H) (s : Stitch a b H (H::xs) H) (clear : H ∉ xs) :
    Exact b (H :: xs) := by
  cases restored s with
  | step path => exact first r path clear

#print axioms exactTrip
end Bridge
