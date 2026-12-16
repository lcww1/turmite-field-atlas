import DChecks

/-!
# A left inverse does not require reconstructing horizontal coordinates

Each branch is determined by the incoming state and the list of turn
strings, one per height. The following finite implications check this
directly for all pairs, including the 16 options in the larger middle.
-/
namespace Diagonal.Choice
set_option maxRecDepth 8192
set_option maxHeartbeats 40000000

theorem next_inj : ∀ p i j, code (next p i) = code (next p j) → i=j :=
  by decide +kernel
theorem first_inj : ∀ p i j, code (first p i) = code (first p j) → i=j :=
  by decide +kernel
theorem out_inj : ∀ a i j, code (outward a i) = code (outward a j) → i=j :=
  by decide +kernel
theorem back_inj : ∀ a i j, code (inward a i) = code (inward a j) → i=j :=
  by decide +kernel
theorem mid40_inj : ∀ a i j, code (middle40 a i) = code (middle40 a j) → i=j :=
  by decide +kernel
theorem mid104_inj : ∀ a i j, code (middle104 a i) = code (middle104 a j) → i=j :=
  by decide +kernel

end Diagonal.Choice
