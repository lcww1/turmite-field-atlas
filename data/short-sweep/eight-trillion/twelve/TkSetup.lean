import TkVisits
/-! The concrete replay needs to discharge exactly seven physical checkpoints. -/
namespace Blank12
open StripMotion StripGeometry
open Cubic (newAt discoveries discoveries_add ceiling)

def arrival := 17582860
def lastOrigin := 17565564
abbrev witness := Twelve.witness compatible

structure Input : Prop where
  o : Done start lastOrigin Tables.origin
  c39 : Done start 17576338 Tables.pre
  c40 : Done start 17577588 Tables.forty
  c41 : Done start 17578854 Tables.fortyOne
  c42 : Done start 17580160 Tables.fortyTwo
  c43 : Done start 17581490 Tables.fortyThree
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

theorem row39 : Rise 17576338 (-37) 39 6060 :=
  first h.c39 (by decide) Checks.preSafe (by decide) (by decide +kernel) Checks.count39

theorem row40 : Rise 17577588 (-36) 40 6380 :=
  first h.c40 (by decide) Checks.fortySafe (by decide) (by decide +kernel) Checks.count40

theorem row41 : Rise 17578854 (-39) 41 6704 :=
  first h.c41 (by decide) Checks.fortyOneSafe (by decide) (by decide +kernel) Checks.count41

theorem row42 : Rise 17580160 (-38) 42 7036 :=
  first h.c42 (by decide) Checks.fortyTwoSafe (by decide) (by decide +kernel) Checks.count42

theorem row43 : Rise 17581490 (-41) 43 7376 :=
  first h.c43 (by decide) Checks.fortyThreeSafe (by decide) (by decide +kernel) Checks.count43

theorem base44 : Rise arrival (-40) 44 7724 :=
  first h.e (by decide) Checks.edgeSafe (by decide) (by decide +kernel) Checks.count44

theorem prepared : witness.Ready 0 0 (actual arrival) :=
  ready (endpoint h.e (by decide) (valid Checks.edgeSafe).1) (by decide +kernel) Checks.matchBand

theorem centre :
    (physical lastOrigin).head=tip 0 0 ∧
    (actual lastOrigin).tape (0,0)=431625 ∧
    (actual arrival).tape (0,0)=431626 := by
  have p:=endpoint h.o (by decide) (valid Checks.originSafe).1
  have e:=endpoint h.e (by decide) (valid Checks.edgeSafe).1
  rw [heads,p.2.2,e.2.2]
  exact ⟨p.head (z:=(0,0)) (by decide) (by decide +kernel),Checks.priorCentre,
    Checks.finalCentre⟩

end Input
end Blank12
#print axioms Blank12.Input.prepared
#print axioms Blank12.Input.centre
