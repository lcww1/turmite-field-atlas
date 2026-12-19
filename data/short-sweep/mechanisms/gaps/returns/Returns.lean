import Traffic

/-! A return-based sufficient estimate for the long-gap traffic in one
doubling band. The aggregate bounds are hypotheses about the physical
orbit. No simulation or trajectory assumption enters the row identity. -/
namespace TurmiteLean.Parity.PairedDepartureBudget.CutSurplus.LapRanges.Origin.Distance

/-- Twice the number of canonical lap completions is the row population
plus the terminal signed difference. This includes arbitrary partial laps. -/
theorem gate_difference (σ : SymbolField) (hb : BlockAligned σ) (hr : ReflInvariant σ)
    (a n : Nat) :
    (rowReads (trace σ a n) : Int) + net row (trace σ a n) =
    2 * ((exits gate (trace σ a n)).count .north : Int) := by
  induction n generalizing a with
  | zero => simp [trace, rowReads, net, exits]
  | succ n ih =>
    have rest := ih (a+1)
    have key := physical_key σ a 1 ((W σ a).cell,exitSide (W σ a)) (by simp [trace])
    change siteLine (W σ a).cell = axisKey ((W σ a).cell,exitSide (W σ a)) at key
    by_cases atrow : axisKey ((W σ a).cell,exitSide (W σ a)) = row
    · rcases row_exit σ hb hr a (key.trans atrow) with south | ⟨pos,north⟩
      · rw [south] at atrow
        by_cases pos : (W σ a).cell = gate
        · simp [trace, rowReads, net, exits, pos, south, directionSign, gate, row, axisKey] at *
          omega
        · simp [trace, rowReads, net, exits, south, directionSign, pos, atrow] at *
          omega
      · simp [trace, rowReads, net, exits, pos, north, directionSign, gate, row, axisKey] at *
        omega
    · have no : (W σ a).cell ≠ gate := by
        intro p
        exact atrow (key.symm.trans (by rw [p]; decide))
      simp [trace, rowReads, net, exits, atrow, no] at *
      omega


/-- A negative row score is paid once at its full magnitude. -/
def leak (t : List Event) := (-(net row t)).toNat

theorem gate_cost (σ : SymbolField) (hb : BlockAligned σ) (hr : ReflInvariant σ)
    (a n : Nat) :
    rowReads (trace σ a n) + (net row (trace σ a n)).natAbs =
      2 * ((lapIndex σ hb (a+n) - lapIndex σ hb a) + leak (trace σ a n)) := by
  have h := gate_difference σ hb hr a n
  have h' := returns_count σ hb a n
  unfold leak
  omega

def eastPart (σ : SymbolField) (a n : Nat) (L : List Cell) :=
  if n > L.length then eastZero (trace σ a n) else 0

def outwardPart (σ : SymbolField) (a n : Nat) (L : List Cell) :=
  if n > L.length then
    terminalOut (otherLines (footprintLines L)) (trace σ a n) +
    2*span L + leak (trace σ a n)
  else 0

noncomputable def returnPart (σ : SymbolField) (hb : BlockAligned σ)
    (a n : Nat) (L : List Cell) :=
  if n > L.length then lapIndex σ hb (a+n) - lapIndex σ hb a else 0

def sumPart (clock wait : Nat → Nat) (foot : Nat → List Cell)
    (l : List Nat) (f : Nat → Nat → List Cell → Nat) :=
  (l.map fun j => f (clock j + 1) (wait j) (foot j)).sum

theorem traffic_identity (σ : SymbolField) (hb : BlockAligned σ) (hr : ReflInvariant σ)
    (clock wait : Nat → Nat) (foot : Nat → List Cell) (l : List Nat) :
    sumPart clock wait foot l (traffic2 σ) =
      2*(sumPart clock wait foot l (eastPart σ) +
         sumPart clock wait foot l (outwardPart σ) +
         sumPart clock wait foot l (returnPart σ hb)) := by
  induction l with
  | nil => simp [sumPart]
  | cons i l ih =>
    have row_eq := gate_cost σ hb hr (clock i+1) (wait i)
    simp only [sumPart,List.map_cons,List.sum_cons] at ih ⊢
    by_cases long : wait i > (foot i).length
    · rw [traffic2, eastPart, outwardPart, returnPart, ite_eq_left long, ite_eq_left long,
          ite_eq_left long, ite_eq_left long, twiceLoad, centralCount]
      omega
    · rw [traffic2, eastPart, outwardPart, returnPart, ite_eq_right long, ite_eq_right long,
          ite_eq_right long, ite_eq_right long]
      omega

