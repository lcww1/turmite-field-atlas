import TurmiteLean.Highways.SingleRight.Finite48.Part103
import TurmiteLean.Highways.SingleRight.Horizontal
import TurmiteLean.Highways.SingleRight.Ledger
set_option maxHeartbeats 0
set_option maxRecDepth 200000

namespace TurmiteLean.Highways.SingleRight.Blank.Checked48
open KernelMachine
def reading : Compression.Reading :=
  ⟨48,4904601013,⟨(765,-124),.north⟩,.west,false,[46,38,39,42,44,46,41,40,43,44,0,45,45,47,47,0,0,47,44,46,47,0,0,44,44,46,46,46,0,0,45,45,0,0,0,0,0,0],46,1,3,0,43,39,2636,(2,2)⟩
theorem grid_ok : srNamed48p103._end.ok = true := by decide +kernel
theorem strip_ok :
    Horizontal.observe reading 48 780 (finish 46 srNamed48p103._end) = true := by
  decide +kernel
end TurmiteLean.Highways.SingleRight.Blank.Checked48
