import TkReplay
import TkResult
/-!
The direct computation and the unbounded geometric proof meet here.
The seven intermediate boards are compared by definitional
equality of their complete packed integers.
-/
namespace Blank12
set_option maxRecDepth 100000
set_option maxHeartbeats 10000000

theorem verifiedInput : Input := by
  have p0:=toOrigin
  have p1:=chain p0 toPre
  have p2:=chain p1 toForty
  have p3:=chain p2 toFortyone
  have p4:=chain p3 toFortytwo
  have p5:=chain p4 toFortythree
  exact ⟨p0,p1,p2,p3,p4,p5,whole⟩

theorem from_blank : Result := conclude verifiedInput

end Blank12
#print axioms Blank12.whole
#print axioms Blank12.verifiedInput
#print axioms Blank12.distinct
#print axioms Blank12.from_blank
