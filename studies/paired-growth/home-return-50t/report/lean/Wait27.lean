import PairGate26
import Spacing24

/- Liam Welsh, December 2026. In any of the four orientations the moving
   passage at A can be replaced by a fixed arrival on the next site.
   All clocks below count complete trips from a specified home. -/
namespace SplitClock
open West Flow Paint Axis ReturnSpacing

structure Pair where
  x : Int
  y : Int
  k : Nat
  dir : k < 4
  parity : (x+y-(k:Int))%2=1
  away : 2 ≤ y

def dx (k : Nat) : Int := if k=1 then 1 else if k=3 then -1 else 0
def dy (k : Nat) : Int := if k=0 then 1 else if k=2 then -1 else 0
def P (g : Pair) : Pose := (g.x+dx g.k,g.y+dy g.k,g.k)
def Q (g : Pair) : Pose := (g.x-dx g.k,g.y-dy g.k,g.k)
def S (g : Pair) : Pose := (g.x-dx g.k,g.y-dy g.k,(g.k+2)%4)
def A (g : Pair) : Pose := (g.x,g.y,(g.k+1)%4)
def C (g : Pair) : Pose := (g.x,g.y,(g.k+3)%4)
def upper (g : Pair) (a : Board) := if left (val a (A g)) then A g else C g
def lower (g : Pair) (a : Board) := if left (val a (A g)) then C g else A g
def Equal (g : Pair) (a : Board) := val a (A g) = val a (Q g)
variable {a b c : Board} {g : Pair} {l : List Pose} {n m : Nat} {i : Label}

theorem geometry (g : Pair) (a : Board) :
    legal (upper g a) ∧ legal (lower g a) ∧ legal (S g) ∧ legal (Q g) ∧
    same (upper g a) (lower g a) ∧ upper g a ≠ lower g a ∧
    same (upper g a) (A g) ∧ same (Q g) (S g) ∧ Q g ≠ S g ∧
    F a (upper g a) = P g ∧ F a (lower g a) = S g ∧ P g ≠ H ∧ S g ≠ H := by
  rcases g with ⟨x,y,k,dir,parity,away⟩
  have opts : k=0 ∨ k=1 ∨ k=2 ∨ k=3 := by omega
  rcases opts with rfl|rfl|rfl|rfl <;>
    by_cases h : 1 ≤ a x y ∧ a x y ≤ 4 <;>
    simp [upper,lower,P,Q,A,C,S,dx,dy,left,val,F,nextPose,h,same,legal,H] <;> omega

/-- Every trip spends its common southward passage equally. -/
theorem balance (g : Pair) (r : Reach a H) (tr : Trip a b H l) :
    val b (A g) = (val a (A g) + MarkerPair.hit (P g) l + MarkerPair.hit (S g) l)%10 ∧
    val b (Q g) = (val a (Q g) + MarkerPair.hit (Q g) l + MarkerPair.hit (S g) l)%10 := by
  obtain ⟨u,v,s,q,e,h,m,j,w,pu,sv,hp,hs⟩ := geometry g a
  have uc := PairBounds.counting r tr u v e h
  have qc := PairBounds.counting r tr q s j w
  have up := MarkerPair.sameTrip r tr u pu hp
  have down := MarkerPair.sameTrip r tr v sv hs
  rw [atCell (b:=b) m,atCell (b:=a) m] at uc
  simpa only [PairBounds.visits,MarkerPair.hit,up,down,Nat.add_assoc] using And.intro uc qc

theorem equal_iff (r : Reach a H) (tr : Trip a b H l) (e : Equal g a) :
    Equal g b ↔ (P g ∈ l ↔ Q g ∈ l) := by
  obtain ⟨p,q⟩ := balance g r tr
  unfold Equal at *
  rw [p,q,e]
  unfold MarkerPair.hit
  by_cases x : P g ∈ l <;> by_cases y : Q g ∈ l <;> simp [x,y] <;> omega

/-- The digits agree exactly in the hypothesis. Equality modulo two
    already suffices for the two incoming edge labels to agree. -/
