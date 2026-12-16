import DChoiceData

/-!
# Ordered boundary, cost and size checks

These finite checks refer directly to the same lists as the insertion
theorem. The data generator is outside the proof.
-/
namespace Diagonal.Choice
set_option maxRecDepth 8192
set_option maxHeartbeats 40000000

abbrev OK (ls : List Layer) (h : Int) (a b : List Request) (c n : Nat) : Prop :=
  inspect ls h a b=true ∧ cost ls=c ∧ ls.length=n

theorem short_ok : ∀ p, OK (short p) 1 (above row0) [] (165+offset p) (shortDepth p) :=
  by decide +kernel

theorem next_ok : ∀ p i, OK (next p i) 1 (above row0) [] (229+offset p) (nextDepth p) :=
  by decide +kernel

theorem first_ok : ∀ p i, OK (first p i) 1 (above row0)
    (fixed (Frame.adjustPorts ⟨prefixDepth p,prefixX p,prefixX p⟩ (entrance (bit i))))
    (prefixCost p) (prefixDepth p-1) :=
  by decide +kernel

theorem out_ok : ∀ a b, OK (outward a b) 0 (entrance a)
    (Frame.adjustPorts ⟨2,0,3⟩ (entrance b)) 32 2 :=
  by decide +kernel

theorem back_ok : ∀ a b, OK (inward a b) 0
    (Frame.adjustPorts ⟨0,0,1⟩ (exitPort a))
    (Frame.adjustPorts ⟨2,0,0⟩ (exitPort b)) 32 2 :=
  by decide +kernel

theorem top_ok : ∀ a, OK (top a) 0 (fixed (exitPort a)) [] 147 12 :=
  by decide +kernel

theorem mid40_ok : ∀ a i, OK (middle40 a i) 0 (entrance a)
    (Frame.adjustPorts ⟨3,1,1⟩ (exitPort (bit i))) 40 3 :=
  by decide +kernel

theorem mid104_ok : ∀ a i, OK (middle104 a i) 0 (entrance a)
    (Frame.adjustPorts ⟨7,1,1⟩ (exitPort (bit i))) 104 7 :=
  by decide +kernel
end Diagonal.Choice
