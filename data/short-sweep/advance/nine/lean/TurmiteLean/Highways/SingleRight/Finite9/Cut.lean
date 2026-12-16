import TurmiteLean.Highways.SingleRight.Grouping

/- A second cut in the last segment, immediately before the first
translated positions. Its premises are discharged in NineOnsets. -/
set_option maxHeartbeats 0
set_option maxRecDepth 200000

#quick_part srRaw9cut 7 662 ".lake/finite-input/9/85.txt" 8192 26513
#quick_name srCut9 srRaw9cut

namespace TurmiteLean.Highways.SingleRight.Blank.Checked9
theorem cut_clock : srCut9._end.clock = 756289063 := by decide +kernel
end TurmiteLean.Highways.SingleRight.Blank.Checked9
