import Closure
namespace Barrier
open West Paint
/- The final four reads of the full centre pass are irrelevant to
   first contact. In particular no assumption is needed at (42,1). -/
theorem centrePrefix (b : Board) (u : b 42 2=3) (v : b 43 2=3)
    (w : b 43 3=8) (x : b 44 3=8) (y : b 44 2=9)
    (z : b 43 1=1) (c : b 44 1=7) (d : b 44 0=6) :
    play b (42,2,2) 9 = ([((42,2,2),3),((43,2,1),3),((43,3,0),8),
       ((44,3,1),8),((44,2,2),9),((43,2,3),4),((43,1,2),1),((44,1,1),7),
       ((44,0,2),6)],(43,0,3)) := by
  simp [play,put,nextPose,u,v,w,x,y,z,c,d]
#print axioms centrePrefix
end Barrier
