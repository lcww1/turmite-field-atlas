import West
/- Read the actual board on entry. The two flanks need only have
   the specified turns when chosen. The centre digits determine
   both the side and whether the route exits at the same pose. -/
namespace SideChoice
open West
def P : Pose := (41,1,2)
def Q : Pose := (41,-1,2)
def L (c : Nat) := 1 ≤ c ∧ c ≤ 4
variable {b : Board}

theorem west (top : ¬ L (b 41 1)) (low : ¬ L (b 41 0))
    (u : L (b 40 1)) (v : L (b 40 0)) :
    play b P 4 =
     ([((41,1,2),b 41 1),((40,1,3),b 40 1),((40,0,2),b 40 0),((41,0,1),b 41 0)],Q) := by
  unfold L at *
  simp [play,P,Q,nextPose,put,top,low,u,v]
theorem east (top : L (b 41 1)) (low : L (b 41 0))
    (u : ¬ L (b 42 1)) (v : ¬ L (b 42 0)) :
    play b P 4 =
     ([((41,1,2),b 41 1),((42,1,1),b 42 1),((42,0,2),b 42 0),((41,0,3),b 41 0)],Q) := by
  unfold L at *
  simp [play,P,Q,nextPose,put,top,low,u,v]

theorem mismatch (m : ¬(L (b 41 1) ↔ L (b 41 0)))
    (flank : (L (b 41 1) → ¬L (b 42 1) ∧ ¬L (b 42 0)) ∧
      (¬L (b 41 1) → L (b 40 1) ∧ L (b 40 0))) :
    (play b P 4).2 = (41,1,0) := by
  by_cases h : L (b 41 1)
  · have other : ¬L (b 41 0) := fun e => m (iff_of_true h e)
    obtain ⟨x,y⟩ := flank.1 h
    unfold L at *
    simp [play,P,nextPose,put,h,other,x,y]
  · have other : L (b 41 0) := by unfold L at *;omega
    obtain ⟨x,y⟩ := flank.2 h
    unfold L at *
    simp [play,P,nextPose,put,h,other,x,y]
#print axioms west
#print axioms east
#print axioms mismatch
end SideChoice
