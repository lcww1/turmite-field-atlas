import Barrier
/- The same five reads closed both candidate circuits, at different
   translations and with different intervening right digits. -/
namespace Barrier
open West Paint Passage

theorem closingPass (b : Board) (x y : Int) (d e f : Nat)
    (a : b x y=3) (u : b (x+1) y=d) (v : b (x+1) (y-1)=e) (w : b x (y-1)=f)
    (r : ¬left d) (s : ¬left e) (t : ¬left f) :
    play b (x,y,2) 5 =
      ([((x,y,2),3),((x+1,y,1),d),((x+1,y-1,2),e),((x,y-1,3),f),((x,y,0),4)],
       (x-1,y,3)) := by
  unfold left at r s t
  have l : x≠x+1 := by omega
  have h : y-1≠y := by omega
  simp [play,nextPose,put,l,l.symm,h,h.symm,a,u,v,w,r,s,t]

theorem createsUpper (b : Board) (u : b 40 8=3) (v : b 41 8=8)
    (w : b 41 7=0) (x : b 40 7=7) (a : b 42 6=9) (c : b 41 6=1)
    (d : b 41 5=5) (e : b 40 5=7) (f : b 40 6=8) (g : b 42 7=8) :
    intact (walk (b,(40,8,2)) 5).1 upper := by
  simp [intact,upper,walk,tick,update,F,val,put,nextPose,u,v,w,x,a,c,d,e,f,g,want,left]
#print axioms closingPass
#print axioms createsUpper
end Barrier
