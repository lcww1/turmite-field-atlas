import TurmiteLean.Parity.Realisation
import TurmiteLean.Parity.LapPreservation

/-!
# Block-aligned starts, the actual execution and its complete return sequence

`BlockAligned σ` is THEOREM.md's starting class: symbols 0 or 2 everywhere, finitely many nonzero. It gives
even initial symbols (`BlockAligned.even`) and finite rotor support (`BlockAligned.finiteRotorSupport`). The
actual execution `W σ₀ n` is the existing `run n (initial σ₀ emptyVisited zeroCounters)`: the genuine walker
from the head (0, N) with empty visited set and zero counters; its counters are those updated by the actual
moves (`step`), nothing else.

The lap lengths are the minimal frozen periods of the stage fields `lapIter i σ₀` (`stageLap`, chosen with
`Classical.choice` from `exists_lap`; `Lap.length_unique` shows every lap of a field has the same length, so
the choice is immaterial); `returnTime σ₀ hs i` sums them. `W_returnTime` identifies the actual state at
every return time with the abstract stage state — symbols `lapIter i σ₀` exactly modulo 4, visited set
`visitedIter`, natural-number counters `countersIter` from zero — by induction on i through
`run_add` (execution composition), `lap_final_state` (the exact one-lap realisation, with H1 supplied by the
propagated certificate `stageCertificate`, itself derived from `evenZeroCertificate` by `propagateIter`) and
the finiteness `finiteOrigin_iter`. No finiteness or H1 hypothesis is assumed at a later return.

The return sequence is complete: `returnTime_zero`, `returnTime_lt`, `atOrigin_W_returnTime`,
`no_return_between` and `returns_complete` (every actual head return is some `returnTime i`; unboundedness
comes from `returnTime_ge`, the positive lap lengths). Restarting at a return is literal: the state at
`returnTime i` IS `initial (lapIter i σ₀) (visitedIter i …) (countersIter i …)`.
-/

namespace TurmiteLean.Parity
open Classical

/-! ## Block-aligned starts -/

