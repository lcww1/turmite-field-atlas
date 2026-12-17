import TurmiteLean.Parity.Returns
import TurmiteLean.Parity.Decision

/-!
# The certificate is the actual crossing history

At every return `T_i` of the actual execution from a block-aligned start, the i-th stage certificate — the
initial zero-label certificate propagated i times — has labels equal to the actual crossing counts modulo 2
(`stageCertificate_eq_history`): this is a conclusion from the zero initial labels and counters, the exact
one-lap realisation (`W_returnTime`) and `lapLabels_eq_counters_mod`, not a field or an input.

The actual counters are the counts of the moves crossing each physical edge (`counters_eq_moves`): time
zero contributes no crossing, and each completed lap contributes exactly one crossing of the axis edge
(`counters_axis_returnTime : (W T_i).counters axisEdge = i`). The visited set at time `n` is the set of cells at
which a step was taken before `n` (`visited_iff_stepped`).

Consequences at every return, stated for the actual counters and symbols: crossing parity is constant along
every frozen curve (`history_constant_on_curve`), the cell parity identity (PI) holds
(`history_cell_equation`), the origin-curve label is i mod 2 (`history_origin_label`), labels vanish through
unvisited cells (`history_unvisited`), and doubly passed origin-curve cells have even symbols
(`history_doubly_passed_even`). The blank-start corollary instantiates σ₀ = 0. No reflection symmetry enters.
-/

namespace TurmiteLean.Parity
open Classical

/-! ## The actual counters count the moves crossing an edge -/

/-- The move at time `k` crosses the physical edge of `p`. -/
def crossesAt (w : WalkerState) (k : Nat) (p : LatticeHalfEdge) : Prop :=
  p = ⟨(run k w).cell, exitSide (run k w)⟩ ∨ p = cross ⟨(run k w).cell, exitSide (run k w)⟩

