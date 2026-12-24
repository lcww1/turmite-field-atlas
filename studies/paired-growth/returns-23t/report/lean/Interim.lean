import FirstCentreCut
/- A closed projection at an intermediate time can contain the forbidden
   northbound axis pose. The corresponding home field cannot retain that
   entire route. This is weaker than permanent exclusion of a marker. -/
namespace Interim
open West Flow Paint Axis
variable {a b : Board} {n i : Nat} {x : Int}

theorem cannotPersist (r : Reach a H) (bad : orbit b n = (x,0,0)) (away : x ≠ 0)
    (first : ∀ j, 0<j → j<n → orbit b j≠H) :
    ¬(∀ j<n, F a (orbit b j)=F b (orbit b j)) := by
  intro h
  have samePath (j : Nat) (le : j≤n) : orbit a j=orbit b j := by
    induction j with
    | zero => rfl
    | succ j ih => rw [orbit,orbit,ih (by omega),h _ (by omega)]
  obtain ⟨c,l,tr,_⟩ := HomeAccess.build (a:=a) (n:=n) r (by
    intro j pos lt;rw [samePath _ (by omega)];exact first j pos lt)
  exact away (northAt (Earlier.realAt r tr) ((samePath _ (by omega)).trans bad))

theorem upper47 (a : Board) (p : a 47 2=0) (q : a 47 1=8) (w : a 46 1=4) :
    play a (47,2,1) 3 = ([((47,2,1),0),((47,1,2),8),((46,1,3),4)],(46,0,2)) := by
  simp [play,put,nextPose,p,q,w]
theorem lower47 (a : Board) (p : a 47 (-3)=0) (q : a 46 (-3)=8) (w : a 46 (-2)=4) :
    play a (47,-3,2) 3 = ([((47,-3,2),0),((46,-3,3),8),((46,-2,0),4)],(45,-2,3)) := by
  simp [play,put,nextPose,p,q,w]
theorem upper46 (a : Board) (p : a 46 2=0) (q : a 45 2=4) :
    play a (46,2,2) 2 = ([((46,2,2),0),((45,2,3),4)],(45,1,2)) := by
  simp [play,put,nextPose,p,q]
theorem lower46 (a : Board) (p : a 46 (-3)=0) (q : a 46 (-4)=0)
    (w : a 45 (-4)=8) (z : a 45 (-3)=4) :
    play a (46,-3,1) 4 =
      ([((46,-3,1),0),((46,-4,2),0),((45,-4,3),8),((45,-3,0),4)],(44,-3,3)) := by
  simp [play,put,nextPose,p,q,w,z]
#print axioms cannotPersist
#print axioms upper47
#print axioms lower47
#print axioms upper46
#print axioms lower46
end Interim