/-- THEOREM.md's block-aligned starts: every symbol 0 or 2, finitely many nonzero cells. -/
def BlockAligned (σ : SymbolField) : Prop :=
  (∀ x, σ x = 0 ∨ σ x = 2) ∧ FinitePorts {x : Cell // σ x ≠ 0}

theorem BlockAligned.even {σ : SymbolField} (h : BlockAligned σ) (x : Cell) : parity (σ x) = 0 := by
  rcases h.1 x with hx | hx <;> rw [hx] <;> decide

theorem BlockAligned.finiteRotorSupport {σ : SymbolField} (h : BlockAligned σ) : FiniteRotorSupport σ :=
  finitePorts_mono (fun x hx hz => by rw [hz] at hx; exact absurd hx (by decide)) h.2

/-- The blank start. -/
def blank : SymbolField := fun _ => 0

theorem blank_blockAligned : BlockAligned blank :=
  ⟨fun _ => Or.inl rfl, ⟨[], fun x => absurd rfl x.property⟩⟩

/-! ## The actual execution -/

def emptyVisited : Cell → Bool := fun _ => false
def zeroCounters : Counters := fun _ => 0

/-- The actual execution from `σ₀`: the genuine walker at the head (0, N), empty visited set, zero counters. -/
def W (σ₀ : SymbolField) (n : Nat) : WalkerState := run n (initial σ₀ emptyVisited zeroCounters)

/-- Execution composition. -/
theorem run_add (n m : Nat) (w : WalkerState) : run (n + m) w = run m (run n w) := by
  induction m with
  | zero => rfl
  | succ m ih =>
    show step (run (n + m) w) = step (run m (run n w))
    rw [ih]

/-! ## Lap lengths and return times -/

/-- Every lap of a field has the same length: the minimal period is unique. -/
theorem Lap.length_unique {σ : SymbolField} (l1 l2 : Lap σ) : l1.length = l2.length := by
  apply Nat.le_antisymm
  · apply Classical.byContradiction
    intro h
    exact l1.minimal l2.length (by omega) ⟨l2.positive, l2.period⟩
  · apply Classical.byContradiction
    intro h
    exact l2.minimal l1.length (by omega) ⟨l1.positive, l1.period⟩

/-- The lap of the i-th stage field, chosen from its proved existence. -/
noncomputable def stageLap (σ₀ : SymbolField) (hs : FiniteRotorSupport σ₀) (i : Nat) :
    Lap (lapIter i σ₀) :=
  Classical.choice (exists_lap (finiteOrigin_iter i σ₀ hs))

theorem stageLap_length_eq (σ₀ : SymbolField) (hs : FiniteRotorSupport σ₀) (i : Nat)
    (l : Lap (lapIter i σ₀)) : (stageLap σ₀ hs i).length = l.length :=
  Lap.length_unique _ _

/-- The return times: T₀ = 0, T_{i+1} = T_i + the i-th lap length. -/
noncomputable def returnTime (σ₀ : SymbolField) (hs : FiniteRotorSupport σ₀) : Nat → Nat
  | 0 => 0
  | i + 1 => returnTime σ₀ hs i + (stageLap σ₀ hs i).length

theorem returnTime_zero (σ₀ : SymbolField) (hs : FiniteRotorSupport σ₀) : returnTime σ₀ hs 0 = 0 := rfl

theorem returnTime_succ (σ₀ : SymbolField) (hs : FiniteRotorSupport σ₀) (i : Nat) :
    returnTime σ₀ hs (i + 1) = returnTime σ₀ hs i + (stageLap σ₀ hs i).length := rfl

theorem returnTime_lt (σ₀ : SymbolField) (hs : FiniteRotorSupport σ₀) (i : Nat) :
    returnTime σ₀ hs i < returnTime σ₀ hs (i + 1) := by
  rw [returnTime_succ]
  have := (stageLap σ₀ hs i).positive
  omega

/-- Unboundedness from positive lap lengths. -/
theorem returnTime_ge (σ₀ : SymbolField) (hs : FiniteRotorSupport σ₀) (i : Nat) : i ≤ returnTime σ₀ hs i := by
  induction i with
  | zero => exact Nat.le_refl 0
  | succ i ih =>
    have := returnTime_lt σ₀ hs i
    omega

/-! ## Back-iteration forms -/

theorem lapIter_succ' (k : Nat) (σ : SymbolField) : lapIter (k + 1) σ = lapSymbols (lapIter k σ) := by
  induction k generalizing σ with
  | zero => rfl
  | succ k ih => exact ih (lapSymbols σ)

theorem visitedIter_succ' (k : Nat) (σ : SymbolField) (V : Cell → Bool) :
    visitedIter (k + 1) σ V = lapVisited (lapIter k σ) (visitedIter k σ V) := by
  induction k generalizing σ V with
  | zero => rfl
  | succ k ih => exact ih (lapSymbols σ) (lapVisited σ V)

theorem countersIter_succ' (k : Nat) (σ : SymbolField) (t : Counters) :
    countersIter (k + 1) σ t = lapCounters (lapIter k σ) (countersIter k σ t) := by
  induction k generalizing σ t with
  | zero => rfl
  | succ k ih => exact ih (lapSymbols σ) (lapCounters σ t)

theorem labelsIter_succ' (k : Nat) (σ : SymbolField) (τ : Labels) :
    labelsIter (k + 1) σ τ = lapLabels (lapIter k σ) (labelsIter k σ τ) := by
  induction k generalizing σ τ with
  | zero => rfl
  | succ k ih => exact ih (lapSymbols σ) (lapLabels σ τ)

/-! ## The exact state at the end of a lap -/

theorem WalkerState.ext' (w w' : WalkerState) (h1 : w.symbols = w'.symbols) (h2 : w.cell = w'.cell)
    (h3 : w.heading = w'.heading) (h4 : w.visited = w'.visited) (h5 : w.counters = w'.counters) :
    w = w' := by
  cases w; cases w'
  simp only at h1 h2 h3 h4 h5
  rw [h1, h2, h3, h4, h5]

/-- The exact one-lap realisation as a state identity: after one lap the state is the restart at the
abstract lap updates. -/
theorem lap_final_state (σ : SymbolField) (V : Cell → Bool) (t : Counters) (lap : Lap σ) (h1 : H1 σ) :
    run lap.length (initial σ V t) = initial (lapSymbols σ) (lapVisited σ V) (lapCounters σ t) := by
  have inv := prefix_invariant σ V t lap h1 lap.length (Nat.le_refl _)
  have hat : AtOrigin (run lap.length (initial σ V t)) := by
    rw [atOrigin_iff, inv.head]
    exact lap.period
  apply WalkerState.ext'
  · funext x
    rw [inv.symbols x]
    show σ x + increment (visitsBefore σ lap.length x) = σ x + increment (visitCount σ x)
    rw [← lap.occurrences_eq_visitCount x]
    rfl
  · exact hat.1
  · exact hat.2
  · funext x
    rw [inv.visited x]
    show (V x || decide (0 < visitsBefore σ lap.length x)) = (V x || decide (0 < visitCount σ x))
    rw [← lap.occurrences_eq_visitCount x]
    rfl
  · funext p
    rw [inv.counters p]
    show t p + crossingsBefore σ lap.length p = t p + gammaIndicator σ p
    rw [← lap.crossings_eq_gammaIndicator p]
    rfl

/-! ## Stage certificates -/

/-- The certificate at the i-th stage: the initial zero-label certificate propagated i times. -/
noncomputable def stageCertificate (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) :
    Certificate (lapIter i σ₀) (visitedIter i σ₀ emptyVisited) (originIter i 0) :=
  (evenZeroCertificate σ₀ hb.even emptyVisited).propagateIter i

/-- H1 at every stage, derived from the propagated certificate. -/
theorem stageH1 (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) : H1 (lapIter i σ₀) :=
  (stageCertificate σ₀ hb i).h1

/-! ## The return-state identities -/

/-- **The actual state at every return time is the abstract stage state**: symbols `lapIter i σ₀`, head
(0, N), visited set `visitedIter`, counters `countersIter` from zero. -/
theorem W_returnTime (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) :
    W σ₀ (returnTime σ₀ hb.finiteRotorSupport i) =
      initial (lapIter i σ₀) (visitedIter i σ₀ emptyVisited) (countersIter i σ₀ zeroCounters) := by
  induction i with
  | zero => rfl
  | succ i ih =>
    show run (returnTime σ₀ hb.finiteRotorSupport i + (stageLap σ₀ hb.finiteRotorSupport i).length)
      (initial σ₀ emptyVisited zeroCounters) = _
    rw [run_add]
    show run (stageLap σ₀ hb.finiteRotorSupport i).length (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)) = _
    rw [ih, lap_final_state _ _ _ (stageLap σ₀ hb.finiteRotorSupport i) (stageH1 σ₀ hb i),
      lapIter_succ', visitedIter_succ', countersIter_succ']

theorem W_returnTime_symbols (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) :
    (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).symbols = lapIter i σ₀ := by
  rw [W_returnTime σ₀ hb i]; rfl

theorem W_returnTime_visited (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) :
    (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).visited = visitedIter i σ₀ emptyVisited := by
  rw [W_returnTime σ₀ hb i]; rfl

theorem W_returnTime_counters (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) :
    (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).counters = countersIter i σ₀ zeroCounters := by
  rw [W_returnTime σ₀ hb i]; rfl

/-- Finite rotor support persists at every return. -/
theorem W_returnTime_finiteRotorSupport (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) :
    FiniteRotorSupport (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).symbols := by
  rw [W_returnTime_symbols σ₀ hb i]
  exact finiteRotorSupport_iter i σ₀ hb.finiteRotorSupport

/-- H1 holds at every return for the actual symbols. -/
theorem W_returnTime_h1 (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) :
    H1 (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)).symbols := by
  rw [W_returnTime_symbols σ₀ hb i]
  exact stageH1 σ₀ hb i

