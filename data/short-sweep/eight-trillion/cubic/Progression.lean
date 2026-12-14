import CubicClock
import Area
import Case14
import Case21
import Case27
import Case33
import Case39
import Case45
import Case51
import Case57
import Case63
import Case69
import Case75
import Case81
import Case87
import Case93
import Case99
import Case105
import Case111
import Case117

/-!
The full progression, including all direct small cases. The clock counts
completed departures. Head histories include the arrival at the stated
time. The reference is itself run from a blank board.
-/
namespace Cubic
open StripMotion StripGeometry

def delay (k : Nat) : Nat :=
  match k with
  | 3 => 256
  | 4 => 88
  | 5 => 76
  | 6 => 36
  | 7 | 8 => 24
  | _ => 0

def directRights (k : Nat) : Nat :=
  match k with
  | 3 => 676
  | 4 => 792
  | 5 => 966
  | 6 => 1170
  | 7 => 1408
  | 8 => 1680
  | _ => number k

theorem cubic (k : Nat) (h : 9≤k) : done (size k) (clock k) (number k) := by
  by_cases k20 : 20≤k
  · exact large k k20
  have range : k=9 ∨ k=10 ∨ k=11 ∨ k=12 ∨ k=13 ∨ k=14 ∨ k=15 ∨ k=16 ∨ k=17 ∨ k=18 ∨ k=19 := by omega
  rcases range with e|e|e|e|e|e|e|e|e|e|e <;> subst k
  · exact Case57.reached
  · exact Case63.reached
  · exact Case69.reached
  · exact Case75.reached
  · exact Case81.reached
  · exact Case87.reached
  · exact Case93.reached
  · exact Case99.reached
  · exact Case105.reached
  · exact Case111.reached
  · exact Case117.reached

theorem extended (k : Nat) (h : 3≤k) :
    done (size k) (clock k+delay k) (directRights k) := by
  by_cases late : 9≤k
  · have d : delay k=0 := by unfold delay;split <;> omega
    have r : directRights k=number k := by unfold directRights;split <;> first | rfl | omega
    rw [d,Nat.add_zero,r]
    exact cubic k late
  have range : k=3 ∨ k=4 ∨ k=5 ∨ k=6 ∨ k=7 ∨ k=8 := by omega
  rcases range with e|e|e|e|e|e <;> subst k
  · exact Case21.reached
  · exact Case27.reached
  · exact Case33.reached
  · exact Case39.reached
  · exact Case45.reached
  · exact Case51.reached

structure EastResult (n : Nat) (h : 10≤n) (t c : Nat) : Prop where
  prior : ∀ i,i<t → (physical n h i).head.loc.2<10
  first : (physical n h t).head=topPose
  rightTurns : rights (turns n) blank t=c
  initialArea : area n t=403
  exterior : ∀ z,outside z → (actual n t).tape z=(actual 14 2804).tape z
  poses : ∀ i,(physical n h (t+i)).head=(physical 14 (by decide) (2804+i)).head
  allCells : ∀ i z,seen n (t+i) z ↔ seen 14 (2804+i) z
  allAreas : ∀ i,area n (t+i)=area 14 (2804+i)
  notBounded : Frontiers (fun i=>(physical n h (t+i)).head.loc)
  leavesBoxes : Escapes (fun i=>(physical n h (t+i)).head.loc)

theorem eastResult {n t c : Nat} (h : 10≤n) (p : done n t c) :
    EastResult n h t c := by
  have a:=history p
  have q:=Case14.reached
  have b:=history q
  have ok:=compatible n h
  have u:=a.ready ok
  have f:=(East.opposite ok).frontiers u
  have g:=(East.witness ok).escaped u
  rw [cyclic] at f g
  refine ⟨?_,?_,?_,new_head p,?_,?_,transfer_support h (by decide) p q,
    transfer_area h (by decide) p q,?_,?_⟩
  · intro i lt
    rw [heads]
    exact p.choose_spec.1.bound i lt
  · rw [heads,a.head]
  · exact p.choose_spec.1.count
  · intro z hz
    rw [a.outside_eq z hz,b.outside_eq z hz]
  · intro i
    rw [heads,heads,transfer_heads h (by decide) p q]
  · simp only [heads,later_walk]; exact f
  · simp only [heads,later_walk]; exact g

theorem progression (k : Nat) (h : 9≤k) :
    EastResult (size k) (by unfold size;omega) (clock k) (number k) :=
  eastResult _ (cubic k h)

theorem earlier (k : Nat) (h : 3≤k) :
    EastResult (size k) (by unfold size;omega) (clock k+delay k) (directRights k) :=
  eastResult _ (extended k h)

end Cubic
#print axioms Cubic.cubic
#print axioms Cubic.extended
#print axioms Cubic.progression
#print axioms Cubic.earlier
