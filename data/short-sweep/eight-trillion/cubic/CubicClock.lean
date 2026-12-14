import Clocks
import Entrance
namespace Cubic
open StripGeometry StripMotion
set_option maxRecDepth 100000
set_option maxHeartbeats 80000000

theorem passed0 : gate End0.last=true := by decide +kernel
theorem passed1 : gate End1.last=true := by decide +kernel

theorem large (k : Nat) (h : 20≤k) : done (size k) (clock k) (number k) := by
  obtain ⟨b,t,e,u,hb⟩:=unbounded k h
  cases e
  · exact ⟨b,t,gate_sound passed0 hb⟩
  · exact ⟨b,t,gate_sound passed1 hb⟩

end Cubic
#print axioms Cubic.large
