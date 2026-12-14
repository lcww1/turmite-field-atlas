import Visits
/-! The concrete replay needs to discharge exactly five physical checkpoints. -/
namespace Blank16
open StripMotion StripGeometry
open Cubic (newAt discoveries discoveries_add ceiling)

def arrival := 124255940
def lastOrigin := 124245760
abbrev witness := Sixteen.witness compatible

structure Input : Prop where
  o : Done start lastOrigin Tables.origin
  p : Done start 124253146 Tables.pre
  a : Done start 124254056 Tables.thirty
  b : Done start 124254974 Tables.thirtyOne
  e : Done start arrival Tables.edge

def tip (x y : Int) : Pose := ⟨(x,y),(0,1)⟩

structure Rise (t : Nat) (x h : Int) (d : Nat) : Prop where
  lower : Within (raw rule.cyclic) (ceiling h) blank t
  pose : (actual t).head=tip x h
  count : departed t=d

variable {t d : Nat} {x y : Int}

theorem Rise.fresh (e : Rise t x y d) : (actual t).tape (actual t).head.loc=0 := by
  by_cases h:0<(actual t).tape (actual t).head.loc
  · obtain ⟨i,lt,eq⟩:=(seen _ _).mp h
    have below : (actual i).head.loc.2<y:=e.lower i lt
    rw [heads] at eq
    rw [eq,e.pose] at below
    exact False.elim (Int.lt_irrefl _ below)
  · omega

theorem Rise.total (e : Rise t x y d) : area t=d+1 := by
  simp [area,e.count,newAt,e.fresh]

theorem Rise.more {r : Nat} {x' y' : Int} {d' : Nat}
    (e : Rise t x y d) (higher : y<y')
    (pass : Within (raw rule.cyclic) (ceiling y') (actual t) r)
    (pose : (run (raw rule.cyclic) (actual t) r).head=tip x' y')
    (gain : discoveries rule.cyclic (actual t) r=d') :
    Rise (t+r) x' y' (d+d') := by
  refine ⟨?_,?_,?_⟩
  · exact (e.lower.weaken (B:=ceiling y') (fun _ a=>Int.lt_trans a higher)).concat pass
  · unfold actual
    rw [run_add]
    exact pose
  · rw [←e.count,←gain]
    exact discoveries_add _ _ _ _

theorem first {p : Code} (ok : Done start t p) (ht : t<base) (low : safe p y=true)
    (inFrame : frame.Inside (x,y)) (north : p.2=32*frame.slot (x,y))
    (number : (slots p).length=d) : Rise t x y d := by
  have image:=endpoint ok ht (valid low).1
  refine ⟨?_,image.head inFrame north,(checked image).trans number⟩
  intro i lt
  have present:=(seen t (actual i).head.loc).mpr ⟨i,lt,by rw [heads]⟩
  rw [image.2.2] at present
  exact (valid low).2 _ present

namespace Input
variable (h : Input)
include h

theorem before : Rise 124253146 (-23) 29 3159 :=
  first h.p (by decide) Checks.preSafe (by decide) (by decide +kernel) Checks.count29

theorem thirty : Rise 124254056 (-26) 30 3399 :=
  first h.a (by decide) Checks.thirtySafe (by decide) (by decide +kernel) Checks.count30

theorem thirtyOne : Rise 124254974 (-25) 31 3631 :=
  first h.b (by decide) Checks.thirtyOneSafe (by decide) (by decide +kernel) Checks.count31

theorem base32 : Rise arrival (-28) 32 3883 :=
  first h.e (by decide) Checks.edgeSafe (by decide) (by decide +kernel) Checks.count32

theorem prepared : witness.Ready 0 0 (actual arrival) :=
  ready (endpoint h.e (by decide) (valid Checks.edgeSafe).1) (by decide +kernel) Checks.matchBand

theorem centre :
    (physical lastOrigin).head=tip 0 0 ∧
    (actual lastOrigin).tape (0,0)=10412132 ∧
    (actual arrival).tape (0,0)=10412133 := by
  have p:=endpoint h.o (by decide) (valid Checks.originSafe).1
  have e:=endpoint h.e (by decide) (valid Checks.edgeSafe).1
  rw [heads,p.2.2,e.2.2]
  exact ⟨p.head (z:=(0,0)) (by decide) (by decide +kernel),Checks.priorCentre,
    Checks.finalCentre⟩

end Input
end Blank16
#print axioms Blank16.Input.prepared
#print axioms Blank16.Input.centre
