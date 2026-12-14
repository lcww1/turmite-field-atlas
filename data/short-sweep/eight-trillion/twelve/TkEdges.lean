import TkLattice
import TkTables
/-!
Endpoint checks use only elementary arithmetic. Heights count every
departure, while the terminal head has not yet departed.
-/
namespace Blank12
open StripMotion StripGeometry
set_option maxRecDepth 100000
set_option maxHeartbeats 80000000

theorem Image.head {a : State Nat} {p : Code} (m : Image a p)
    {z : Cell} (inside : frame.Inside z) (north : p.2=32*frame.slot z) :
    a.head=⟨z,(0,1)⟩ := by
  obtain ⟨pos,⟨d,hd,e,f⟩,_⟩:=m
  have same:=frame.separate pos inside (by omega)
  have dd:d=0:=by omega
  cases h:a.head with
  | mk l w =>
    rw [h] at same e
    simp only at same e
    subst l w d
    rfl

def safe (p : Code) (y : Int) : Bool :=
  frame.cells.all fun z=>
    (decide (inside z) && decide (z.2<y)) || decide (digit p.1 (frame.slot z)=0)

theorem valid {p : Code} {y : Int} (h : safe p y=true) :
    Valid p.1 ∧ ∀ z,0<decode p.1 z→z.2<y := by
  have both (z : Cell) (hz : frame.Inside z) (used : 0<digit p.1 (frame.slot z)) :
      inside z ∧ z.2<y := by
    have q:=List.all_eq_true.mp h z (frame.covers hz)
    simp only [Bool.and_eq_true,Bool.or_eq_true,decide_eq_true_eq] at q
    exact q.resolve_right (by omega)
  refine ⟨fun z hz a=>(both z hz a).1,?_⟩
  intro z e
  unfold decode at e
  split at e
  · rename_i h
    exact (both z h e).2
  · omega

def align (p : Code) :=
  frame.cells.all fun z=> !Twelve.band.keep z ||
    decide (digit p.1 (frame.slot z)=(Twelve.s0.inflate frame).tape z)

theorem ready {a : State Nat} {p : Code} (m : Image a p)
    (north : p.2=270944) (ok : align p=true) :
    (Twelve.witness compatible).Ready 0 0 a := by
  refine ⟨⟨?_,?_⟩,?_⟩
  · rw [m.head (z:=(-40,44)) (by decide) (by rw [north]; decide)]
    rfl
  · intro z hz y hy
    rw [Twelve.layout.stretch_zero] at hy
    subst y
    have pos:=Twelve.band.bounded hz
    have agree:=List.all_eq_true.mp ok z (frame.covers pos.1)
    change Twelve.band.keep z=true at hz
    simp only [hz,Bool.not_true,Bool.false_or,decide_eq_true_eq] at agree
    rw [m.2.2]
    have h:frame.Inside z:=pos.1
    simp only [decode,h,ite_true]
    exact agree
  · intro z hz
    have ext:=Twelve.layout.beyond_zero.mp hz
    have off : ¬frame.Inside z := by
      change Twelve.layout.Exterior 6 z at ext
      simp only [Twelve.layout,twelve,Plan.Exterior] at ext
      simp only [frame,Twelve.frame,Panel.Inside]
      omega
    rw [m.2.2]
    simp only [decode,off,ite_false]
    rfl

namespace Checks
open Tables
theorem originSafe : safe origin 31=true := by decide +kernel
theorem preSafe : safe pre 39=true := by decide +kernel
theorem fortySafe : safe forty 40=true := by decide +kernel
theorem fortyOneSafe : safe fortyOne 41=true := by decide +kernel
theorem fortyTwoSafe : safe fortyTwo 42=true := by decide +kernel
theorem fortyThreeSafe : safe fortyThree 43=true := by decide +kernel
theorem edgeSafe : safe edge 44=true := by decide +kernel
theorem matchBand : align edge=true := by decide +kernel
theorem finalCentre : decode edge.1 (0,0)=431626 := by decide +kernel
theorem priorCentre : decode origin.1 (0,0)=431625 := by decide +kernel
end Checks
end Blank12
#print axioms Blank12.ready
#print axioms Blank12.Checks.matchBand