def returnTest (σ : SymbolField) (hb : BlockAligned σ)
    (clock wait : Nat → Nat) (foot : Nat → List Cell) (N : Nat) : Prop :=
  let S := sumPart clock wait foot (bandIndices N)
  let R := S (returnPart σ hb)
  2*S (eastPart σ) ≤ 3*R ∧ 2*S (outwardPart σ) ≤ 3*R ∧ 256*R^2 ≤ N^3

/-- The three tests imply P ≤ N^(3/2)/4 where the doubled traffic is 2P. -/
theorem return_traffic (σ : SymbolField) (hb : BlockAligned σ) (hr : ReflInvariant σ)
    (clock wait : Nat → Nat) (foot : Nat → List Cell) (N : Nat)
    (test : returnTest σ hb clock wait foot N) :
    4 * (sumPart clock wait foot (bandIndices N) (traffic2 σ))^2 ≤ N^3 := by
  unfold returnTest at test
  dsimp only at test
  rcases test with ⟨east,outward,ret⟩
  let R := sumPart clock wait foot (bandIndices N) (returnPart σ hb)
  have b : sumPart clock wait foot (bandIndices N) (traffic2 σ) ≤ 8*R := by
    rw [traffic_identity σ hb hr]
    unfold R
    omega
  apply Nat.le_trans (Nat.mul_le_mul_left 4 (Nat.pow_le_pow_left b 2))
  rw [Nat.mul_pow 8, ← Nat.mul_assoc, show 4*8^2 = 256 by decide]
  exact ret


/-- The return criterion and width bound pay a whole band with N². -/
theorem return_charge (σ : SymbolField) (hb : BlockAligned σ) (hr : ReflInvariant σ)
    (clock wait : Nat → Nat) (foot : Nat → List Cell) (N w : Nat)
    (widths : ∀ i ∈ bandIndices N, wait i > (foot i).length → span (foot i) ≤ w)
    (hw : w^2 ≤ 4*N)
    (test : returnTest σ hb clock wait foot N) :
    sumPart clock wait foot (bandIndices N) (longFee σ) ≤ N^2 := by
  let p := sumPart clock wait foot (bandIndices N) (traffic2 σ)
  have t : 4*p^2 ≤ N^3 := return_traffic σ hb hr clock wait foot N test
  have z : (w*p)^2 ≤ (N^2)^2 := by
    calc
      _ = w^2 * p^2 := Nat.mul_pow w p 2
      _ ≤ 4*N * p^2 := Nat.mul_le_mul_right _ hw
      _ = N * (4*p^2) := by ac_rfl
      _ ≤ N * N^3 := Nat.mul_le_mul_left _ t
      _ = _ := by
        rw [← Nat.pow_mul, Nat.mul_comm N (N^3), ← Nat.pow_succ]
  apply Nat.le_trans (charge_bound σ clock wait foot w _ widths)
  change w*p ≤ N^2
  simp only [Nat.pow_two] at z ⊢
  exact Nat.le_of_not_lt (fun hn => Nat.not_lt_of_ge z (Nat.mul_lt_mul_of_lt_of_lt hn hn))

/-- Use direct traffic for the first bands and switch to return tests
from N=2048. All data-dependent inequalities remain explicit premises. -/
theorem return_clock (σ : SymbolField) (hb : BlockAligned σ) (hr : ReflInvariant σ)
    (clock wait : Nat → Nat) (foot : Nat → List Cell) (M : Nat) (large : M ≥ 128)
    (start : clock 0 = 0)
    (spacing : ∀ i < M, clock (i+1) = clock i+1+wait i)
    (area : ∀ i < M, (foot i).length = i+1)
    (inside : ∀ i < M, ∀ j < wait i, (W σ (clock i+1+j)).cell ∈ foot i)
    (base : 2*feeSum σ clock wait foot 127 ≤ 128^2)
    (width : ∀ k, ∃ w, (∀ i ∈ bandIndices (edge k), wait i > (foot i).length →
        span (foot i) ≤ w) ∧ w^2 ≤ 4*edge k)
    (small : ∀ k, edge k < 2048 → 16 * (sumPart clock wait foot
        (bandIndices (edge k)) (traffic2 σ))^2 ≤ 9*(edge k)^3)
    (late : ∀ k, 2048 ≤ edge k → returnTest σ hb clock wait foot (edge k)) :
    clock M ≤ 4*M^2 := by
  apply traffic_clock σ clock wait foot M large start spacing area inside base
  intro k
  obtain ⟨w,h₁,h₂⟩ := width k
  refine ⟨w,h₁,h₂,?_⟩
  by_cases h : edge k < 2048
  · exact small k h
  · have h₃ := return_traffic σ hb hr clock wait foot (edge k) (late k (by omega))
    unfold sumPart at h₃
    omega

