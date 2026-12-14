import Samples
import Fill
/-! Bounding-box checks for the same clocks as the pose and area queries. -/
namespace Blank16
open StripMotion StripGeometry
set_option maxHeartbeats 2000000


theorem Input.box124255940 (h : Input) : Exact 124255940 ⟨-32,31,-31,32⟩ := by
  rw [show (⟨-32,31,-31,32⟩: Box)=box0.grow 0 by decide +kernel]
  exact (h.boxLaw 0).step0 124255940 (by decide +kernel) (by decide +kernel)

theorem Input.box124257952 (h : Input) : Exact 124257952 ⟨-34,33,-33,34⟩ := by
  rw [show (⟨-34,33,-33,34⟩: Box)=box0.grow 1 by decide +kernel]
  exact (h.boxLaw 1).step0 124257952 (by decide +kernel) (by decide +kernel)

theorem Input.box124496900 (h : Input) : Exact 124496900 ⟨-128,127,-127,128⟩ := by
  rw [show (⟨-128,127,-127,128⟩: Box)=box0.grow 48 by decide +kernel]
  exact (h.boxLaw 48).step0 124496900 (by decide +kernel) (by decide +kernel)

theorem Input.box134217728 (h : Input) : Exact 134217728 ⟨-791,790,-790,791⟩ := by
  rw [show (⟨-791,790,-790,791⟩: Box)=box4.grow 379 by decide +kernel]
  exact (h.boxLaw 379).step4 134217728 (by decide +kernel) (by decide +kernel)

theorem Input.box140967172 (h : Input) : Exact 140967172 ⟨-1024,1023,-1023,1024⟩ := by
  rw [show (⟨-1024,1023,-1023,1024⟩: Box)=box0.grow 496 by decide +kernel]
  exact (h.boxLaw 496).step0 140967172 (by decide +kernel) (by decide +kernel)

theorem Input.box1000000000 (h : Input) : Exact 1000000000 ⟨-7400,7399,-7399,7399⟩ := by
  rw [show (⟨-7400,7399,-7399,7399⟩: Box)=box7.grow 3683 by decide +kernel]
  exact (h.boxLaw 3683).step7 1000000000 (by decide +kernel) (by decide +kernel)

theorem Input.box10000000000 (h : Input) : Exact 10000000000 ⟨-24846,24845,-24845,24845⟩ := by
  rw [show (⟨-24846,24845,-24845,24845⟩: Box)=box7.grow 12406 by decide +kernel]
  exact (h.boxLaw 12406).step7 10000000000 (by decide +kernel) (by decide +kernel)

theorem Input.box100000000000 (h : Input) : Exact 100000000000 ⟨-79009,79009,-79008,79009⟩ := by
  rw [show (⟨-79009,79009,-79008,79009⟩: Box)=box5.grow 39488 by decide +kernel]
  exact (h.boxLaw 39488).step5 100000000000 (by decide +kernel) (by decide +kernel)

theorem Input.box1000000000000 (h : Input) : Exact 1000000000000 ⟨-249986,249985,-249985,249986⟩ := by
  rw [show (⟨-249986,249985,-249985,249986⟩: Box)=box0.grow 124977 by decide +kernel]
  exact (h.boxLaw 124977).step0 1000000000000 (by decide +kernel) (by decide +kernel)

theorem Input.box2000000000000 (h : Input) : Exact 2000000000000 ⟨-353544,353543,-353543,353543⟩ := by
  rw [show (⟨-353544,353543,-353543,353543⟩: Box)=box7.grow 176755 by decide +kernel]
  exact (h.boxLaw 176755).step7 2000000000000 (by decide +kernel) (by decide +kernel)

theorem Input.box8000000000000 (h : Input) : Exact 8000000000000 ⟨-707103,707102,-707102,707102⟩ := by
  rw [show (⟨-707103,707102,-707102,707102⟩: Box)=box3.grow 353535 by decide +kernel]
  exact (h.boxLaw 353535).step3 8000000000000 (by decide +kernel) (by decide +kernel)

def AtSamples :=
  Exact 124255940 ⟨-32,31,-31,32⟩ ∧
  Exact 124257952 ⟨-34,33,-33,34⟩ ∧
  Exact 124496900 ⟨-128,127,-127,128⟩ ∧
  Exact 134217728 ⟨-791,790,-790,791⟩ ∧
  Exact 140967172 ⟨-1024,1023,-1023,1024⟩ ∧
  Exact 1000000000 ⟨-7400,7399,-7399,7399⟩ ∧
  Exact 10000000000 ⟨-24846,24845,-24845,24845⟩ ∧
  Exact 100000000000 ⟨-79009,79009,-79008,79009⟩ ∧
  Exact 1000000000000 ⟨-249986,249985,-249985,249986⟩ ∧
  Exact 2000000000000 ⟨-353544,353543,-353543,353543⟩ ∧
  Exact 8000000000000 ⟨-707103,707102,-707102,707102⟩

theorem Input.samples (h : Input) : SamplePoints.All ∧ AtSamples :=
  ⟨SamplePoints.verified h,
   h.box124255940,
   h.box124257952,
   h.box124496900,
   h.box134217728,
   h.box140967172,
   h.box1000000000,
   h.box10000000000,
   h.box100000000000,
   h.box1000000000000,
   h.box2000000000000,
   h.box8000000000000⟩

end Blank16
#print axioms Blank16.Input.samples
