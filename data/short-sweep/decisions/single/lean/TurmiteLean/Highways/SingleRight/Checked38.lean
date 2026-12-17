import TurmiteLean.Highways.SingleRight.Finite38.Group00
import TurmiteLean.Highways.SingleRight.Finite38.Group01
import TurmiteLean.Highways.SingleRight.Finite38.Group02
import TurmiteLean.Highways.SingleRight.Finite38.Group03
import TurmiteLean.Highways.SingleRight.Finite38.Group04
import TurmiteLean.Highways.SingleRight.Finite38.Group05
import TurmiteLean.Highways.SingleRight.Finite38.Group06
import TurmiteLean.Highways.SingleRight.Finite38.Group07
import TurmiteLean.Highways.SingleRight.Finite38.Group08
import TurmiteLean.Highways.SingleRight.Finite38.Group09
import TurmiteLean.Highways.SingleRight.Finite38.Group10
import TurmiteLean.Highways.SingleRight.Finite38.Group11
import TurmiteLean.Highways.SingleRight.Finite38.Group12
import TurmiteLean.Highways.SingleRight.Finite38.Entrance
set_option maxHeartbeats 0
set_option maxRecDepth 200000

#join_quick srWhole38 srGroup38p 13 662
namespace TurmiteLean.Highways.SingleRight.Blank.Checked38
open KernelMachine
theorem recorded : reading.Recorded :=
  confirm reading 662 32 96376192 (by decide) srWhole38 grid_ok strip_ok
theorem least :
    Highway (fun i => orbit (word 36) (3687285588+i)) 2076 (2,-2) :=
  (reading.sound (by decide +kernel) recorded).2
end TurmiteLean.Highways.SingleRight.Blank.Checked38