/-- The counters are the initial counters plus the number of moves crossing the edge. -/
theorem counters_eq_moves (w : WalkerState) (n : Nat) (p : LatticeHalfEdge) :
    (run n w).counters p = w.counters p + (List.range n).countP (fun k => decide (crossesAt w k p)) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [run_succ]
    show (run n w).counters p + (if p = ⟨(run n w).cell, exitSide (run n w)⟩ ∨
      p = cross ⟨(run n w).cell, exitSide (run n w)⟩ then 1 else 0) = _
    rw [ih, List.range_succ, List.countP_append, List.countP_cons, List.countP_nil]
    by_cases h : crossesAt w n p
    · have h' := h
      unfold crossesAt at h'
      (try simp [h', h]) <;> omega
    · have h' := h
      unfold crossesAt at h'
      (try simp [h', h]) <;> omega

/-- The actual execution's counters are exactly the move counts (time zero contributes nothing). -/
theorem W_counters_eq_moves (σ₀ : SymbolField) (n : Nat) (p : LatticeHalfEdge) :
    (W σ₀ n).counters p =
      (List.range n).countP (fun k => decide (crossesAt (initial σ₀ emptyVisited zeroCounters) k p)) := by
  unfold W
  rw [counters_eq_moves]
  show zeroCounters p + _ = _
  unfold zeroCounters
  rw [Nat.zero_add]

/-- The visited set at time `n`: the cells at which a step was taken before `n`. -/
theorem visited_iff_stepped (w : WalkerState) (n : Nat) (x : Cell) :
    (run n w).visited x = true ↔ w.visited x = true ∨ ∃ k, k < n ∧ (run k w).cell = x := by
  induction n with
  | zero =>
    simp
  | succ n ih =>
    show ((run n w).visited x || decide (x = (run n w).cell)) = true ↔ _
    rw [Bool.or_eq_true, ih]
    constructor
    · rintro ((h | ⟨k, hk, hx⟩) | h)
      · exact Or.inl h
      · exact Or.inr ⟨k, by omega, hx⟩
      · exact Or.inr ⟨n, Nat.lt_succ_self n, (of_decide_eq_true h).symm⟩
    · rintro (h | ⟨k, hk, hx⟩)
      · exact Or.inl (Or.inl h)
      · by_cases hkn : k < n
        · exact Or.inl (Or.inr ⟨k, hkn, hx⟩)
        · have : k = n := by omega
          subst this
          exact Or.inr (by simp [hx])

/-- The actual execution's visited set: the cells stepped at before `n` (nothing is visited at time 0). -/
theorem W_visited_iff (σ₀ : SymbolField) (n : Nat) (x : Cell) :
    (W σ₀ n).visited x = true ↔ ∃ k, k < n ∧ (W σ₀ k).cell = x := by
  unfold W
  rw [visited_iff_stepped]
  simp [initial, emptyVisited]

/-! ## The certificate equals the actual crossing history modulo 2 -/

/-- The stage certificate's labels are the stage counters modulo 2. -/
theorem stageCertificate_τ (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) (p : LatticeHalfEdge) :
    (stageCertificate σ₀ hb i).τ p = ⟨countersIter i σ₀ zeroCounters p % 2, Nat.mod_lt _ (by decide)⟩ := by
  induction i generalizing p with
  | zero => rfl
  | succ i ih =>
    show ((evenZeroCertificate σ₀ hb.even emptyVisited).propagateIter (i + 1)).τ p = _
    rw [Certificate.propagateIter_τ, labelsIter_succ', countersIter_succ']
    apply lapLabels_eq_counters_mod
    intro q
    have hq := ih q
    unfold stageCertificate at hq
    rw [Certificate.propagateIter_τ] at hq
    exact hq

/-- **The certificate is the actual crossing history**: at every return the propagated label of a
half-edge is the actual crossing count of its physical edge modulo 2. -/
theorem stageCertificate_eq_history (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat)
    (p : LatticeHalfEdge) :
    (stageCertificate σ₀ hb i).τ p =
      ⟨(W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).counters p % 2, Nat.mod_lt _ (by decide)⟩ := by
  rw [W_returnTime_counters σ₀ hb i]
  exact stageCertificate_τ σ₀ hb i p

/-- Each completed lap crosses the axis edge exactly once: the actual axis count at `T_i` is `i`. -/
theorem counters_axis_returnTime (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) :
    (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).counters axisEdge = i := by
  rw [W_returnTime_counters σ₀ hb i]
  induction i with
  | zero => rfl
  | succ i ih =>
    rw [countersIter_succ']
    show countersIter i σ₀ zeroCounters axisEdge + gammaIndicator (lapIter i σ₀) axisEdge = i + 1
    rw [ih, gammaIndicator_of _ _ (onGamma_axis _)]

/-! ## Consequences at every return, for the actual execution -/

/-- Actual crossing parity is constant along each frozen curve of the return's tiling. -/
theorem history_constant_on_curve (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat)
    {p q : LatticeHalfEdge} (h : (tiling (lapIter i σ₀)).CurveConnected p q) :
    (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).counters p % 2 =
      (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).counters q % 2 := by
  have := (stageCertificate σ₀ hb i).constant_on_connected h
  rw [stageCertificate_eq_history σ₀ hb i, stageCertificate_eq_history σ₀ hb i] at this
  exact congrArg Fin.val this

/-- The cell parity identity (PI) for the actual symbols and counters. -/
theorem history_cell_equation (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) (x : Cell) :
    parity ((W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).symbols x) =
      (⟨(W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).counters ⟨x, (entryPair (oddColour x)).1⟩ % 2,
          Nat.mod_lt _ (by decide)⟩ : Parity) +
        ⟨(W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).counters ⟨x, (entryPair (oddColour x)).2⟩ % 2,
          Nat.mod_lt _ (by decide)⟩ := by
  rw [W_returnTime_symbols σ₀ hb i, ← stageCertificate_eq_history σ₀ hb i, ← stageCertificate_eq_history σ₀ hb i]
  exact (stageCertificate σ₀ hb i).cell_equation x

/-- The origin-curve label at the i-th return is i mod 2. -/
theorem history_origin_label (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) :
    (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).counters axisEdge % 2 = i % 2 := by
  rw [counters_axis_returnTime σ₀ hb i]

/-- The origin label of the stage certificate is i mod 2 as well. -/
theorem stageCertificate_origin (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) :
    (stageCertificate σ₀ hb i).τ axisEdge = natParity i := by
  rw [(stageCertificate σ₀ hb i).origin_label, originIter_eq, parity_zero_add]

/-- Labels vanish through unvisited cells: every edge of a cell unvisited at the return has even count. -/
theorem history_unvisited (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) (x : Cell)
    (hx : (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).visited x = false) (s : Side) :
    (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).counters ⟨x, s⟩ % 2 = 0 := by
  rw [W_returnTime_visited σ₀ hb i] at hx
  have := (stageCertificate σ₀ hb i).unvisited_zero x hx s
  rw [stageCertificate_eq_history σ₀ hb i] at this
  exact congrArg Fin.val this

/-- Doubly passed cells of the origin curve have even actual symbols at every return. -/
theorem history_doubly_passed_even (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) (x : Cell)
    (h : visitCount (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).symbols x = 2) :
    parity ((W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).symbols x) = 0 :=
  W_returnTime_h1 σ₀ hb i x h

/-! ## The blank start -/

/-- The blank-start corollary: the complete return sequence and the history identification for σ₀ = 0. -/
theorem blank_returns (i : Nat) :
    AtOrigin (W blank (returnTime blank blank_blockAligned.finiteRotorSupport i)) ∧
    (W blank (returnTime blank blank_blockAligned.finiteRotorSupport i)).symbols = lapIter i blank ∧
    (∀ n, AtOrigin (W blank n) → ∃ j, n = returnTime blank blank_blockAligned.finiteRotorSupport j) ∧
    (∀ p, (stageCertificate blank blank_blockAligned i).τ p =
      ⟨(W blank (returnTime blank blank_blockAligned.finiteRotorSupport i)).counters p % 2,
        Nat.mod_lt _ (by decide)⟩) :=
  ⟨atOrigin_W_returnTime blank blank_blockAligned i, W_returnTime_symbols blank blank_blockAligned i,
    fun n hn => returns_complete blank blank_blockAligned n hn,
    fun p => stageCertificate_eq_history blank blank_blockAligned i p⟩

end TurmiteLean.Parity
