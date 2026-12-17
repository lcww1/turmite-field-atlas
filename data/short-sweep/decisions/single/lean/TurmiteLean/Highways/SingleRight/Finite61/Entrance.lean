import TurmiteLean.Highways.SingleRight.Finite61.Part091
import TurmiteLean.Highways.SingleRight.Observe
import TurmiteLean.Highways.SingleRight.Ledger
set_option maxHeartbeats 0
set_option maxRecDepth 200000

namespace TurmiteLean.Highways.SingleRight.Blank.Checked61
open KernelMachine
def reading : Compression.Reading :=
  ⟨61,5529747998,⟨(-489,681),.west⟩,.south,false,[59,60,0,1,3,59,2,1,2,3,0,58,58,60,60,0,0,60,57,59,60,0,0,57,57,59,59,59,0,0,58,58,0,0,0,0,0,0],59,55,55,0,2,0,3364,(-2,2)⟩
theorem grid_ok : srNamed61p91._end.ok = true := by decide +kernel
theorem strip_ok :
    observe reading 32 724 (finish 59 srNamed61p91._end) = true := by
  decide +kernel
end TurmiteLean.Highways.SingleRight.Blank.Checked61