theorem sameLabel (g : Pair) (v : linked a i i) :
    i (P g) = i (Q g) ↔ val a (A g)%2 = val a (Q g)%2 := by
  obtain ⟨u,w,s,q,e,h,m,j,ne,pu,sv,_⟩ := geometry g a
  have x := v.2.1 _ _ u w e h
  have y := v.2.1 _ _ q s j ne
  rw [atCell (b:=a) m, v.1 _ u, v.1 _ w, pu,sv] at x
  cases a1 : i (P g) <;> cases b1 : i (S g) <;> cases c1 : i (Q g) <;>
    simp [a1,b1,c1] at x y ⊢ <;> omega

/-- Count trips that miss both passages separately from trips taking both. -/
inductive Waiting (g : Pair) (a : Board) : Nat → Nat → Board → Prop where
  | start : Waiting g a 0 0 a
  | absent {n m : Nat} {b c : Board} {l : List Pose} (prior : Waiting g a n m b)
      (tr : Trip b c H l) (ne : l≠[]) (off : P g ∉ l) (off' : Q g ∉ l) :
      Waiting g a (n+1) m c
  | shared {n m : Nat} {b c : Board} {l : List Pose} (prior : Waiting g a n m b)
      (tr : Trip b c H l) (ne : l≠[]) (both : P g ∈ l) (both' : Q g ∈ l) :
      Waiting g a n (m+1) c

theorem clock (r : Reach a H) (v : linked a i i) (e : Equal g a)
    (initial : i (P g)=i H) (run : Waiting g a n m b) :
    Reach b H ∧ Equal g b ∧ ∃ j, linked b j j ∧ (j (P g)=j H ↔ n%2=0) := by
  induction run with
  | start => exact ⟨r,e,i,v,by simp [initial]⟩
  | @absent n m b c l _ tr ne off off' ih =>
    obtain ⟨rb,eq,j,hj,phase⟩ := ih
    obtain ⟨k,hk,home,point⟩ := labelsAtEnd rb hj tr ne
    refine ⟨Earlier.realAt rb tr,(equal_iff rb tr eq).mpr (iff_of_false off off'),k,hk,?_⟩
    rw [home,point (P g),ite_eq_right off]
    cases p : j (P g) <;> cases h : j H <;> simp [p,h] at phase ⊢ <;> omega
  | @shared n m b c l _ tr ne both both' ih =>
    obtain ⟨rb,eq,j,hj,phase⟩ := ih
    obtain ⟨k,hk,home,point⟩ := labelsAtEnd rb hj tr ne
    refine ⟨Earlier.realAt rb tr,(equal_iff rb tr eq).mpr (iff_of_true both both'),k,hk,?_⟩
    rw [home,point (P g),ite_eq_left both]
    simpa using phase

/-- For the first split the number of intervening trips that missed
    both upward passages must be even, irrespective of the number of
    matched upward passages or the shape and duration of the walk. -/
theorem firstSplit (r : Reach a H) (v : linked a i i) (e : Equal g a)
    (initial : i (P g)=i H) (run : Waiting g a n m b)
    (tr : Trip b c H l) (split : ¬Equal g c) :
    n%2=0 ∧ (n+m+1)%2=(m+1)%2 := by
  obtain ⟨rb,eq,j,hj,phase⟩ := clock r v e initial run
  have lab := (sameLabel g hj).mpr (by rw [show val b (A g) = val b (Q g) from eq])
  have bad := mt (equal_iff rb tr eq).mpr split
  have earlier := (track hj tr).earlier
  have ev : j (P g)=j H := by
    by_cases p : P g ∈ l
    · exact (earlier _ p).2
    · have q : Q g ∈ l := by
        apply Classical.byContradiction
        intro no
        exact bad (iff_of_false p no)
      exact lab.trans (earlier _ q).2
  have n0 := phase.mp ev
  exact ⟨n0,by omega⟩

#print axioms equal_iff
#print axioms sameLabel
#print axioms firstSplit
end SplitClock
