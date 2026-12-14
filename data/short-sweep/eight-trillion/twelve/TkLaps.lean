import TkExtra
import TkReturns
/-! The exact first northern arrivals in the two halves of each block. -/
namespace Blank12
open StripMotion StripGeometry Measurement

def evenTime (j : Nat) := 64*j*j+2764*j
def oddTime (j : Nat) := 64*j*j+2828*j+1394
def evenSize (j : Nat) := 16*j*j+704*j+7724
def oddSize (j : Nat) := 16*j*j+720*j+8080

abbrev even (j : Nat) :=
  Rise (arrival+evenTime j) (-40-2*(j:Int)) (44+2*(j:Int)) (evenSize j)
abbrev odd (j : Nat) :=
  Rise (arrival+oddTime j) (-43-2*(j:Int)) (45+2*(j:Int)) (oddSize j)

theorem elapsed (j : Nat) : witness.clock 0 0 j=evenTime j := by
  induction j with
  | zero => rfl
  | succ j ih =>
    rw [Certificate.clock,ih]
    change evenTime j+(Twelve.early (0+j) (0+j)+Twelve.late (0+j) (0+j))=evenTime (j+1)
    rw [Twelve.duration]
    unfold evenTime
    grind

namespace Input
variable (h : Input)
include h

theorem aligned (j : Nat) :
    Aligned Twelve.layout Twelve.band.P j j NW (Twelve.s0.inflate frame)
      (actual (arrival+evenTime j)) := by
  have a:=(witness.iterate 0 0 _ h.prepared j).1
  rw [elapsed,Nat.zero_add] at a
  rw [actual_add]
  exact a

theorem climb {j : Nat} (e : even j) : odd j ∧ even (j+1) := by
  obtain ⟨halfway,h1,g1⟩:=Measurement.first compatible j _ (h.aligned j)
  have eq : evenTime j+firstTime j=oddTime j := by
    unfold evenTime firstTime oddTime
    omega
  have dt : arrival+evenTime j+firstTime j=arrival+oddTime j := by omega
  have da : evenSize j+firstGain j=oddSize j := by
    unfold evenSize firstGain oddSize
    omega
  have eh : 45+span Twelve.layout.step j=45+2*(j:Int) := by change 45+(j:Int)*2=_;omega
  rw [eh] at h1
  have step : odd j := by
    unfold odd
    rw [←dt,←da]
    exact e.more (by omega) h1 (by
      rw [halfway.1]
      simp [half,Packed.inflate,tip,Pose.shift,Corner.shift,NW,signed,Twelve.layout,twelve,span,add]
      all_goals omega) g1
  rw [←actual_add,dt] at halfway
  obtain ⟨last,h2,g2⟩:=Measurement.second compatible j _ halfway
  have dt' : arrival+oddTime j+secondTime j=arrival+evenTime (j+1) := by
    unfold evenTime secondTime oddTime
    grind
  have da' : oddSize j+secondGain j=evenSize (j+1) := by
    unfold evenSize secondGain oddSize
    grind
  have eh' : 46+span Twelve.layout.step j=44+2*((j+1:Nat):Int) := by
    change 46+(j:Int)*2=_
    omega
  rw [eh'] at h2
  refine ⟨step,?_⟩
  unfold even
  rw [←dt',←da']
  exact step.more (by omega) h2 (by
    rw [last.1]
    simp [Twelve.s17,Packed.inflate,tip,Pose.shift,Corner.shift,NW,signed,
      Twelve.layout,twelve,span,add]
    all_goals omega) g2

theorem both (j : Nat) : even j ∧ odd j := by
  have e : even j := by
    induction j with
    | zero => exact h.base44
    | succ j ih => exact (h.climb ih).2
  exact ⟨e,(h.climb e).1⟩

end Input
end Blank12
#print axioms Blank12.Input.both
