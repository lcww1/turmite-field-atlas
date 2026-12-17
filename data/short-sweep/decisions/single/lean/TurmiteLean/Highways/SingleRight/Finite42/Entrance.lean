import TurmiteLean.Highways.SingleRight.Finite42.Part111
import TurmiteLean.Highways.SingleRight.Observe
import TurmiteLean.Highways.SingleRight.Ledger
set_option maxHeartbeats 0
set_option maxRecDepth 200000

namespace TurmiteLean.Highways.SingleRight.Blank.Checked42
open KernelMachine
def reading : Compression.Reading :=
  ⟨42,4651970941,⟨(185,754),.north⟩,.west,false,[40,34,35,37,39,40,37,36,38,39,0,39,39,41,39,40,0,41,38,40,39,40,0,38,38,40,40,40,0,0,39,39,0,0,0,0,0,0],0,0,1,40,38,35,2300,(2,2)⟩
theorem grid_ok : srNamed42p111._end.ok = true := by decide +kernel
theorem strip_ok :
    observe reading 32 725 (finish 40 srNamed42p111._end) = true := by
  decide +kernel
end TurmiteLean.Highways.SingleRight.Blank.Checked42
