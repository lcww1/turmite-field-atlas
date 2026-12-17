import TurmiteLean.Highways.SingleRight.Finite42.Group00
import TurmiteLean.Highways.SingleRight.Finite42.Group01
import TurmiteLean.Highways.SingleRight.Finite42.Group02
import TurmiteLean.Highways.SingleRight.Finite42.Group03
import TurmiteLean.Highways.SingleRight.Finite42.Group04
import TurmiteLean.Highways.SingleRight.Finite42.Group05
import TurmiteLean.Highways.SingleRight.Finite42.Group06
import TurmiteLean.Highways.SingleRight.Finite42.Group07
import TurmiteLean.Highways.SingleRight.Finite42.Group08
import TurmiteLean.Highways.SingleRight.Finite42.Group09
import TurmiteLean.Highways.SingleRight.Finite42.Group10
import TurmiteLean.Highways.SingleRight.Finite42.Group11
import TurmiteLean.Highways.SingleRight.Finite42.Group12
import TurmiteLean.Highways.SingleRight.Finite42.Group13
import TurmiteLean.Highways.SingleRight.Finite42.Entrance
set_option maxHeartbeats 0
set_option maxRecDepth 200000

#join_quick srWhole42 srGroup42p 14 725
namespace TurmiteLean.Highways.SingleRight.Blank.Checked42
open KernelMachine
theorem recorded : reading.Recorded :=
  confirm reading 725 32 110026240 (by decide) srWhole42 grid_ok strip_ok
theorem least :
    Highway (fun i => orbit (word 40) (4651970941+i)) 2300 (2,2) :=
  (reading.sound (by decide +kernel) recorded).2
end TurmiteLean.Highways.SingleRight.Blank.Checked42
