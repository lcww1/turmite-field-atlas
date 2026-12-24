import ReplayLogic
import Attain

namespace Replay
open West Paint PairBounds
/-- The general bound is attained by a physical prefix from the blank board.
    This existence result, unlike the upper bound, uses the evaluator. -/
theorem sharp : (∀ n b, Run n b → n≤12) ∧
    ∃ d, At 388971120 d H ∧ Run 12 d := by
  constructor
  · intro n b v;have := limit v;omega
  · exact attain witness
#print axioms sharp
end Replay
