import Earlier
/- Local consequences at the two candidate sites. A closed circuit present
   at departure excludes all its incoming poses for that entire trip.
   Use frozenStep so intermediate edits need no stability assumption. -/
namespace Barrier
open West Flow Paint Axis Passage
variable {a b : Board} {p : Pose} {l : List Pose}
def lower : List Pose := [(42,2,2),(41,2,3),(41,3,0),(42,3,1)]
def upper : List Pose := [(42,6,2),(41,6,3),(41,5,2),(40,5,3),(40,6,0),(41,6,1),
    (41,7,0),(40,7,3),(40,8,0),(41,8,1),(41,7,2),(42,7,1)]
def want (q : Pose) := if q.1=41 ∧ (q.2.1=6 ∨ q.2.1=7) then 1 else 5
def intact (a : Board) (s : List Pose) := ∀ q∈s, left (val a q) ↔ left (want q)
local instance (q : Pose) : Decidable (legal q) := by unfold legal;infer_instance
theorem cycles : ∀ s ∈ [lower,upper], H∉s ∧
    ∀ t∈s, ∃ q∈s, legal q ∧ nextPose q (want q)=t := by decide +kernel

theorem excluded {s : List Pose} (which : s ∈ [lower,upper]) (ok : intact a s)
    (r : Reach a H) (tr : Trip a b p l) : p∉s := by
  obtain ⟨out,closed⟩ := cycles _ which
  induction tr with
  | beginTrip => exact out
  | @next c v k tr more ih =>
    rw [frozenStep r tr more]
    intro enter
    obtain ⟨q,mem,leg,e⟩ := closed _ enter
    have eq : F a q = F a v := (keep q (ok q mem)).trans e
    exact ih ((inject a leg (colours (Earlier.realAt r tr)).1 eq) ▸ mem)

theorem creates (b : Board) (u : b 41 3=3) (v : b 42 3=5)
    (w : b 42 2=9) (x : b 41 2=9) :
    play b (41,3,2) 5 = ([((41,3,2),3),((42,3,1),5),((42,2,2),9),
                           ((41,2,3),9),((41,3,0),4)],(40,3,3)) ∧
    intact (walk (b,(41,3,2)) 5).1 lower := by
  constructor
  · simp [play,put,nextPose,u,v,w,x]
  · simp [intact,lower,walk,tick,update,F,val,put,nextPose,u,v,w,x,want,left]

set_option maxRecDepth 8000
set_option maxHeartbeats 3000000
theorem firstPass (b : Board) (u : b 42 2=1) (v : b 43 2=1)
    (w : b 43 3=7) (x : b 44 3=7) (y : b 44 2=8)
    (z : b 43 1=0) (a : b 42 1=5) :
    play b (42,2,2) 9 = ([((42,2,2),1),((43,2,1),1),((43,3,0),7),
       ((44,3,1),7),((44,2,2),8),((43,2,3),2),((43,1,2),0),
       ((42,1,3),5),((42,2,0),2)],(41,2,3)) := by
  simp [play,put,nextPose,u,v,w,x,y,z,a]

theorem centrePass (b : Board) (u : b 42 2=3) (v : b 43 2=3)
    (w : b 43 3=8) (x : b 44 3=8) (y : b 44 2=9)
    (z : b 43 1=1) (a : b 42 1=6) (c : b 44 1=7)
    (d : b 44 0=6) (g : b 43 0=0) :
    play b (42,2,2) 13 = ([((42,2,2),3),((43,2,1),3),((43,3,0),8),
       ((44,3,1),8),((44,2,2),9),((43,2,3),4),((43,1,2),1),((44,1,1),7),
       ((44,0,2),6),((43,0,3),0),((43,1,0),2),((42,1,3),6),((42,2,0),4)],
       (41,2,3)) := by
  simp [play,put,nextPose,u,v,w,x,y,z,a,c,d,g]
#print axioms excluded
#print axioms creates
#print axioms firstPass
#print axioms centrePass
end Barrier
