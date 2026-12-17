import TurmiteLean.Highways.SingleRight.Finite38.Part098
import TurmiteLean.Highways.SingleRight.Observe
import TurmiteLean.Highways.SingleRight.Ledger
set_option maxHeartbeats 0
set_option maxRecDepth 200000

namespace TurmiteLean.Highways.SingleRight.Blank.Checked38
open KernelMachine
def reading : Compression.Reading :=
  ⟨38,3687285588,⟨(50,-796),.east⟩,.north,false,[36,29,30,37,1,36,32,31,0,1,0,35,35,37,35,36,0,37,34,36,35,36,0,34,34,36,36,36,0,0,35,35,0,0,0,0,0,0],0,34,2,36,0,30,2076,(2,-2)⟩
theorem grid_ok : srNamed38p98._end.ok = true := by decide +kernel
theorem strip_ok :
    observe reading 32 662 (finish 36 srNamed38p98._end) = true := by
  decide +kernel
end TurmiteLean.Highways.SingleRight.Blank.Checked38
