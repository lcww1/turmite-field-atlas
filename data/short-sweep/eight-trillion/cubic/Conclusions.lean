import Progression
import Limit

/-!
From blank, all statements use north at time zero and count physical
moves. The smaller k in the extended result have explicit offsets.
-/
namespace Cubic
open StripMotion StripGeometry

structure Complete (n : Nat) (h : 10≤n) (t c : Nat) : Prop extends EastResult n h t c where
  everyHeight : ∀ y,10≤y → First n t h y
  limitingArea : sixth n

theorem complete {n t c : Nat} (h : 10≤n) (g : done n t c) : Complete n h t c :=
  ⟨eastResult h g,at_height h g,converges h g⟩

theorem cubic_square (k : Nat) (h : 9≤k) :
    Complete (6*k+3) (by omega)
      (48*k*k*k+120*k*k+264*k+2184) (16*k*k+32*k+396) :=
  complete _ (cubic k h)

theorem extended_square (k : Nat) (h : 3≤k) :
    Complete (6*k+3) (by omega) (clock k+delay k) (directRights k) :=
  complete _ (extended k h)

theorem fourteen : Complete 14 (by decide) 2804 448 :=
  complete _ Case14.reached

/-- The cubic itself is too small at the preceding parameter. -/
theorem boundary :
    (physical 51 (by decide) (clock 8)).head.loc.2<10 ∧
    (physical 51 (by decide) (clock 8+24)).head=topPose :=
  ⟨(extended_square 8 (by decide)).prior _ (by decide),
    (extended_square 8 (by decide)).first⟩

end Cubic
#print axioms Cubic.cubic_square
#print axioms Cubic.extended_square
#print axioms Cubic.fourteen
#print axioms Cubic.boundary
