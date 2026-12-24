import CentrePrefix

/- Retrospective generalisation after the first phase-4 centre read.
   The original and measured digit strings are separate instances. -/
namespace Barrier
open West
set_option maxRecDepth 8000
set_option maxHeartbeats 3000000

theorem centreTurns (b : Board) (m n : Nat)
    (rm : ¬ (1 ≤ m ∧ m ≤ 4)) (rn : ¬ (1 ≤ n ∧ n ≤ 4))
    (u : b 42 2=3) (v : b 43 2=3)
    (w : b 43 3=m) (x : b 44 3=8) (y : b 44 2=9)
    (z : b 43 1=1) (a : b 42 1=n) (c : b 44 1=7)
    (d : b 44 0=6) (g : b 43 0=0) :
    play b (42,2,2) 13 = ([((42,2,2),3),((43,2,1),3),((43,3,0),m),
       ((44,3,1),8),((44,2,2),9),((43,2,3),4),((43,1,2),1),((44,1,1),7),
       ((44,0,2),6),((43,0,3),0),((43,1,0),2),((42,1,3),n),((42,2,0),4)],
       (41,2,3)) := by
  simp [play,put,nextPose,u,v,w,x,y,z,a,c,d,g,rm,rn]

#print axioms centreTurns
end Barrier
