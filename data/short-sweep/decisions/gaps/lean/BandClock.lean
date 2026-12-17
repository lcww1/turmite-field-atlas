import GapClock
/-!
Passing from local area bands to every later prefix. The initial condition and
bounds on the future bands are explicit assumptions.
-/
namespace TurmiteLean.Parity.PairedDepartureBudget.CutSurplus.LapRanges.Origin.Distance

def edge : Nat → Nat
  | 0 => 128
  | k+1 => 2*(edge k)

private theorem in_band (M : Nat) (large : M ≥ 128) :
    ∃ k, edge k ≤ M ∧ M < 2*edge k := by
  induction M using Nat.strongRecOn with
  | ind M ih =>
    by_cases small : M < 256
    · exact ⟨0,by simp [edge];omega,by simp [edge];omega⟩
    obtain ⟨k,lower,upper⟩ := ih (M/2) (by omega) (by omega)
    exact ⟨k+1,by simp only [edge]; omega,by simp only [edge];omega⟩

private theorem initial_bound (F : Nat → Nat)
    (base : 2*F 127 ≤ 128^2)
    (bands : ∀ k, 2*F (2*edge k - 1) ≤ 2*F (edge k - 1) + 3*(edge k)^2) :
    ∀ k, 2*F (edge k-1) ≤ (edge k)^2 := by
  intro k
  induction k with
  | zero => exact base
  | succ k ih =>
    have b := bands k
    rw [edge,Nat.mul_pow]
    omega

theorem fee_mono (σ : SymbolField) (clock wait : Nat → Nat) (foot : Nat → List Cell)
    (a b : Nat) (le : a ≤ b) :
    feeSum σ clock wait foot a ≤ feeSum σ clock wait foot b := by
  induction le with
  | refl => exact Nat.le_refl _
  | step _ ih =>
    simp only [feeSum,List.range_succ,List.map_append,List.sum_append] at ih ⊢
    omega

/-- Initial cumulative charge at most 8192. Each area band from N to 2N−1
for N=128,256,… incurs a charge at most 3N²/2. Then the quadratic physical
clock bound holds for every prefix of M completed gaps from M=128 onward. -/
theorem band_clock (σ : SymbolField) (clock wait : Nat → Nat)
    (foot : Nat → List Cell) (M : Nat) (large : M ≥ 128)
    (start : clock 0 = 0)
    (spacing : ∀ i < M, clock (i+1) = clock i+1+wait i)
    (area : ∀ i < M, (foot i).length = i+1)
    (inside : ∀ i < M, ∀ j < wait i, (W σ (clock i+1+j)).cell ∈ foot i)
    (base : 2*feeSum σ clock wait foot 127 ≤ 128^2)
    (bands : ∀ k, 2*feeSum σ clock wait foot (2*edge k - 1) ≤
        2*feeSum σ clock wait foot (edge k - 1) + 3*(edge k)^2) :
    clock M ≤ 4*M^2 := by
  obtain ⟨k,low,high⟩ := in_band M large
  have init := initial_bound _ base bands k
  have cap := bands k
  have mono := fee_mono σ clock wait foot M (2*edge k - 1) (by omega)
  have sq : (edge k)^2 ≤ M^2 := by simpa only [Nat.pow_two] using Nat.mul_le_mul low low
  apply quadratic_clock σ clock wait foot M start spacing area inside
  omega

end TurmiteLean.Parity.PairedDepartureBudget.CutSurplus.LapRanges.Origin.Distance

