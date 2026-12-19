import Envelopes

namespace TurmiteLean.Highways.Memory.Square

/-- "Painted" is the finite initial support condition. The whole northeast
diagonal is clear on each preparation. -/
def Clear (s : State) := ∀ x : Nat, s.symbols (x,x) = 0

/-- The literal word LLRLRRLLLRLLLLRR. -/
def word16 : Word := ⟨[.left,.left,.right,.left,.right,.right,.left,.left,.left,.right,.left,.left,.left,.left,.right,.right],by decide⟩

theorem result16 (s : State) (blank : Clear s) (paint : Painted s)
    (run : Covered s16 cover16 word16 s) :
    (∀ n, Gap word16 s (clock s16 n+4) (clock s16 n+(5776+144*n))) ∧
    (∀ n d, LongRead word16 s d (clock s16 n+(5776+144*n)) ↔ d < 5772+144*n) ∧
    (∀ T, 34944 ≤ T → 45*T ≤ peak word16 s T ^ 2 ∧
        peak word16 s T ^ 2 ≤ (95*35808)^2*T) ∧
    ¬ Highway word16 s := by
  have shape := fits_of_cover s16 valid16 (w := word16) (by decide) blank run
  exact ⟨witness s16 shape, long_iff s16 shape, theta s16 shape,
    no_highway s16 shape (by decide) paint⟩

/-- The literal word LLRLRRLLLRLRRRRRRR. -/
def word18 : Word := ⟨[.left,.left,.right,.left,.right,.right,.left,.left,.left,.right,.left,.right,.right,.right,.right,.right,.right,.right],by decide⟩

theorem result18 (s : State) (blank : Clear s) (paint : Painted s)
    (run : Covered s18 cover18 word18 s) :
    (∀ n, Gap word18 s (clock s18 n+4) (clock s18 n+(34984+768*n))) ∧
    (∀ n d, LongRead word18 s d (clock s18 n+(34984+768*n)) ↔ d < 34980+768*n) ∧
    (∀ T, 841248 ≤ T → 61*T ≤ peak word18 s T ^ 2 ∧
        peak word18 s T ^ 2 ≤ (93*859680)^2*T) ∧
    ¬ Highway word18 s := by
  have shape := fits_of_cover s18 valid18 (w := word18) (by decide) blank run
  exact ⟨witness s18 shape, long_iff s18 shape, theta s18 shape,
    no_highway s18 shape (by decide) paint⟩

end TurmiteLean.Highways.Memory.Square
