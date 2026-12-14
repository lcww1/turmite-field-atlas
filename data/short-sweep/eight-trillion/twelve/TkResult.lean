import TkBoxChecks
import TkCrossings
/-!
The complete list of conclusions. The finite input consists solely of
the exact endpoints of the packed counter computation. No premise
about an eventual regime enters the deduction.
-/
namespace Blank12
open StripMotion StripGeometry

def Highway (x : Path) :=
  ∃ (d t : Nat) (v : Cell),0<d ∧ ∀ i,t≤i→x (i+d)=add (x i) v

theorem finite_prefix (x : Path) (t : Nat) :
    ∃ m : Int, ∀ i,i<t→ -m≤(x i).1 ∧ (x i).1≤m := by
  induction t with
  | zero => exact ⟨0,fun i lt=>by omega⟩
  | succ t ih =>
    obtain ⟨m,h⟩:=ih
    refine ⟨max m ((x t).1.natAbs:Int),?_⟩
    intro i lt
    by_cases e:i=t
    · subst i;omega
    · have:=h i (by omega);omega

theorem excluded {x : Path} (e : Frontiers x) : ¬ Highway x := by
  rintro ⟨d,t,v,pos,period⟩
  obtain ⟨m,h⟩:=finite_prefix x (t+d)
  have bound (i : Nat) :
      (0≤v.1→ -m≤(x i).1) ∧ (v.1≤0→(x i).1≤m) := by
    induction i using Nat.strongRecOn with
    | ind i ih =>
      by_cases f:i<t+d
      · have:=h i f;omega
      have b:=ih (i-d) (by omega)
      have p:=period (i-d) (by omega)
      rw [Nat.sub_add_cancel (by omega)] at p
      rw [p]
      simp only [add]
      omega
  obtain ⟨i,j,lo,_,hi,_⟩:=e m
  have:=bound i
  have:=bound j
  omega

def path : Path := fun i=>(physical i).head.loc

theorem Input.noHighway (h : Input) : ¬ Highway path := by
  apply excluded
  intro m
  obtain ⟨i,j,p⟩:=h.frontiers m
  exact ⟨arrival+i,arrival+j,p⟩

structure Result : Prop where
  allRows : ∀ y,40≤y→First y
  earlier : (∀ i,i<17576338→(physical i).head.loc.2<39) ∧
    (physical 17576338).head=tip (-37) 39 ∧ area 17576338=6061 ∧
    clock 39=17576338+8 ∧ sites 39=6061+4
  lifted : witness.Ready 0 0 (actual arrival)
  lastVisit : (physical lastOrigin).head=tip 0 0
  noneLater : ∀ i,lastOrigin<i→(physical i).head.loc≠(0,0)
  visits : ∀ i,lastOrigin≤i→returns i=431625
  leaves : Escapes (fun t=>path (arrival+t))
  unbounded : Frontiers (fun t=>path (arrival+t))
  noHighway : ¬ Highway path
  extents : ∀ j,Changes j
  everyBox : ∀ t,arrival≤t→(∃ b,Exact t b) ∧ skew t
  samples : SamplePoints.All ∧ AtSamples
  areaRate : quarter
  fillRate : full
  transition : Transition.Comparison
  count : crossingCount (Transition.core Transition.index)
      (Transition.core (Transition.index+1)-Transition.core Transition.index)=2025375
  onlyHere : ∀ t,arrival<t→switchAt t=true→
    Transition.core Transition.index≤t ∧ t<Transition.core (Transition.index+1) ∧
    Transition.threshold≤t ∧ t≤Transition.finalLow+1
  northRate : ∀ y,40≤y→(clock y<4*area (clock y) ↔ 675120≤y)

theorem conclude (h : Input) : Result :=
  ⟨h.at_height,h.previous_row,h.prepared,h.centre.1,h.no_later,h.all_returns,
   h.escapes,h.frontiers,h.noHighway,h.boxLaw,
   fun t le=>⟨h.box_exists t le,h.almostSquare t le⟩,
   h.samples,h.limit,h.filled,Transition.comparison h,Transition.block_count h,
   Transition.only_here h,Transition.northern h⟩

end Blank12
#print axioms Blank12.conclude
