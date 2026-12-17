import TurmiteLean.Highways.SingleRight.Finite55.Part100
import TurmiteLean.Highways.SingleRight.Observe
import TurmiteLean.Highways.SingleRight.Ledger
set_option maxHeartbeats 0
set_option maxRecDepth 200000

namespace TurmiteLean.Highways.SingleRight.Blank.Checked55
open KernelMachine
def reading : Compression.Reading :=
  ⟨55,5462533722,⟨(-449,599),.west⟩,.south,false,[53,44,45,49,51,53,47,46,50,51,0,52,52,54,52,53,0,54,51,53,52,53,0,51,51,53,53,53,0,0,52,52,0,0,0,0,0,0],0,1,4,53,50,45,3028,(-2,2)⟩
theorem grid_ok : srNamed55p100._end.ok = true := by decide +kernel
theorem strip_ok :
    observe reading 240 792 (finish 53 srNamed55p100._end) = true := by
  decide +kernel
end TurmiteLean.Highways.SingleRight.Blank.Checked55
