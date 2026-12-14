import Setup
/-! Count all positive-time returns, including any arrival at the query time. -/
namespace Blank16
open StripMotion StripGeometry

def returns (t : Nat) : Nat :=
  ((List.range t).map (fun i=>(physical (i+1)).head.loc)).count (0,0)

theorem count (t : Nat) : (actual (t+1)).tape (0,0)=returns t+1 := by
  rw [previous]
  unfold trail returns
  rw [List.range_succ_eq_map,List.map_cons,List.map_map,List.count_cons]
  have first : (physical 0).head.loc=(0,0):=rfl
  simp [first,Function.comp_def]

theorem grows {i t : Nat} (f : i<t) (vis : (physical i).head.loc=(0,0)) :
    (actual i).tape (0,0)<(actual t).tape (0,0) := by
  rw [heads] at vis
  have s:=Cubic.grows rule.cyclic blank i t f
  change (actual i).tape (actual i).head.loc < (actual t).tape (actual i).head.loc at s
  rwa [vis] at s

theorem increasing {i t : Nat} (f : i≤t) :
    (actual i).tape (0,0)≤(actual t).tape (0,0) := by
  have q:=Cubic.later rule.cyclic (actual i) (0,0) (t-i)
  unfold actual at *
  rw [←run_add,Nat.add_sub_of_le f] at q
  exact q

theorem actual_add (i t : Nat) :
    actual (i+t) = run (raw rule.cyclic) (actual i) t := run_add _ _ _ _

namespace Input
variable (h : Input)
include h

theorem forever (i : Nat) (later : arrival≤i) :
    Sixteen.layout.Exterior 0 (physical i).head.loc := by
  obtain ⟨j,a,b⟩:=witness.index 0 0 (i-arrival)
  have w:=(witness.block _ _ _ (witness.iterate _ _ _ h.prepared j)).2
  rw [Certificate.clock] at b
  obtain ⟨z,hz,e⟩:=w _ (show i-arrival-witness.clock 0 0 j<_ by omega)
  rw [←run_add,Nat.add_sub_of_le a,←actual_add,Nat.add_sub_of_le later] at e
  have big:=(Sixteen.layout.outward2 (m:=0) (by omega) e).mp (witness.outside z hz)
  have span:=span_pos Sixteen.layout.pos (0+j)
  rw [heads]
  unfold Plan.Beyond at big
  unfold Plan.Exterior
  omega

theorem no_later (i : Nat) (later : lastOrigin<i) :
    (physical i).head.loc ≠ (0,0) := by
  intro visit
  by_cases a : arrival≤i
  · have e:=h.forever i a
    rw [visit] at e
    exact (by decide : ¬ Sixteen.layout.Exterior 0 (0,0)) e
  · have ⟨w,d,z⟩:=h.centre
    have p:=grows later (show (physical lastOrigin).head.loc=(0,0) by rw [w];rfl)
    have q:=grows (show i<arrival by omega) visit
    omega

theorem all_returns (t : Nat) (after : lastOrigin≤t) : returns t=10412132 := by
  have h0 : (actual (lastOrigin+1)).tape (0,0)=10412133 := by
    have ⟨e,g,_⟩:=h.centre
    rw [heads] at e
    rw [onTape,e,g]
    rfl
  have h1 : (actual (t+1)).tape (0,0)=10412133 := by
    induction t with
    | zero => unfold lastOrigin at after;omega
    | succ t ih =>
      by_cases q : lastOrigin=t+1
      · rw [←q];exact h0
      · have off:=h.no_later (t+1) (by omega)
        rw [heads] at off
        rw [onTape,ih (by omega)]
        simp [Ne.symm off]
  rw [count] at h1
  omega

theorem escapes : Escapes (fun i=>(physical (arrival+i)).head.loc) := by
  simp only [heads,actual_add]
  exact witness.escaped h.prepared

theorem frontiers : Frontiers (fun i=>(physical (arrival+i)).head.loc) := by
  simp only [heads,actual_add]
  exact (Sixteen.opposite compatible).frontiers h.prepared

end Input
end Blank16
#print axioms Blank16.Input.all_returns
