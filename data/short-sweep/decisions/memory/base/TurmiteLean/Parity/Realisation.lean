import TurmiteLean.Parity.Walker
import TurmiteLean.Parity.Itinerary
import TurmiteLean.Parity.Propagation

/-!
# The conditional one-lap realisation theorem

Under `FiniteOrigin σ` (the origin component of `tiling σ` is finite) and `H1 σ` (every cell passed twice by
the origin curve has even symbol) the actual walker started at the head (0, N) with symbols `σ` follows the
frozen directed itinerary of the axis edge for exactly one period `L`, returns the head to (0, N) at time `L`
and not before, and its final symbols, visited set and counters are the abstract lap updates `lapSymbols σ`,
`lapVisited σ V` and `lapCounters σ t` (`one_lap_realisation`).

The proof is a prefix induction (`Prefix`, `step_realises`): at every time `n < L` the head is the n-th
itinerary half-edge, each symbol is its initial value plus the number of previous visits, the visited set is
the initial one plus the cells visited so far, and the counters are the initial ones plus the crossings of the
moves taken. At the next itinerary cell the number of previous visits is 0 or 1 (`visitsBefore` is bounded
by the cell's occurrences, which equal `visitCount σ x ≤ 2`); in the second case the cell is doubly passed by
the frozen curve, so H1 makes its initial symbol even and one increment preserves its rotor
(`rotorOf_visits`); hence the actual move is the frozen move.

The axis-edge convention: the initial head (0, N) is the incoming half-edge `axisEdge = ⟨(0, 0), south⟩`;
the return at time `L` is `incoming (run L …) = axisEdge`, i.e. the head is again (0, N), which is the
manuscript's "return" of the head — not equality of the whole state. The initial incoming axis edge is not
counted as a crossing; the last move of the lap crosses it once.

Nothing here assumes a certificate, block alignment, reachability or the reflection symmetry. The
hypotheses `V` and `t` are arbitrary; cross-consistency of `t` is preserved (`run_crossConsistent`) but not
needed for the update equalities. `Certificate.h1` derives H1 from an existing certificate.
-/

namespace TurmiteLean.Parity
open Classical

/-- H1 at the initial configuration: a cell passed twice by the origin curve has even symbol. -/
def H1 (σ : SymbolField) : Prop := ∀ x, visitCount σ x = 2 → parity (σ x) = 0

theorem increment_succ (v : Nat) : increment (v + 1) = increment v + 1 := by
  apply Fin.ext
  (try simp [increment, Fin.val_add]) <;> omega

theorem symbol_add_assoc (a b c : Symbol) : a + b + c = a + (b + c) := by
  revert a b c; decide

/-- Under H1, at most one previous visit within the lap leaves the rotor unchanged. -/
theorem rotorOf_visits (σ : SymbolField) (h1 : H1 σ) (x : Cell) (v : Nat)
    (hv : v + 1 ≤ visitCount σ x) : rotorOf (σ x + increment v) = rotorOf (σ x) := by
  have hle := visitCount_le_two σ x
  rcases Nat.lt_or_ge v 1 with h | h
  · have : v = 0 := by omega
    rw [this, add_increment_zero]
  · have : v = 1 := by omega
    rw [this, rotorOf_add_one]
    have h2 : visitCount σ x = 2 := by omega
    rw [h1 x h2]
    simp

/-- The prefix invariant at time `n`. -/
structure Prefix (σ : SymbolField) (V : Cell → Bool) (t : Counters) (n : Nat) : Prop where
  head : incoming (run n (initial σ V t)) = itinerary σ n
  symbols : ∀ x, (run n (initial σ V t)).symbols x = σ x + increment (visitsBefore σ n x)
  visited : ∀ x, (run n (initial σ V t)).visited x = (V x || decide (0 < visitsBefore σ n x))
  counters : ∀ p, (run n (initial σ V t)).counters p = t p + crossingsBefore σ n p

theorem prefix_zero (σ : SymbolField) (V : Cell → Bool) (t : Counters) : Prefix σ V t 0 where
  head := rfl
  symbols := fun x => by
    show σ x = σ x + increment (visitsBefore σ 0 x)
    rw [visitsBefore_zero, add_increment_zero]
  visited := fun x => by
    show V x = (V x || decide (0 < visitsBefore σ 0 x))
    rw [visitsBefore_zero]
    simp
  counters := fun p => by
    show t p = t p + crossingsBefore σ 0 p
    rw [crossingsBefore_zero, Nat.add_zero]

/-- One actual step from a state satisfying the invariant at time `n < L` realises the frozen move. -/
theorem step_realises (σ : SymbolField) (V : Cell → Bool) (t : Counters) (lap : Lap σ) (h1 : H1 σ)
    (n : Nat) (hn : n < lap.length) (w : WalkerState)
    (hhead : incoming w = itinerary σ n)
    (hsym : ∀ x, w.symbols x = σ x + increment (visitsBefore σ n x))
    (hvisit : ∀ x, w.visited x = (V x || decide (0 < visitsBefore σ n x)))
    (hcount : ∀ p, w.counters p = t p + crossingsBefore σ n p) :
    incoming (step w) = itinerary σ (n + 1) ∧
    (∀ x, (step w).symbols x = σ x + increment (visitsBefore σ (n + 1) x)) ∧
    (∀ x, (step w).visited x = (V x || decide (0 < visitsBefore σ (n + 1) x))) ∧
    (∀ p, (step w).counters p = t p + crossingsBefore σ (n + 1) p) := by
  have hcell : w.cell = (itinerary σ n).cell := congrArg HalfEdge.cell hhead
  have hside : w.heading.opposite = (itinerary σ n).side := congrArg HalfEdge.side hhead
  have harr : Arrival w := by
    rw [arrival_iff_isEntry, hhead]
    exact itinerary_entry σ n
  -- the number of previous visits of the current cell is at most one
  have hvis : visitsBefore σ n w.cell + 1 ≤ visitCount σ w.cell := by
    rw [← lap.occurrences_eq_visitCount]
    unfold Lap.occurrences
    have h := visitsBefore_succ σ n w.cell
    have hc : (itinerary σ n).cell = w.cell := hcell.symm
    simp only [hc, ↓reduceIte] at h
    rw [← h]
    exact visitsBefore_mono σ (by omega : n + 1 ≤ lap.length) w.cell
  have hrot : rotorOf (w.symbols w.cell) = rotorOf (σ w.cell) := by
    rw [hsym w.cell]
    exact rotorOf_visits σ h1 w.cell _ hvis
  have htile : tiling w.symbols w.cell = tiling σ w.cell := by
    rw [tiling_apply, tiling_apply, hrot]
  -- the actual exit half-edge is the frozen one
  have hexit : (⟨w.cell, exitSide w⟩ : LatticeHalfEdge) = (tiling σ).internal (itinerary σ n) := by
    rw [exit_eq_internal w harr]
    show (⟨w.cell, (tiling w.symbols w.cell).mate w.heading.opposite⟩ : LatticeHalfEdge) =
      ⟨(itinerary σ n).cell, (tiling σ (itinerary σ n).cell).mate (itinerary σ n).side⟩
    rw [htile, hside, hcell]
  have hnext : incoming (step w) = itinerary σ (n + 1) := by
    rw [itinerary_succ, ← hexit]
    rfl
  refine ⟨hnext, ?_, ?_, ?_⟩
  · intro x
    show (if x = w.cell then w.symbols x + 1 else w.symbols x) =
      σ x + increment (visitsBefore σ (n + 1) x)
    rw [visitsBefore_succ, hsym x]
    by_cases hx : x = w.cell
    · have hx' : (itinerary σ n).cell = x := by rw [← hcell]; exact hx.symm
      simp only [hx', hx, ↓reduceIte]
      rw [increment_succ, symbol_add_assoc]
    · have hx' : ¬ (itinerary σ n).cell = x := fun h => hx (by rw [hcell]; exact h.symm)
      simp only [hx', hx, ↓reduceIte, Nat.add_zero]
  · intro x
    show (w.visited x || decide (x = w.cell)) = (V x || decide (0 < visitsBefore σ (n + 1) x))
    rw [hvisit x, visitsBefore_succ]
    by_cases hx : x = w.cell
    · have hx' : (itinerary σ n).cell = x := by rw [← hcell]; exact hx.symm
      simp [hx', hx]
    · have hx' : ¬ (itinerary σ n).cell = x := fun h => hx (by rw [hcell]; exact h.symm)
      simp [hx', hx]
  · intro p
    show w.counters p + (if p = ⟨w.cell, exitSide w⟩ ∨ p = cross ⟨w.cell, exitSide w⟩ then 1 else 0) =
      t p + crossingsBefore σ (n + 1) p
    rw [hcount p, crossingsBefore_succ, hexit, ← itinerary_succ, Nat.add_assoc]
    have key : (p = (tiling σ).internal (itinerary σ n) ∨ p = itinerary σ (n + 1)) ↔
        ((tiling σ).internal (itinerary σ n) = p ∨ itinerary σ (n + 1) = p) :=
      ⟨fun h => h.elim (fun h => Or.inl h.symm) (fun h => Or.inr h.symm),
       fun h => h.elim (fun h => Or.inl h.symm) (fun h => Or.inr h.symm)⟩
    simp only [key]

theorem prefix_succ (σ : SymbolField) (V : Cell → Bool) (t : Counters) (lap : Lap σ) (h1 : H1 σ)
    (n : Nat) (hn : n < lap.length) (ih : Prefix σ V t n) : Prefix σ V t (n + 1) := by
  obtain ⟨h0, h1', h2, h3⟩ :=
    step_realises σ V t lap h1 n hn (run n (initial σ V t)) ih.head ih.symbols ih.visited ih.counters
  exact ⟨h0, h1', h2, h3⟩

/-- The invariant holds up to the end of the lap. -/
theorem prefix_invariant (σ : SymbolField) (V : Cell → Bool) (t : Counters) (lap : Lap σ) (h1 : H1 σ) :
    ∀ n, n ≤ lap.length → Prefix σ V t n
  | 0, _ => prefix_zero σ V t
  | n + 1, h => prefix_succ σ V t lap h1 n (by omega) (prefix_invariant σ V t lap h1 n (by omega))

/-- **The conditional one-lap realisation theorem.** Under a finite origin component and H1, there is a
positive `L` such that the itinerary over `[0, L)` is one directed traversal of the origin curve (injective,
reaching every entry half-edge of the curve exactly once, with the axis edge recurring exactly at `L`), the
actual walker's head follows it for `n ≤ L`, the head first returns to (0, N) at time `L`, and the final
symbols, visited set and counters are the abstract lap updates. -/
theorem one_lap_realisation (σ : SymbolField) (V : Cell → Bool) (t : Counters)
    (hfin : FiniteOrigin σ) (h1 : H1 σ) :
    ∃ L : Nat, 0 < L ∧
      (∀ i j, i < L → j < L → itinerary σ i = itinerary σ j → i = j) ∧
      (∀ p, TruchetOrientation.isEntry p = true →
        (OnGamma σ p ↔ ∃ n, n < L ∧ itinerary σ n = p)) ∧
      itinerary σ L = axisEdge ∧
      (∀ n, 0 < n → n < L → itinerary σ n ≠ axisEdge) ∧
      (∀ n, n ≤ L → incoming (run n (initial σ V t)) = itinerary σ n) ∧
      AtOrigin (run L (initial σ V t)) ∧
      (∀ n, 0 < n → n < L → ¬ AtOrigin (run n (initial σ V t))) ∧
      (run L (initial σ V t)).symbols = lapSymbols σ ∧
      (run L (initial σ V t)).visited = lapVisited σ V ∧
      (run L (initial σ V t)).counters = lapCounters σ t := by
  obtain ⟨lap⟩ := exists_lap hfin
  have inv := prefix_invariant σ V t lap h1
  refine ⟨lap.length, lap.positive, lap.injective, lap.onGamma_entry_iff, lap.period,
    lap.not_axis_of_lt, fun n hn => (inv n hn).head, ?_, ?_, ?_, ?_, ?_⟩
  · rw [atOrigin_iff, (inv lap.length (Nat.le_refl _)).head]
    exact lap.period
  · intro n h0 hn hat
    rw [atOrigin_iff, (inv n (Nat.le_of_lt hn)).head] at hat
    exact lap.not_axis_of_lt n h0 hn hat
  · funext x
    rw [(inv lap.length (Nat.le_refl _)).symbols x]
    show σ x + increment (visitsBefore σ lap.length x) = σ x + increment (visitCount σ x)
    rw [← lap.occurrences_eq_visitCount x]
    rfl
  · funext x
    rw [(inv lap.length (Nat.le_refl _)).visited x]
    show (V x || decide (0 < visitsBefore σ lap.length x)) = (V x || decide (0 < visitCount σ x))
    rw [← lap.occurrences_eq_visitCount x]
    rfl
  · funext p
    rw [(inv lap.length (Nat.le_refl _)).counters p]
    show t p + crossingsBefore σ lap.length p = t p + gammaIndicator σ p
    rw [← lap.crossings_eq_gammaIndicator p]
    rfl

/-- The abstract counter update keeps cross-consistency, as the actual steps do. -/
theorem lapCounters_crossConsistent (σ : SymbolField) (t : Counters) (h : CrossConsistent t) :
    CrossConsistent (lapCounters σ t) := by
  intro p
  unfold lapCounters
  rw [h p]
  by_cases hp : OnGamma σ p
  · rw [gammaIndicator_of σ _ hp, gammaIndicator_of σ _ ((onGamma_cross σ p).mpr hp)]
  · rw [gammaIndicator_of_not σ _ hp, gammaIndicator_of_not σ _ (fun h' => hp ((onGamma_cross σ p).mp h'))]

/-- H1 follows from any certificate: a doubly passed cell has both arc labels equal to the origin label. -/
theorem Certificate.h1 {σ : SymbolField} {V : Cell → Bool} {o : Parity} (C : Certificate σ V o) :
    H1 σ := by
  intro x hx
  have hall := (visitCount_two_iff σ x).mp hx
  rw [C.cell_equation x, C.gamma_label (hall _), C.gamma_label (hall _)]
  exact parity_double o

/-- The realisation theorem under a certificate (H1 derived) — a corollary, not the principal statement. -/
theorem one_lap_realisation_of_certificate {σ : SymbolField} {V : Cell → Bool} {o : Parity}
    (C : Certificate σ V o) (t : Counters) (hfin : FiniteOrigin σ) :
    ∃ L : Nat, 0 < L ∧
      (∀ i j, i < L → j < L → itinerary σ i = itinerary σ j → i = j) ∧
      (∀ p, TruchetOrientation.isEntry p = true →
        (OnGamma σ p ↔ ∃ n, n < L ∧ itinerary σ n = p)) ∧
      itinerary σ L = axisEdge ∧
      (∀ n, 0 < n → n < L → itinerary σ n ≠ axisEdge) ∧
      (∀ n, n ≤ L → incoming (run n (initial σ V t)) = itinerary σ n) ∧
      AtOrigin (run L (initial σ V t)) ∧
      (∀ n, 0 < n → n < L → ¬ AtOrigin (run n (initial σ V t))) ∧
      (run L (initial σ V t)).symbols = lapSymbols σ ∧
      (run L (initial σ V t)).visited = lapVisited σ V ∧
      (run L (initial σ V t)).counters = lapCounters σ t :=
  one_lap_realisation σ V t hfin C.h1

end TurmiteLean.Parity
