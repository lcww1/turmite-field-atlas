import Layouts
/-!
Every large enough multiple of four is a least-position period on
a suitable prepared grid for this palette class. No blank-start
entry or least threshold is asserted.
-/
namespace Diagonal
open Choice.Detour.Network

theorem every_four {m : Nat} {f : Policy} (hm : 0<m) (ext : Third.pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) (n : Nat) :
    Many f m (872+4*n) (64 * 16^(n/32)) := by
  have line := Joined.base_cases (n%32) (by omega)
  have q := Joined.every_path hm ext periodic (Joined.repeat_layout line (n/32))
  rw [show 3+(872+4*(n%32)+128*(n/32)-3)=872+4*n by omega] at q
  exact q

def word12 : Policy := fun i => opening (i%12) || i%12==9

theorem twelve_fits : Third.pattern.Supports word12 := by
  constructor
  · have q : ∀ i : Fin 9, word12 i.val = opening i.val := by decide +kernel
    exact fun i h => q ⟨i,h⟩
  · have q : ∀ i : Fin 14, word12 i.val = Third.pattern.opening i.val := by decide +kernel
    exact fun i h => q ⟨i,h⟩

theorem twelve_every_four (n : Nat) :
    Many word12 12 (872+4*n) (64 * 16^(n/32)) :=
  every_four (by decide) twelve_fits (by intro i; simp [word12]) n

/-- The equivalent statement using the period instead of a series index. -/
theorem highway_at {m t : Nat} {f : Policy} (hm : 0<m) (ext : Third.pattern.Supports f)
    (periodic : ∀ i, f i=f (i%m)) (above : 872≤t) (four : 4∣t) :
    Many f m t (64 * 16^((t-872)/128)) := by
  have h := every_four hm ext periodic ((t-872)/4)
  rw [show 872+4*((t-872)/4)=t by omega,
      show (t-872)/4/32=(t-872)/128 by omega] at h
  exact h

end Diagonal
#print axioms Diagonal.every_four
#print axioms Diagonal.twelve_every_four
#print axioms Diagonal.highway_at

