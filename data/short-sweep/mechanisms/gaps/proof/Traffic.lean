import BandClock

/-! A sufficient pair of band estimates for the physical discovery clock.
All quantities are integers. The terminal traffic p equals twice the sum
of 2w + H on long gaps. -/
namespace TurmiteLean.Parity.PairedDepartureBudget.CutSurplus.LapRanges.Origin.Distance

theorem cap_product (w p n : Nat) (hw : w^2 ≤ 4*n) (hp : 16*p^2 ≤ 9*n^3) :
    2*(w*p) ≤ 3*n^2 := by
  have z : 4*((2*(w*p))^2) ≤ 4*((3*n^2)^2) := by
    calc
      _ = w^2 * (16*p^2) := by
        rw [Nat.mul_pow, Nat.mul_pow w, show 16 = 4*2^2 by decide]
        ac_rfl
      _ ≤ 4*n * (9*n^3) := Nat.mul_le_mul hw hp
      _ = _ := by
        rw [Nat.mul_pow 3, show (n^2)^2 = n^4 by rw [← Nat.pow_mul],
            show n^4 = n^3*n by rw [Nat.pow_succ], show 9 = 3^2 by decide]
        ac_rfl
  have h := Nat.le_of_mul_le_mul_left z (by decide)
  simp only [Nat.pow_two] at h ⊢
  exact Nat.le_of_not_lt (fun hn => Nat.not_lt_of_ge h (Nat.mul_lt_mul_of_lt_of_lt hn hn))

def traffic2 (σ : SymbolField) (a n : Nat) (L : List Cell) :=
  if n > L.length then 4*span L + twiceLoad L (trace σ a n) else 0

def bandIndices (n : Nat) := (List.range n).map (fun j => n-1+j)

theorem charge_bound (σ : SymbolField) (clock wait : Nat → Nat) (foot : Nat → List Cell)
    (w : Nat) (l : List Nat)
    (widths : ∀ i ∈ l, wait i > (foot i).length → span (foot i) ≤ w) :
    (l.map fun i => longFee σ (clock i+1) (wait i) (foot i)).sum ≤
      w*(l.map fun i => traffic2 σ (clock i+1) (wait i) (foot i)).sum := by
  induction l with
  | nil => simp
  | cons i l ih =>
    simp only [List.map_cons,List.sum_cons,Nat.left_distrib]
    apply Nat.add_le_add _ (ih (fun j hj => widths j (List.mem_cons_of_mem _ hj)))
    unfold longFee traffic2
    split
    · next h => exact Nat.mul_le_mul_right _ (widths i (by simp) h)
    · simp

theorem traffic_band (σ : SymbolField) (clock wait : Nat → Nat) (foot : Nat → List Cell)
    (n w : Nat) (hn : 1 ≤ n)
    (widths : ∀ i ∈ bandIndices n, wait i > (foot i).length → span (foot i) ≤ w)
    (hw : w^2 ≤ 4*n)
    (hp : 16*((bandIndices n).map fun i =>
      traffic2 σ (clock i+1) (wait i) (foot i)).sum^2 ≤ 9*n^3) :
    2*feeSum σ clock wait foot (2*n-1) ≤
        2*feeSum σ clock wait foot (n-1) + 3*n^2 := by
  have h := Nat.le_trans (Nat.mul_le_mul_left 2 (charge_bound σ clock wait foot w _ widths))
    (cap_product w _ n hw hp)
  unfold feeSum
  rw [show 2*n-1 = n-1+n by omega, List.range_add, List.map_append,List.sum_append]
  unfold bandIndices at h
  omega

theorem traffic_clock (σ : SymbolField) (clock wait : Nat → Nat)
    (foot : Nat → List Cell) (M : Nat) (large : M ≥ 128)
    (start : clock 0 = 0)
    (spacing : ∀ i < M, clock (i+1) = clock i+1+wait i)
    (area : ∀ i < M, (foot i).length = i+1)
    (inside : ∀ i < M, ∀ j < wait i, (W σ (clock i+1+j)).cell ∈ foot i)
    (base : 2*feeSum σ clock wait foot 127 ≤ 128^2)
    (hyp : ∀ k, ∃ w, (∀ i ∈ bandIndices (edge k), wait i > (foot i).length →
        span (foot i) ≤ w) ∧ w^2 ≤ 4*edge k ∧
        16*((bandIndices (edge k)).map fun i =>
          traffic2 σ (clock i+1) (wait i) (foot i)).sum^2 ≤ 9*(edge k)^3) :
    clock M ≤ 4*M^2 := by
  apply band_clock σ clock wait foot M large start spacing area inside base
  intro k
  obtain ⟨w,h₁,h₂,h₃⟩ := hyp k
  apply traffic_band σ clock wait foot _ w _ h₁ h₂ h₃
  clear h₁ h₂ h₃
  induction k with
  | zero => decide
  | succ k ih => rw [edge]; omega

#print axioms traffic_clock
end TurmiteLean.Parity.PairedDepartureBudget.CutSurplus.LapRanges.Origin.Distance
