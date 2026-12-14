import Extra
import Returns
/-! The exact first northern arrivals in the two halves of each block. -/
namespace Blank16
open StripMotion StripGeometry Measurement

def evenTime (j : Nat) := 64*j*j+1948*j
def oddTime (j : Nat) := 64*j*j+2012*j+982
def evenSize (j : Nat) := 16*j*j+500*j+3883
def oddSize (j : Nat) := 16*j*j+516*j+4131

abbrev even (j : Nat) :=
  Rise (arrival+evenTime j) (-28-2*(j:Int)) (32+2*(j:Int)) (evenSize j)
abbrev odd (j : Nat) :=
  Rise (arrival+oddTime j) (-27-2*(j:Int)) (33+2*(j:Int)) (oddSize j)

theorem elapsed (j : Nat) : witness.clock 0 0 j=evenTime j := by
  induction j with
  | zero => rfl
  | succ j ih =>
    rw [Certificate.clock,ih]
    change evenTime j+(Sixteen.early (0+j) (0+j)+Sixteen.late (0+j) (0+j))=evenTime (j+1)
    rw [Sixteen.duration]
    unfold evenTime
    grind

namespace Input
variable (h : Input)
include h

theorem aligned (j : Nat) :
    Aligned Sixteen.layout Sixteen.band.P j j NW (Sixteen.s0.inflate frame)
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
  have eh : 33+span Sixteen.layout.step j=33+2*(j:Int) := by change 33+(j:Int)*2=_;omega
  rw [eh] at h1
  have step : odd j := by
    unfold odd
    rw [←dt,←da]
    exact e.more (by omega) h1 (by
      rw [halfway.1]
      simp [half,Packed.inflate,tip,Pose.shift,Corner.shift,NW,signed,Sixteen.layout,sixteen,span,add]
      all_goals omega) g1
  rw [←actual_add,dt] at halfway
  obtain ⟨last,h2,g2⟩:=Measurement.second compatible j _ halfway
  have dt' : arrival+oddTime j+secondTime j=arrival+evenTime (j+1) := by
    unfold evenTime secondTime oddTime
    grind
  have da' : oddSize j+secondGain j=evenSize (j+1) := by
    unfold evenSize secondGain oddSize
    grind
  have eh' : 34+span Sixteen.layout.step j=32+2*((j+1:Nat):Int) := by
    change 34+(j:Int)*2=_
    omega
  rw [eh'] at h2
  refine ⟨step,?_⟩
  unfold even
  rw [←dt',←da']
  exact step.more (by omega) h2 (by
    rw [last.1]
    simp [Sixteen.s17,Packed.inflate,tip,Pose.shift,Corner.shift,NW,signed,
      Sixteen.layout,sixteen,span,add]
    all_goals omega) g2

theorem both (j : Nat) : even j ∧ odd j := by
  have e : even j := by
    induction j with
    | zero => exact h.base32
    | succ j ih => exact (h.climb ih).2
  exact ⟨e,(h.climb e).1⟩

end Input
end Blank16
#print axioms Blank16.Input.both
