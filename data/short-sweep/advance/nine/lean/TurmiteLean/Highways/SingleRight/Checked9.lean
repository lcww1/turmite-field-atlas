import TurmiteLean.Highways.SingleRight.Finite9.Entrance
import TurmiteLean.Highways.SingleRight.Finite9.Group00
import TurmiteLean.Highways.SingleRight.Finite9.Group01
import TurmiteLean.Highways.SingleRight.Finite9.Group02
import TurmiteLean.Highways.SingleRight.Finite9.Group03
import TurmiteLean.Highways.SingleRight.Finite9.Group04
import TurmiteLean.Highways.SingleRight.Finite9.Group05
import TurmiteLean.Highways.SingleRight.Finite9.Group06
import TurmiteLean.Highways.SingleRight.Finite9.Group07
import TurmiteLean.Highways.SingleRight.Finite9.Group08
import TurmiteLean.Highways.SingleRight.Finite9.Group09
import TurmiteLean.Highways.SingleRight.Finite9.Group10

/-! Eleven named groups contain the 86 verified segments in chronological order.
The last join discharges the initial grid by conversion from blank. -/
set_option maxHeartbeats 0
set_option maxRecDepth 200000

#join_quick srWhole9 srGroup9p 11 662

namespace TurmiteLean.Highways.SingleRight.Blank.Checked9

open KernelMachine

theorem recorded : reading.Recorded :=
  confirm reading 662 32 83587328 (by decide) srWhole9 grid_ok strip_ok

theorem least :
    Highway (fun i => orbit (word 7) (756315030+i)) 452 (-2,2) :=
  (reading.sound (by decide +kernel) recorded).2

end TurmiteLean.Highways.SingleRight.Blank.Checked9
