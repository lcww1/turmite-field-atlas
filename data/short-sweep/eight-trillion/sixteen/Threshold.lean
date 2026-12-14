import Split
import Corners
/-!
Comparison with one quarter over every integer time, including the
intervals between successive northern arrivals.
-/
namespace Blank16.Transition

def core (j : Nat) := arrival+evenTime j
def rise (j : Nat) := core j+1735+112*j
def fall (j : Nat) := core j+1745+112*j
def offsetAt (j : Nat) : Int := 52*j-124240408

theorem order (j : Nat) :
    core j ≤ rise j ∧ rise j < fall j ∧ fall j < core (j+1) := by
  have diff : core (j+1)=core j+2012+128*j := by unfold core evenTime;grind
  unfold rise fall
  omega

structure Waves (j : Nat) : Prop where
  entire : Window (core j) (core (j+1)) (offsetAt j-2) (offsetAt j+56)
  before : ∀ t,core j≤t→t<rise j→score t≤offsetAt j+32
  up : offsetAt j+33≤score (rise j)
  down : score (fall j)≤offsetAt j+32
  after : ∀ t,fall j<t→t<core (j+1)→offsetAt j+33≤score t

theorem waves (h : Input) (j : Nat) : Waves j := by
  have start : prior (core j)=offsetAt j+0 := by
    unfold prior core
    rw [(h.both j).1.count]
    unfold evenTime evenSize arrival offsetAt
    simp only [Int.natCast_add,Int.natCast_mul]
    grind
  obtain ⟨a,b,w0⟩:=stage0.launch (h.aligned j) start
    (show core j+l0 j=rise j by unfold l0 rise;omega)
  obtain ⟨a,b,w1⟩:=stage1.launch a b (r:=rise j+1) rfl
  obtain ⟨a,b,w2⟩:=stage2.launch a b
    (show rise j+1+l2 j=fall j by unfold l2 rise fall;omega)
  obtain ⟨a,b,w3⟩:=stage3.launch a b (r:=fall j+1) rfl
  obtain ⟨_,_,w4⟩:=stage4.launch a b
    (show fall j+1+l4 j=core (j+1) by unfold l4 fall core evenTime;grind)
  refine ⟨?_,fun t a b=>(w0 t a b).2,(w1 _ (Nat.le_refl _) (by omega)).1,
    (w3 _ (Nat.le_refl _) (by omega)).2,fun t a b=>(w4 t a b).1⟩
  intro t lo hi
  by_cases y:t<rise j
  · have:=w0 t lo y;omega
  by_cases x:t=rise j
  · have:=w1 t (by omega) (by omega);omega
  by_cases y:t<fall j
  · have:=w2 t (by omega) y;omega
  by_cases x:t=fall j
  · have:=w3 t (by omega) (by omega);omega
  have:=w4 t (by omega) hi;omega

def index := 2389238
def threshold := 365346372209171
def finalLow := 365346372209181

theorem first : rise index=threshold := by decide +kernel
theorem last : fall index=finalLow := by decide +kernel

theorem starts (h : Input) (t : Nat) (lo : arrival≤t) (hi : t<threshold) :
    4*area t≤t := by
  obtain ⟨j,a,b⟩:=witness.index 0 0 (t-arrival)
  rw [elapsed] at a b
  have e:core j≤t:=by unfold core;omega
  have f:t<core (j+1):=by unfold core;omega
  obtain ⟨w,g,_,_,_⟩:=waves h j
  by_cases u:j<index
  · have p:=w t e f
    unfold score offsetAt at p
    unfold index at u
    omega
  by_cases u:j=index
  · subst j
    rw [←first] at hi
    have p:=g t e hi
    unfold score offsetAt index at p
    omega
  · have p:=increasing_clock (j:=index+1) (k:=j) (by omega)
    have q:core (index+1)≤core j:=by unfold core;omega
    have r:=order index
    rw [←first] at hi
    omega

theorem ends (h : Input) (t : Nat) (hi : finalLow<t) : t<4*area t := by
  have lo : arrival≤t := by unfold arrival finalLow at *;omega
  obtain ⟨j,a,b⟩:=witness.index 0 0 (t-arrival)
  rw [elapsed] at a b
  have e:core j≤t:=by unfold core;omega
  have f:t<core (j+1):=by unfold core;omega
  obtain ⟨w,_,_,_,g⟩:=waves h j
  by_cases u:index<j
  · have p:=w t e f
    unfold score offsetAt at p
    unfold index at u
    omega
  by_cases u:j=index
  · subst j
    rw [←last] at hi
    have p:=g t hi f
    unfold score offsetAt index at p
    omega
  · have p:=increasing_clock (j:=j+1) (k:=index) (by omega)
    have q:core (j+1)≤core index:=by unfold core;omega
    have r:=order index
    rw [←last] at hi
    omega

structure Comparison : Prop where
  prior : ∀ t,arrival≤t→t<threshold→4*area t≤t
  atFirst : threshold<4*area threshold
  atLast : 4*area finalLow≤finalLow
  later : ∀ t,finalLow<t→t<4*area t

theorem comparison (h : Input) : Comparison := by
  obtain ⟨_,_,a,b,_⟩:=waves h index
  rw [first] at a
  rw [last] at b
  unfold offsetAt score index at a b
  exact ⟨starts h,by omega,by omega,ends h⟩

end Blank16.Transition
#print axioms Blank16.Transition.comparison
