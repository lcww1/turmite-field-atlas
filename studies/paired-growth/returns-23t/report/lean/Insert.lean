import GateClock
/- The two extra 16-pose sections have a local explanation. Swap
   the departure and its mate in an otherwise unaltered circuit.
   Rejoin at the old successor. -/
namespace Insert
open West Flow Paint
open Survival (Path SameOn)
variable {a b : Board} {p q z : Pose} {xs ys : List Pose}

theorem insertLoop (v : legal p) (w : legal q) (pair : same p q) (ne : p≠q)
    (changed : ¬(left (val b p) ↔ left (val a p)))
    (cycle0 : Path (F a) (F a q) xs q) (stable : SameOn (F a) (F b) xs) :
    Path (F b) p (p::(xs ++ [q])) (F a p) := by
  have h1 : F b p = F a q := by
    apply swap v w pair ne
    rwa [← atCell (b:=a) pair]
  have h2 : F b q = F a p := by
    apply swap w v ⟨pair.1.symm,pair.2.symm⟩ ne.symm
    rwa [← atCell (b:=b) pair]
  apply Path.step
  rw [h1]
  apply Survival.concat (Survival.keep cycle0 stable)
  apply Path.step
  rw [h2];exact Path.nil _

/-- If the list of poses before and after the insertion keeps its
    successors, this accounts for the full difference in length. -/
theorem rejoin (first : Path (F b) H ys p) (last : Path (F b) (F a p) xs H)
    {loop0 : List Pose} (piece : Path (F b) p (p::loop0) (F a p))
    (len : loop0.length=16) :
    ∃ route, Path (F b) H route H ∧ route.length=(ys.length+1+xs.length)+16 := by
  exact ⟨_,Survival.concat first (Survival.concat piece last),by simp;omega⟩

/-- Lift an actual home circuit's frozen path to the writing walk,
    stopping at its first return. -/
theorem actual (r : Reach a H) (trip : Trip a b p ys)
    (path : Path (F a) p xs z) (ok : ∀ u∈xs, u≠H) :
    ∃ c, Trip a c z (xs.reverse ++ ys) := by
  induction path generalizing b ys with
  | nil => exact ⟨b,by simpa⟩
  | @step u v xs _ ih =>
    have known := Or.inl (ok u (List.mem_cons_self ..)) (b:=ys=[])
    have t := Trip.next trip known
    rw [frozenStep r trip known] at t
    obtain ⟨c,next⟩ := ih t (fun w mem => ok w (List.mem_cons_of_mem _ mem))
    exact ⟨c,by simpa using next⟩
#print axioms insertLoop
#print axioms rejoin
#print axioms actual
end Insert
