import Std

/- Numerical conclusions for the two complete LLRR gaps.
   No assumption about any later opening is needed. -/
namespace Overflow

structure Row where
  sites : Nat
  light : Nat
  u : Nat
  v : Nat
  heavy : Nat
  below : Nat
  boundary : Nat
  peak : Nat
  adj : Nat
  clips : Nat
  deriving DecidableEq

def first : Row := ⟨4416741,2881837,5100,2807,2260,4253,12160,12599,13086,12802⟩
def second : Row := ⟨5418567,3620777,5259,2649,2014,4030,11938,12297,12672,12515⟩

def checks (r : Row) : Bool :=
  let a := r.u + r.v
  let b := r.below
  let e := (r.adj - r.peak) + (r.clips - r.boundary)
  let s := r.light
  decide (r.heavy ≤ r.v ∧ a + b = r.boundary ∧
    r.boundary ≤ r.peak ∧ r.peak ≤ r.adj ∧ r.peak ≤ r.clips ∧
    132*s < 35*(3*(r.v-r.heavy)^2 + 4*r.heavy^2) ∧
    s < r.heavy^2 ∧ 14*s < 3*r.u^2 ∧ 40*s < 3*a^2 ∧
    10*s < 3*b^2 ∧ 30*s < r.boundary^2 ∧
    144*s < 10*r.u^2 + 15*r.v^2 + 12*b^2 + 36*e^2 ∧
    24*s < a^2 + 2*b^2 + 6*e^2 ∧
    40*s < r.clips^2 ∧
    r.clips^2 ≤ 40*r.sites ∧ 64*r.clips ≤ s ∧ s ≤ r.sites)

theorem paired :
    checks first = true ∧ checks second = true ∧
    11*first.light < 5*first.v^2 ∧ 5*second.v^2 ≤ 11*second.light := by
  decide +kernel

theorem failure :
    40*first.light < first.clips^2 ∧ 40*second.light < second.clips^2 ∧
    64*first.clips ≤ first.sites ∧ 64*second.clips ≤ second.sites := by
  decide +kernel

#print axioms paired
#print axioms failure
end Overflow
