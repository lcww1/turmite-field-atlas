import EdgeTime
/- Two visits to the centre-line pair. The clock labels are checked
   independently on the finite fields. -/
namespace Centre
open West Flow Paint Axis Passage
variable {a : Board} {p : Pose}

theorem heading (r : Reach a p) (x : p.1=44) (y : p.2.1=0) : p=(44,0,2) := by
  rcases p with ⟨u,v,h⟩
  simp only at x y
  subst u;subst v
  have good := (colours r).1
  simp only [legal] at good
  rcases (show h=0 ∨ h=2 by omega) with e|e
  · subst h
    have := northAt r rfl
    omega
  · rw [e]

theorem first (r : Reach a p) (x : p.1=44) (y : p.2.1=0) (read : a 44 0=0) :
    F a p=(43,0,3) ∧ update a p 44 0=1 := by
  rw [heading r x y]
  simp [F,update,put,val,nextPose,read]

theorem second (r : Reach a p) (x : p.1=44) (y : p.2.1=0)
    (in0 : a 44 0=1) (in1 : a 44 (-1)=1) (out0 : a 45 0=0) (out1 : a 45 (-1)=0) :
    play a p 4 = ([((44,0,2),1),((45,0,1),0),((45,-1,2),0),((44,-1,3),1)],(44,-2,2)) := by
  rw [heading r x y]
  simp [play,put,nextPose,in0,in1,out0,out1]
#print axioms heading
#print axioms second
end Centre
