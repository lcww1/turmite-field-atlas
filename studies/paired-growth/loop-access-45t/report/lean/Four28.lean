import Separation28
/- Liam Welsh, 25 December 2026. A four-step local obstruction at
   any orientation. The two intermediate arrivals are selected by
   the frozen turns at the board in question. -/
namespace Four28
open West Flow Paint Axis SplitClock Separation28 Survival
variable {g : Pair} {a b : Board} {l : List Pose}

def four (g : Pair) (u v w z : Nat) :=
  nextPose (nextPose (nextPose (nextPose (Q g) u) v) w) z

set_option maxHeartbeats 4000000 in
theorem directions (g : Pair) (u v w z : Nat) :
    four g u v w z = P g ↔
    ((left v ↔ ¬left u) ∧ (left w ↔ ¬left u)) ∧ (left z ↔ left u) := by
  rcases g with ⟨x,y,k,dir,parity,away⟩
  have opts : k=0 ∨ k=1 ∨ k=2 ∨ k=3 := by omega
  rcases opts with rfl|rfl|rfl|rfl <;>
    by_cases hu : 1 ≤ u ∧ u ≤ 4 <;> by_cases hv : 1 ≤ v ∧ v ≤ 4 <;>
    by_cases hw : 1 ≤ w ∧ w ≤ 4 <;> by_cases hz : 1 ≤ z ∧ z ≤ 4 <;>
    simp [four,P,Q,dx,dy,nextPose,left,hu,hv,hw,hz] <;> omega

theorem middle (g : Pair) (u v w : Nat)
    (h : left v ↔ ¬left u) (i : left w ↔ ¬left u) :
    same (nextPose (nextPose (nextPose (Q g) u) v) w) (A g) ∧
    nextPose (Q g) u ≠ H ∧ nextPose (nextPose (Q g) u) v ≠ H ∧
    nextPose (nextPose (nextPose (Q g) u) v) w ≠ H := by
  rcases g with ⟨x,y,k,dir,parity,away⟩
  have opts : k=0 ∨ k=1 ∨ k=2 ∨ k=3 := by omega
  unfold left at h i
  rcases opts with rfl|rfl|rfl|rfl <;>
    by_cases hu : 1 ≤ u ∧ u ≤ 4 <;>
    simp [same,Q,A,H,dx,dy,nextPose,h,i,hu] <;> omega

def U (a : Board) (g : Pair) := F a (Q g)
def V (a : Board) (g : Pair) := F a (U a g)
def W (a : Board) (g : Pair) := F a (V a g)
def opposite (a : Board) (g : Pair) :=
  (left (val a (U a g)) ↔ ¬left (val a (Q g))) ∧
  (left (val a (V a g)) ↔ ¬left (val a (Q g)))

/-- At equal digits only the two intermediate turns have to be checked. -/
theorem short_iff (eq : Equal g a) : F a (W a g) = P g ↔ opposite a g := by
  have dir := directions g (val a (Q g)) (val a (U a g)) (val a (V a g)) (val a (W a g))
  change F a (W a g) = P g ↔ opposite a g ∧ _ at dir
  constructor
  · exact fun k => (dir.mp k).1
  · intro ok
    apply dir.mpr
    have cell : same (W a g) (A g) := (middle g _ _ _ ok.1 ok.2).1
    exact ⟨ok,by rw [atCell (b:=a) cell, show val a (A g) = val a (Q g) from eq]⟩

/-- These two local opposite turns ensure equality through the next
    complete trip, regardless of all writes elsewhere. -/
theorem holds (r : Reach a H) (trip : Trip a b H l) (eq : Equal g a)
    (ok : opposite a g) : Equal g b := by
  have qq := (geometry g a).2.2.2.1
  have uu : legal (U a g) := Paint.valid _ _ qq
  have vv : legal (V a g) := Paint.valid _ _ uu
  have ww : legal (W a g) := Paint.valid _ _ vv
  have n := middle g _ _ _ ok.1 ok.2
  have nP := (geometry g a).2.2.2.2.2.2.2.2.2.2.2.1
  have u := MarkerPair.sameTrip r trip qq rfl n.2.1
  have v := MarkerPair.sameTrip r trip uu rfl n.2.2.1
  have w := MarkerPair.sameTrip r trip vv rfl n.2.2.2
  have p := MarkerPair.sameTrip r trip ww ((short_iff eq).mpr ok) nP
  exact (equal_iff r trip eq).mpr (u.trans (v.trans (w.trans p))).symm

/-- Even after a separation the digits still agree. Thus the detour
    can no longer be present on the new home board, on either flank. -/
theorem lost (r : Reach a H) (trip : Trip a b H l) (eq : Equal g a)
    (old : Shared a g) (off : Separate b g) : ¬opposite b g := by
  intro ok
  have eq' := stillEqual r trip eq old
  have end4 := (short_iff eq').mpr ok
  apply off.2
  refine ⟨[Q g,U b g,V b g,W b g],?_⟩
  rw [←end4]
  exact .step (.step (.step (.step (.nil _))))

#print axioms directions
#print axioms short_iff
#print axioms holds
#print axioms lost
end Four28
