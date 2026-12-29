import Bridge
/- Translate both coordinates by -j. The current front is u=0 or v=4. -/
namespace Launch
open Diagonal
set_option maxRecDepth 6000
set_option maxHeartbeats 4000000

def ribbonU : List Cell := [(1,9),(1,8),(0,8),(0,7),(1,7),(1,6),(0,6),(0,5),(1,5),(1,4),(0,4),(0,3),(1,3),(1,2),(0,2),(0,1),(1,1),(1,0),(0,0),(0,-1)]
def railU (z : Cell) : Nat := if z.1=0 then 1 else 0

theorem unitU {g : Tape} (v : valid g) (a : ∀ z ∈ ribbonU, g z = railU z) :
    walk g ((1,9),3) 20 = (finish g ribbonU,((1,-1),3)) ∧
    (∀ z ∈ ribbonU, finish g ribbonU z = railU z + 1) ∧
    (∀ z, z ∉ ribbonU → finish g ribbonU z = g z) := by
  have route : check ((1,-1),3) railU ((1,9),3) ribbonU = true := by decide +kernel
  have once : ∀ z ∈ ribbonU, ribbonU.count z = 1 := by decide +kernel
  have physical := verify a route
  rw [show ribbonU.length=20 by rfl] at physical
  refine ⟨physical,?_,untouched ribbonU g⟩
  intro z hz
  rw [counted v,once z hz,a z hz]
  unfold railU;split <;> decide

#print axioms unitU

def ribbonV : List Cell := [(-5,4),(-4,4),(-4,5),(-3,5),(-3,4),(-2,4),(-2,5),(-1,5),(-1,4),(0,4),(0,5),(1,5),(1,4),(2,4),(2,5),(3,5),(3,4),(4,4),(4,5),(5,5)]
def railV (z : Cell) : Nat := if z.2=4 then 1 else 0

theorem unitV {g : Tape} (v : valid g) (a : ∀ z ∈ ribbonV, g z = railV z) :
    walk g ((-5,4),2) 20 = (finish g ribbonV,((5,4),2)) ∧
    (∀ z ∈ ribbonV, finish g ribbonV z = railV z + 1) ∧
    (∀ z, z ∉ ribbonV → finish g ribbonV z = g z) := by
  have route : check ((5,4),2) railV ((-5,4),2) ribbonV = true := by decide +kernel
  have once : ∀ z ∈ ribbonV, ribbonV.count z = 1 := by decide +kernel
  have physical := verify a route
  rw [show ribbonV.length=20 by rfl] at physical
  refine ⟨physical,?_,untouched ribbonV g⟩
  intro z hz
  rw [counted v,once z hz,a z hz]
  unfold railV;split <;> decide

#print axioms unitV
end Launch
