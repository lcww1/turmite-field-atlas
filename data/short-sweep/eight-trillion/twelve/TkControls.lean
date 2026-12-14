import TkResult
/-! Small falsification checks for the first instruction and the frame boundary. -/
namespace Blank12.Tests

theorem right_on_one : (turnBy 1)%4=1 := by decide +kernel
theorem wrong_second : turnBy 10%4≠3 := by decide +kernel
theorem boundary :
    safe (Tables.edge.1+1,Tables.edge.2) 44=false := by
  set_option maxRecDepth 100000 in
  decide +kernel
theorem late : Transition.threshold < Transition.finalLow := by decide +kernel

end Blank12.Tests
