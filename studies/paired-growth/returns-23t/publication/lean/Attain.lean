import Replay
namespace Replay
theorem witness : scan clock (0,0,0) blank 0 0=true := by native_decide
#print axioms witness
end Replay
