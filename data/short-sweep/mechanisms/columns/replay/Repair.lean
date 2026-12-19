import Validity

/-! The first failed west counts can still regenerate the desired local state
by a different sequence of contacts supplied from outside. -/
namespace Gate.Ports
open StripGeometry StripMotion Phase

def repair (k : Nat) : List Trip :=
  List.replicate k west ++
  [⟨down (-6),bottom (-6),4⟩,⟨fromBelow (-5),up (-7),8⟩,
   west,⟨west.start,up (-5),5⟩,⟨down (-4),bottom (-4),4⟩]

set_option maxHeartbeats 4000000 in
set_option maxRecDepth 8192 in
theorem checkedRepair :
    check odd (repair 10) (seed even) = true ∧
    check odd (repair 9) (seed evenAfter) = true := by decide +kernel

theorem repairPhysical {v : Cell} {b : Board Nat} :
    (matchesAt v (seed even) b → valid v odd (repair 10) b) ∧
    (matchesAt v (seed evenAfter) b → valid v odd (repair 9) b) :=
  ⟨fun h => transfer checkedRepair.1 h,fun h => transfer checkedRepair.2 h⟩

#print axioms checkedRepair
#print axioms repairPhysical
end Gate.Ports
