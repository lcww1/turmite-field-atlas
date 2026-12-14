import Result
/-! Small falsification checks for the first instruction and the frame boundary. -/
namespace Blank16.Tests

theorem right_on_one : (turnBy 1)%4=1 := by decide +kernel
theorem wrong_second : turnBy 14%4≠3 := by decide +kernel
theorem boundary :
    safe (Tables.edge.1+1,Tables.edge.2) 32=false := by
  set_option maxRecDepth 100000 in
  decide +kernel
theorem late : Transition.threshold < Transition.finalLow := by decide +kernel

end Blank16.Tests
