import TurmiteLean.Highways.SingleRight.NineProgress
import TurmiteLean.Highways.SingleRight.Checked61
import TurmiteLean.Highways.SingleRight.Checked38
import TurmiteLean.Highways.SingleRight.Checked55
import TurmiteLean.Highways.SingleRight.Checked48
import TurmiteLean.Highways.SingleRight.Checked42

namespace TurmiteLean.Highways.SingleRight.Blank.After61x38x55x48x42
open Compression
set_option maxRecDepth 60000
set_option maxHeartbeats 30000000

def batch : List Nat := [61, 38, 55, 48, 42]
def outstanding := AfterNine.outstanding.filter fun n => !(batch.contains n)
def low := AfterNine.low.filter fun n => !(batch.contains n)

theorem size : outstanding.length = 566 := by
  unfold outstanding
  rw [AfterNine.full_spec]
  decide +kernel
theorem low_spec : low = [7, 8, 10, 16, 17, 18, 19, 20, 22, 23, 24, 25, 26, 28, 31, 34, 37, 39, 40, 43, 51, 52, 54, 57, 58, 59] := by
  unfold low
  rw [AfterNine.low_spec]
  decide +kernel
theorem low_count : low.length = 26 := by rw [low_spec]; rfl

theorem additional (n : Nat) (h : n ∈ batch) : HasPeriod (n-2) (56*n-52) := by
  simp [batch] at h
  rcases h with rfl|rfl|rfl|rfl|rfl
  · exact ⟨_,_,Checked61.least⟩
  · exact ⟨_,_,Checked38.least⟩
  · exact ⟨_,_,Checked55.least⟩
  · exact ⟨_,_,Checked48.least⟩
  · exact ⟨_,_,Checked42.least⟩

theorem finite_iff :
    (∀ n, 7 ≤ n → HasPeriod (n-2) (predicted n)) ↔
    (∀ n ∈ outstanding, HasPeriod (n-2) (56*n-52)) :=
  AfterNine.finite_iff.trans (Frontier.restrict (all := AfterNine.outstanding) additional)

theorem first_iff :
    (¬ StandardPath 65 ∧ ∀ n, 7 ≤ n → n < 65 → StandardPath n) ↔
    (∀ n ∈ low, StandardPath n) :=
  AfterNine.first_iff.trans (Frontier.restrict (all := AfterNine.low) (done := batch)
    (P := StandardPath) fun n h => translates (additional n h))

theorem least_first_iff :
    (¬ StandardPath 65 ∧ ∀ n, 7 ≤ n → n < 65 → HasPeriod (n-2) (56*n-52)) ↔
    (∀ n ∈ low, HasPeriod (n-2) (56*n-52)) :=
  AfterNine.least_first_iff.trans (Frontier.restrict (all := AfterNine.low) additional)

end TurmiteLean.Highways.SingleRight.Blank.After61x38x55x48x42
