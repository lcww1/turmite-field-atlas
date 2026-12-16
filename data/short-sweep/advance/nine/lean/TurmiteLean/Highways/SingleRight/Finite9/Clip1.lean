import TurmiteLean.Highways.SingleRight.Finite9.Cut
import TurmiteLean.Highways.SingleRight.OnsetCriteria

/- Compare physical events from move 756293335 through 756297657
with the corresponding events 452 moves later. -/
set_option maxHeartbeats 0
set_option maxRecDepth 200000

#quick_part srRaw9cutx1 7 662 ".lake/finite-input/9/85.txt" 8192 26913
#quick_name srCut9x1 srRaw9cutx1

namespace TurmiteLean.Highways.SingleRight.Blank.Checked9

open KernelMachine Literal

theorem clip1 (start : Exact 7 662 srCut9._entry) :
    ∀ t, 756293335 ≤ t → t < 756297658 →
      AtGates ⟨756289068,756289069,756289256⟩ (-2,2) t
        (orbit (word 7) t) (orbit (word 7) (t+452)) := by
  have e : Exact 7 662 srCut9x1._end := (srCut9x1 662 start).2
  have clockEq : srCut9x1._end.clock = 756293335 := by decide +kernel
  have ok : (ticks 7 452 srCut9x1._end).ok = true := by decide +kernel
  have comparisons :
      verify 7 662 ⟨756289068,756289069,756289256⟩ (-2,2) 4323
        srCut9x1._end (ticks 7 452 srCut9x1._end) = true := by decide +kernel
  have h := interval (by decide) e _ ok comparisons
  rw [clockEq] at h
  exact h

end TurmiteLean.Highways.SingleRight.Blank.Checked9
