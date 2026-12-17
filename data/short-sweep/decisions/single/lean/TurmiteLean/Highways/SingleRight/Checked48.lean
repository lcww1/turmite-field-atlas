import TurmiteLean.Highways.SingleRight.Finite48.Group00
import TurmiteLean.Highways.SingleRight.Finite48.Group01
import TurmiteLean.Highways.SingleRight.Finite48.Group02
import TurmiteLean.Highways.SingleRight.Finite48.Group03
import TurmiteLean.Highways.SingleRight.Finite48.Group04
import TurmiteLean.Highways.SingleRight.Finite48.Group05
import TurmiteLean.Highways.SingleRight.Finite48.Group06
import TurmiteLean.Highways.SingleRight.Finite48.Group07
import TurmiteLean.Highways.SingleRight.Finite48.Group08
import TurmiteLean.Highways.SingleRight.Finite48.Group09
import TurmiteLean.Highways.SingleRight.Finite48.Group10
import TurmiteLean.Highways.SingleRight.Finite48.Group11
import TurmiteLean.Highways.SingleRight.Finite48.Group12
import TurmiteLean.Highways.SingleRight.Finite48.Entrance
set_option maxHeartbeats 0
set_option maxRecDepth 200000

#join_quick srWhole48 srGroup48p 13 780
namespace TurmiteLean.Highways.SingleRight.Blank.Checked48
open KernelMachine
theorem recorded : reading.Recorded :=
  Horizontal.confirm reading 780 48 101495680 (by decide) srWhole48 grid_ok strip_ok
theorem least :
    Highway (fun i => orbit (word 46) (4904601013+i)) 2636 (2,2) :=
  (reading.sound (by decide +kernel) recorded).2
end TurmiteLean.Highways.SingleRight.Blank.Checked48
