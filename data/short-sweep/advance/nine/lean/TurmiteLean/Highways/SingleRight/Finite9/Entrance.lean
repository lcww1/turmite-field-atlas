import TurmiteLean.Highways.SingleRight.Finite9.Part085
import TurmiteLean.Highways.SingleRight.Observe
import TurmiteLean.Highways.SingleRight.Ledger

/-!
# Last grid of the length-9 chain

The claims here concern only the candidate final grid. The separate theorem
`Blank.Checked9.recorded` ties them to the actual trajectory from blank.
-/
namespace TurmiteLean.Highways.SingleRight.Blank.Checked9

open KernelMachine

set_option maxRecDepth 200000
set_option maxHeartbeats 0

def reading : Compression.Reading :=
  ⟨9,756315030,⟨(-425,681),.west⟩,.south,false,
   [7,8,0,3,5,7,2,1,4,5,0,6,6,8,8,0,0,8,5,7,8,0,0,5,5,7,7,7,0,0,6,6,0,0,0,0,0,0],
   7,1,3,0,4,0,452,(-2,2)⟩

theorem grid_ok : srNamed9p85._end.ok = true := by decide +kernel

theorem strip_ok :
    observe reading 32 662 (finish 7 srNamed9p85._end) = true := by
  decide +kernel

end TurmiteLean.Highways.SingleRight.Blank.Checked9
