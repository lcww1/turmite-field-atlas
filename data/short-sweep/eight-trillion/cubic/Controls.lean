import Conclusions
/-! Compact falsification tests of the executable predicates. -/
namespace Cubic.Controls
open StripMotion StripGeometry
set_option maxRecDepth 100000
set_option maxHeartbeats 80000000

def firstPulse : Pulse := ⟨⟨2,0,0⟩,0,true⟩

/-- The all-left run has length eight. A right turn one move earlier
would read a one on its fourth site. One more move would miss a two. -/
theorem first : firstPulse.accepts Start.modulus (Line.fix 1) Start.s0=true :=
  by decide +kernel
theorem early :
    (Pulse.mk (Line.fix 1) 3 true).accepts Start.modulus (Line.fix 1) Start.s0=false :=
  by decide +kernel
theorem late :
    (Pulse.mk (Line.fix 2) 1 true).accepts Start.modulus (Line.fix 1) Start.s0=false :=
  by decide +kernel

theorem changeModulus :
    test ⟨124,0,0⟩ Start.last Z Z End0.s0 Z Z=false := by decide +kernel

theorem changeSlope :
    test ⟨129,6,0⟩ Step0.last X Z End1.s0 X Z=false := by decide +kernel

theorem wrongAnchor :
    test ⟨129,12,0⟩ Step0.last X Z End0.s0 X Z=false := by decide +kernel

theorem addedVisit :
    gate ⟨End0.last.pose,End0.last.grid.increase topPose.loc (Line.fix 1)⟩=false :=
  by decide +kernel

theorem wrappedExterior :
    gate ⟨End0.last.pose,End0.last.grid.increase topPose.loc End0.modulus⟩=false :=
  by decide +kernel

theorem centreCanNotReset : allow (Line.fix 123) (Line.fix 123) Z (0,0)=false :=
  by decide +kernel

theorem unboundedNotJustConstant :
    safe (Line.fix 123) (Line.fix 1) (Line.fix 0) ⟨2,1,0⟩ 0 (0,0) true=false :=
  by decide +kernel

theorem interiorCopyMustPass :
    safe (Line.fix 123) (Line.fix 42) (Line.fix 3) (Line.fix 1) 3 (-2,1) false=false :=
  by decide +kernel

end Cubic.Controls
#print axioms Cubic.Controls.wrappedExterior