/-! ## The complete return sequence -/

theorem atOrigin_W_returnTime (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i : Nat) :
    AtOrigin (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)) := by
  rw [W_returnTime σ₀ hb i]
  exact ⟨rfl, rfl⟩

/-- The actual state at `T_i + m` is the restart at the i-th stage run for `m` steps. -/
theorem W_returnTime_add (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i m : Nat) :
    W σ₀ (returnTime σ₀ hb.finiteRotorSupport i + m) =
      run m (initial (lapIter i σ₀) (visitedIter i σ₀ emptyVisited) (countersIter i σ₀ zeroCounters)) := by
  unfold W
  rw [run_add]
  show run m (W σ₀ (returnTime σ₀ hb.finiteRotorSupport i)) = _
  rw [W_returnTime σ₀ hb i]

/-- No head return strictly between consecutive return times. -/
theorem no_return_between (σ₀ : SymbolField) (hb : BlockAligned σ₀) (i n : Nat)
    (h1 : returnTime σ₀ hb.finiteRotorSupport i < n) (h2 : n < returnTime σ₀ hb.finiteRotorSupport (i + 1)) :
    ¬ AtOrigin (W σ₀ n) := by
  obtain ⟨m, hm⟩ : ∃ m, n = returnTime σ₀ hb.finiteRotorSupport i + m :=
    ⟨n - returnTime σ₀ hb.finiteRotorSupport i, by omega⟩
  rw [returnTime_succ] at h2
  have hm0 : 0 < m := by omega
  have hmL : m < (stageLap σ₀ hb.finiteRotorSupport i).length := by omega
  intro hat
  rw [hm, W_returnTime_add σ₀ hb i m, atOrigin_iff,
    (prefix_invariant _ _ _ (stageLap σ₀ hb.finiteRotorSupport i) (stageH1 σ₀ hb i) m
      (Nat.le_of_lt hmL)).head] at hat
  exact (stageLap σ₀ hb.finiteRotorSupport i).not_axis_of_lt m hm0 hmL hat

/-- **Completeness of the return sequence**: every actual head return is some `returnTime i`. -/
theorem returns_complete (σ₀ : SymbolField) (hb : BlockAligned σ₀) (n : Nat) (hat : AtOrigin (W σ₀ n)) :
    ∃ i, n = returnTime σ₀ hb.finiteRotorSupport i := by
  obtain ⟨i, hi, hmin⟩ := exists_least_nat (fun i => n < returnTime σ₀ hb.finiteRotorSupport i)
    ⟨n + 1, by have := returnTime_ge σ₀ hb.finiteRotorSupport (n + 1); omega⟩
  cases i with
  | zero =>
    rw [returnTime_zero] at hi
    omega
  | succ j =>
    have hle : returnTime σ₀ hb.finiteRotorSupport j ≤ n :=
      Nat.le_of_not_lt (hmin j (Nat.lt_succ_self j))
    rcases Nat.lt_or_eq_of_le hle with hlt | heq
    · exact absurd hat (no_return_between σ₀ hb j n hlt hi)
    · exact ⟨j, heq.symm⟩

end TurmiteLean.Parity