private theorem two_product (x y : Nat) : 2*(x*y) ≤ x*x+y*y := by
  rcases Nat.le_total x y with h|h
  · obtain ⟨z,rfl⟩ := Nat.exists_eq_add_of_le h
    simp only [Nat.add_mul, Nat.mul_add]
    rw [Nat.mul_comm z x]
    omega
  · obtain ⟨z,rfl⟩ := Nat.exists_eq_add_of_le h
    simp only [Nat.add_mul, Nat.mul_add]
    rw [Nat.mul_comm z y]
    omega

/-- Each of the two comparisons may consume a fresh reserve of N units. -/
theorem reserve_traffic (σ : SymbolField) (hb : BlockAligned σ) (hr : ReflInvariant σ)
    (clock wait : Nat → Nat) (foot : Nat → List Cell) (N : Nat) (hn : 128 ≤ N)
    (R : Nat) (hR : sumPart clock wait foot (bandIndices N) (returnPart σ hb) = R)
    (east : 2*sumPart clock wait foot (bandIndices N) (eastPart σ) ≤ 3*R+N)
    (outward : 2*sumPart clock wait foot (bandIndices N) (outwardPart σ) ≤ 3*R+N)
    (ret : 256*R^2 ≤ N^3) :
    16*(sumPart clock wait foot (bandIndices N) (traffic2 σ))^2 ≤ 9*N^3 := by
  have b : sumPart clock wait foot (bandIndices N) (traffic2 σ) ≤ 8*R+2*N := by
    rw [traffic_identity σ hb hr, hR]
    omega
  apply Nat.le_trans (Nat.mul_le_mul_left 16 (Nat.pow_le_pow_left b 2))
  have cross := two_product (8*R) (2*N)
  have sq : (8*R+2*N)^2 ≤ 2*((8*R)^2+(2*N)^2) := by
    simp only [Nat.pow_two,Nat.add_mul,Nat.mul_add]
    rw [Nat.mul_comm (2*N) (8*R)]
    omega
  apply Nat.le_trans (Nat.mul_le_mul_left 16 sq)
  rw [Nat.mul_pow 8, Nat.mul_pow 2]
  have small : 128*N^2 ≤ N^3 := by
    rw [show N^3 = N*N^2 by rw [Nat.pow_succ,Nat.mul_comm]]
    exact Nat.mul_le_mul_right _ hn
  omega

/-- Run an opening reserve of N units by tracking its used portion d.
Surplus payments cannot bank credit beyond the opening allowance. -/
def fits (f r : Nat → Nat) (N : Nat) : Nat → List Nat → Prop
  | d, [] => d ≤ N
  | d, i::is => d ≤ N ∧ fits f r N (d + 2*f i - 3*r i) is

theorem fits_sum (f r : Nat → Nat) (N d : Nat) (l : List Nat)
    (test : fits f r N d l) :
    d + 2*(l.map f).sum ≤ 3*(l.map r).sum + N := by
  induction l generalizing d with
  | nil => simpa [fits] using test
  | cons i is ih =>
    rw [fits] at test
    have next := ih _ test.2
    simp only [List.map_cons,List.sum_cons]
    omega

def inGap (clock wait : Nat → Nat) (foot : Nat → List Cell)
    (f : Nat → Nat → List Cell → Nat) (i : Nat) := f (clock i+1) (wait i) (foot i)

/-- A pair of running reserve checks suffices to pay the original band. -/
theorem rolling_band (σ : SymbolField) (hb : BlockAligned σ) (hr : ReflInvariant σ)
    (clock wait : Nat → Nat) (foot : Nat → List Cell) (N w : Nat)
    (hn : 128 ≤ N)
    (widths : ∀ i ∈ bandIndices N, wait i > (foot i).length → span (foot i) ≤ w)
    (hw : w^2 ≤ 4*N)
    (east : fits (inGap clock wait foot (eastPart σ))
        (inGap clock wait foot (returnPart σ hb)) N 0 (bandIndices N))
    (outward : fits (inGap clock wait foot (outwardPart σ))
        (inGap clock wait foot (returnPart σ hb)) N 0 (bandIndices N))
    (ret : 256*(sumPart clock wait foot (bandIndices N) (returnPart σ hb))^2 ≤ N^3) :
    2*feeSum σ clock wait foot (2*N-1) ≤
        2*feeSum σ clock wait foot (N-1) + 3*N^2 := by
  have a := fits_sum _ _ _ _ _ east
  have b := fits_sum _ _ _ _ _ outward
  rw [Nat.zero_add] at a b
  exact traffic_band σ clock wait foot N w (by omega) widths hw
    (reserve_traffic σ hb hr clock wait foot N hn _ rfl a b ret)

#print axioms gate_cost
#print axioms return_charge
#print axioms return_clock
#print axioms reserve_traffic
#print axioms rolling_band
end TurmiteLean.Parity.PairedDepartureBudget.CutSurplus.LapRanges.Origin.Distance
