import TkSamples
import TkFill
/-! Bounding-box checks for the same clocks as the pose and area queries. -/
namespace Blank12
open StripMotion StripGeometry
set_option maxHeartbeats 2000000


theorem Input.box17582860 (h : Input) : Exact 17582860 ⟨-45,44,-44,44⟩ := by
  rw [show (⟨-45,44,-44,44⟩: Box)=box0.grow 0 by decide +kernel]
  exact (h.boxLaw 0).step0 17582860 (by decide +kernel) (by decide +kernel)

theorem Input.box100000000 (h : Input) : Exact 100000000 ⟨-2272,2271,-2271,2270⟩ := by
  rw [show (⟨-2272,2271,-2271,2270⟩: Box)=box3.grow 1113 by decide +kernel]
  exact (h.boxLaw 1113).step3 100000000 (by decide +kernel) (by decide +kernel)

theorem Input.box134217728 (h : Input) : Exact 134217728 ⟨-2702,2701,-2701,2701⟩ := by
  rw [show (⟨-2702,2701,-2701,2701⟩: Box)=box4.grow 1328 by decide +kernel]
  exact (h.boxLaw 1328).step4 134217728 (by decide +kernel) (by decide +kernel)

theorem Input.box1000000000 (h : Input) : Exact 1000000000 ⟨-7838,7837,-7837,7836⟩ := by
  rw [show (⟨-7838,7837,-7837,7836⟩: Box)=box3.grow 3896 by decide +kernel]
  exact (h.boxLaw 3896).step3 1000000000 (by decide +kernel) (by decide +kernel)

theorem Input.box10000000000 (h : Input) : Exact 10000000000 ⟨-24980,24979,-24979,24978⟩ := by
  rw [show (⟨-24980,24979,-24979,24978⟩: Box)=box3.grow 12467 by decide +kernel]
  exact (h.boxLaw 12467).step3 10000000000 (by decide +kernel) (by decide +kernel)

theorem Input.box100000000000 (h : Input) : Exact 100000000000 ⟨-79052,79051,-79051,79050⟩ := by
  rw [show (⟨-79052,79051,-79051,79050⟩: Box)=box3.grow 39503 by decide +kernel]
  exact (h.boxLaw 39503).step3 100000000000 (by decide +kernel) (by decide +kernel)

theorem Input.box1000000000000 (h : Input) : Exact 1000000000000 ⟨-249999,249999,-249999,249998⟩ := by
  rw [show (⟨-249999,249999,-249999,249998⟩: Box)=box2.grow 124977 by decide +kernel]
  exact (h.boxLaw 124977).step2 1000000000000 (by decide +kernel) (by decide +kernel)

theorem Input.box2000000000000 (h : Input) : Exact 2000000000000 ⟨-353553,353553,-353553,353552⟩ := by
  rw [show (⟨-353553,353553,-353553,353552⟩: Box)=box2.grow 176754 by decide +kernel]
  exact (h.boxLaw 176754).step2 2000000000000 (by decide +kernel) (by decide +kernel)

theorem Input.box8000000000000 (h : Input) : Exact 8000000000000 ⟨-707108,707107,-707107,707106⟩ := by
  rw [show (⟨-707108,707107,-707107,707106⟩: Box)=box3.grow 353531 by decide +kernel]
  exact (h.boxLaw 353531).step3 8000000000000 (by decide +kernel) (by decide +kernel)

def AtSamples :=
  Exact 17582860 ⟨-45,44,-44,44⟩ ∧
  Exact 100000000 ⟨-2272,2271,-2271,2270⟩ ∧
  Exact 134217728 ⟨-2702,2701,-2701,2701⟩ ∧
  Exact 1000000000 ⟨-7838,7837,-7837,7836⟩ ∧
  Exact 10000000000 ⟨-24980,24979,-24979,24978⟩ ∧
  Exact 100000000000 ⟨-79052,79051,-79051,79050⟩ ∧
  Exact 1000000000000 ⟨-249999,249999,-249999,249998⟩ ∧
  Exact 2000000000000 ⟨-353553,353553,-353553,353552⟩ ∧
  Exact 8000000000000 ⟨-707108,707107,-707107,707106⟩

theorem Input.samples (h : Input) : SamplePoints.All ∧ AtSamples :=
  ⟨SamplePoints.verified h,
   h.box17582860,
   h.box100000000,
   h.box134217728,
   h.box1000000000,
   h.box10000000000,
   h.box100000000000,
   h.box1000000000000,
   h.box2000000000000,
   h.box8000000000000⟩

end Blank12
#print axioms Blank12.Input.samples
