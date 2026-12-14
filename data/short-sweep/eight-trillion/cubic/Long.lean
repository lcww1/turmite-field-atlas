import CubicClock
import Limit
/-! A short checking route which omits all finite boundary cases. -/
namespace Cubic

theorem long (k : Nat) (hk : 20≤k) :
    done (size k) (clock k) (number k) ∧
    (∀ h,10≤h → First (size k) (clock k) (by unfold size;omega) h) ∧
    sixth (size k) :=
  ⟨large k hk,at_height _ (large k hk),converges (by unfold size;omega) (large k hk)⟩
end Cubic
#print axioms Cubic.long
