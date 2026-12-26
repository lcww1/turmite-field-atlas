import FirstSegment
/- A sharper bound available when the inner bands are closed. -/
namespace LowGate
open West Flow Paint Axis Bands Shield Rim Passage WestGate FirstSegment
variable {a b start : Board} {p : Pose} {n : Nat} {l : List Pose}

theorem heightBound (k : Nat) (lim : k < 38) : 2*(k:Int)-48 ≤ level (west k) := by
  simp [level,west,tile,height] <;> (repeat' first | omega | split)

theorem rankBound (r : Reach a H) (trip : Trip a b p l) (len : l.length=n+1)
    (prior : ∀ i ≤ n, inside (orbit a i)) (out : ¬inside p)
    {k : Nat} (lim : k < 38) (gate : orbit a n = west k) {j : Int}
    (positive : 1 ≤ j) (closed : ¬ active a j) : 2*(k:Int) ≤ 47+j := by
  obtain ⟨endPose,first,_⟩ := geometry r trip
  rw [len] at endPose first
  have gone : ¬inside (orbit a (n+1)) := endPose.symm ▸ out
  have north := upper (atHomeSymmetric r) first prior gone
  have low : level (orbit a n) < j :=
    Int.lt_of_not_ge (fun h => closed (required prior north positive h))
  rw [gate] at low
  have := heightBound k lim
  omega

theorem first25 (pair0 : paired start) (clear0 : clear start) (blank0 : untouched start)
    (w : Waiting start a) (one : ¬active a 1) (r : Reach a H) (trip : Trip a b p l)
    (len : l.length=n+1) (prior : ∀ i ≤ n, inside (orbit a i)) (out : ¬inside p) :
    ∃ k < 25, orbit a n = west k ∧
      ((freeAbove a k ∧ success (b,p) (150-4*k)) ∨
        ∃ m, nextBlock a k m ∧ lost (b,p) (4*(m-k)-3)) := by
  have bar : barred a := ⟨1,by decide,by decide,one⟩
  obtain ⟨k,lim,gate,outcome⟩ := classification pair0 clear0 blank0 w bar r trip len prior out
  have := rankBound r trip len prior out lim gate (by decide) one
  exact ⟨k,by omega,gate,outcome⟩

#print axioms first25
end LowGate
