import TurmiteLean.Highways.SingleRight.Finite61.Group00
import TurmiteLean.Highways.SingleRight.Finite61.Group01
import TurmiteLean.Highways.SingleRight.Finite61.Group02
import TurmiteLean.Highways.SingleRight.Finite61.Group03
import TurmiteLean.Highways.SingleRight.Finite61.Group04
import TurmiteLean.Highways.SingleRight.Finite61.Group05
import TurmiteLean.Highways.SingleRight.Finite61.Group06
import TurmiteLean.Highways.SingleRight.Finite61.Group07
import TurmiteLean.Highways.SingleRight.Finite61.Group08
import TurmiteLean.Highways.SingleRight.Finite61.Group09
import TurmiteLean.Highways.SingleRight.Finite61.Group10
import TurmiteLean.Highways.SingleRight.Finite61.Group11
import TurmiteLean.Highways.SingleRight.Finite61.Entrance
set_option maxHeartbeats 0
set_option maxRecDepth 200000

#join_quick srWhole61 srGroup61p 12 724
namespace TurmiteLean.Highways.SingleRight.Blank.Checked61
open KernelMachine
theorem recorded : reading.Recorded :=
  confirm reading 724 32 90012416 (by decide) srWhole61 grid_ok strip_ok
theorem least :
    Highway (fun i => orbit (word 59) (5529747998+i)) 3364 (-2,2) :=
  (reading.sound (by decide +kernel) recorded).2
end TurmiteLean.Highways.SingleRight.Blank.Checked61
