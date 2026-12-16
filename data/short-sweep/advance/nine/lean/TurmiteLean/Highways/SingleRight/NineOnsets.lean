import TurmiteLean.Highways.SingleRight.Checked9
import TurmiteLean.Highways.SingleRight.Finite9.Comparison

/-!
# Earliest onsets from the literal blank grid

Join the first 85 parts at their actual endpoints. The starting grid of
the final part must agree with that output by kernel conversion. Seven
proofs from this same boundary establish the states
needed for the disjoint physical intervals in the onset comparison.
-/
set_option maxHeartbeats 0
set_option maxRecDepth 200000

#quick_group srNineHead srGroup9p 0 10
#quick_group srNineTail srNamed9p 80 5

namespace TurmiteLean.Highways.SingleRight.Blank.Checked9

open KernelMachine

theorem before_last : Exact 7 662 srCut9._entry :=
  (Quick.join srNineHead srNineTail 662
    ⟨start_valid 7 662,(initial 7 662).symm⟩).2

/-- Earliest path, pose and full-event onsets, against every positive lag. -/
theorem first :
    FirstEvents (orbit (word 7)) 452 (-2,2) ⟨756289068,756289069,756289256⟩ :=
  with_prefix before_last least

theorem earliest_highway :
    Highway (fun i => orbit (word 7) (756289256+i)) 452 (-2,2) :=
  shift_back first least

end TurmiteLean.Highways.SingleRight.Blank.Checked9
