import TurmiteLean.Highways.SingleRight.Finite55.Group00
import TurmiteLean.Highways.SingleRight.Finite55.Group01
import TurmiteLean.Highways.SingleRight.Finite55.Group02
import TurmiteLean.Highways.SingleRight.Finite55.Group03
import TurmiteLean.Highways.SingleRight.Finite55.Group04
import TurmiteLean.Highways.SingleRight.Finite55.Group05
import TurmiteLean.Highways.SingleRight.Finite55.Group06
import TurmiteLean.Highways.SingleRight.Finite55.Group07
import TurmiteLean.Highways.SingleRight.Finite55.Group08
import TurmiteLean.Highways.SingleRight.Finite55.Group09
import TurmiteLean.Highways.SingleRight.Finite55.Group10
import TurmiteLean.Highways.SingleRight.Finite55.Group11
import TurmiteLean.Highways.SingleRight.Finite55.Group12
import TurmiteLean.Highways.SingleRight.Finite55.Entrance
set_option maxHeartbeats 0
set_option maxRecDepth 200000

#join_quick srWhole55 srGroup55p 13 792
namespace TurmiteLean.Highways.SingleRight.Blank.Checked55
open KernelMachine
theorem recorded : reading.Recorded :=
  confirm reading 792 240 98640256 (by decide) srWhole55 grid_ok strip_ok
theorem least :
    Highway (fun i => orbit (word 53) (5462533722+i)) 3028 (-2,2) :=
  (reading.sound (by decide +kernel) recorded).2
end TurmiteLean.Highways.SingleRight.Blank.Checked55
