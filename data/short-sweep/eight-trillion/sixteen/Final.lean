import Replay
import Result
/-!
The direct computation and the unbounded geometric proof meet here.
The five intermediate boards are compared by definitional
equality of their complete packed integers.
-/
namespace Blank16
set_option maxRecDepth 100000
set_option maxHeartbeats 10000000

theorem verifiedInput : Input := by
  have p0:=toOrigin
  have p1:=chain p0 toPre
  have p2:=chain p1 toThirty
  have p3:=chain p2 toThirtyone
  exact ⟨p0,p1,p2,p3,whole⟩

theorem from_blank : Result := conclude verifiedInput

end Blank16
#print axioms Blank16.whole
#print axioms Blank16.verifiedInput
#print axioms Blank16.distinct
#print axioms Blank16.from_blank
