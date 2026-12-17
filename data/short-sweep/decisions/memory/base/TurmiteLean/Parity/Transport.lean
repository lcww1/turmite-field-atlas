import TurmiteLean.Parity.Propagation

/-!
# P1 — edge-parity transport through untouched cells

A cell untouched by a lap (`Untouched`: no arc of it lies on Γ) keeps its symbol, its tile, its four
abstract crossing counters and its four labels (`untouched_*`). `lapIter` iterates the bounded lap; for a
cell untouched by every lap of a finite interval (`UntouchedDuring σ k x`: untouched at stages 0, …, k − 1),
`iter_symbol`, `iter_tile`, `iter_counters`, `iter_labels` and `iter_visited` give the k-lap statements, and
`iter_curveLabel` gives the manuscript's P1(c): the initial and final curve labels through each arc of the
cell agree — stated for the curve components of the two tilings, which may differ as sets elsewhere.

The counters are abstract: `countersIter` follows the recurrence `t′ = t + [· ∈ Γ]`; its identification with
the walker's actual crossing counts is the unformalised history bridge (see the report). `iter_labels` is the
parity statement; `iter_counters` is the count statement for these abstract counters.
-/

namespace TurmiteLean.Parity
open Classical

/-- A cell untouched by the lap: none of its arcs lies on Γ(σ). -/
def Untouched (σ : SymbolField) (x : Cell) : Prop := visitCount σ x = 0

theorem untouched_iff (σ : SymbolField) (x : Cell) :
    Untouched σ x ↔ ∀ s, ¬ OnGamma σ ⟨x, s⟩ := visitCount_zero_iff σ x

variable {σ : SymbolField} {x : Cell}

theorem untouched_symbol (h : Untouched σ x) : lapSymbols σ x = σ x := by
  unfold lapSymbols
  rw [show visitCount σ x = 0 from h, add_increment_zero]

theorem untouched_not_exchanged (h : Untouched σ x) : ¬ Exchanged σ x :=
  not_exchanged_of_zero σ x h

theorem untouched_tile (h : Untouched σ x) : tiling (lapSymbols σ) x = tiling σ x :=
  tiling_lap_of_not σ x (untouched_not_exchanged h)

theorem untouched_counters (h : Untouched σ x) (t : Counters) (s : Side) :
    lapCounters σ t ⟨x, s⟩ = t ⟨x, s⟩ := by
  unfold lapCounters
  rw [gammaIndicator_of_not σ _ ((untouched_iff σ x).mp h s), Nat.add_zero]

theorem untouched_labels (h : Untouched σ x) (τ : Labels) (s : Side) :
    lapLabels σ τ ⟨x, s⟩ = τ ⟨x, s⟩ := by
  unfold lapLabels
  rw [gammaParity_of_not σ _ ((untouched_iff σ x).mp h s), parity_add_zero]

theorem untouched_visited (h : Untouched σ x) (V : Cell → Bool) : lapVisited σ V x = V x := by
  unfold lapVisited
  rw [show visitCount σ x = 0 from h]
  simp

/-! ## Finite iteration of the bounded lap -/

/-- The symbol field after `k` bounded laps. -/
noncomputable def lapIter : Nat → SymbolField → SymbolField
  | 0, σ => σ
  | k + 1, σ => lapIter k (lapSymbols σ)

noncomputable def visitedIter : Nat → SymbolField → (Cell → Bool) → (Cell → Bool)
  | 0, _, V => V
  | k + 1, σ, V => visitedIter k (lapSymbols σ) (lapVisited σ V)

noncomputable def countersIter : Nat → SymbolField → Counters → Counters
  | 0, _, t => t
  | k + 1, σ, t => countersIter k (lapSymbols σ) (lapCounters σ t)

noncomputable def labelsIter : Nat → SymbolField → Labels → Labels
  | 0, _, τ => τ
  | k + 1, σ, τ => labelsIter k (lapSymbols σ) (lapLabels σ τ)

def originIter : Nat → Parity → Parity
  | 0, o => o
  | k + 1, o => originIter k (o + 1)

/-- The parity of a natural number. -/
def natParity (k : Nat) : Parity := ⟨k % 2, Nat.mod_lt _ (by decide)⟩

theorem natParity_succ (k : Nat) : natParity (k + 1) = natParity k + 1 := by
  apply Fin.ext
  (try simp [natParity, Fin.val_add]) <;> omega

theorem parity_add_assoc (a b c : Parity) : a + b + c = a + (b + c) := by
  revert a b c; decide

theorem originIter_eq : ∀ (k : Nat) (o : Parity), originIter k o = o + natParity k
  | 0, o => by
      change o = o + natParity 0
      rw [show natParity 0 = 0 from rfl, parity_add_zero]
  | k + 1, o => by
      change originIter k (o + 1) = o + natParity (k + 1)
      rw [originIter_eq k (o + 1), natParity_succ, parity_add_assoc, parity_add_comm 1 (natParity k)]

/-- Iterated propagation (P0′ applied `k` times). -/
noncomputable def Certificate.propagateIter :
    ∀ (k : Nat) {σ : SymbolField} {V : Cell → Bool} {o : Parity},
      Certificate σ V o → Certificate (lapIter k σ) (visitedIter k σ V) (originIter k o)
  | 0, _, _, _, C => C
  | k + 1, _, _, _, C => Certificate.propagateIter k C.propagate

theorem Certificate.propagateIter_τ :
    ∀ (k : Nat) {σ : SymbolField} {V : Cell → Bool} {o : Parity} (C : Certificate σ V o),
      (C.propagateIter k).τ = labelsIter k σ C.τ
  | 0, _, _, _, _ => rfl
  | k + 1, _, _, _, C => Certificate.propagateIter_τ k C.propagate

/-- Untouched at every stage `0, …, k − 1` of the iteration. -/
def UntouchedDuring (σ : SymbolField) (k : Nat) (x : Cell) : Prop :=
  ∀ j, j < k → Untouched (lapIter j σ) x

theorem untouchedDuring_zero (σ : SymbolField) (x : Cell) : UntouchedDuring σ 0 x :=
  fun j hj => absurd hj (Nat.not_lt_zero j)

theorem untouchedDuring_succ_iff (σ : SymbolField) (k : Nat) (x : Cell) :
    UntouchedDuring σ (k + 1) x ↔ Untouched σ x ∧ UntouchedDuring (lapSymbols σ) k x := by
  constructor
  · intro h
    refine ⟨h 0 (by omega), ?_⟩
    intro j hj
    exact h (j + 1) (by omega)
  · rintro ⟨h0, hk⟩ j hj
    cases j with
    | zero => exact h0
    | succ j => exact hk j (by omega)

theorem untouchedDuring_mono {σ : SymbolField} {k l : Nat} {x : Cell} (hkl : k ≤ l)
    (h : UntouchedDuring σ l x) : UntouchedDuring σ k x :=
  fun j hj => h j (by omega)

/-- P1 for symbols over a finite interval of laps. -/
theorem iter_symbol : ∀ (k : Nat) {σ : SymbolField} (x : Cell), UntouchedDuring σ k x → lapIter k σ x = σ x
  | 0, _, _, _ => rfl
  | k + 1, σ, x, h => by
      obtain ⟨h0, hk⟩ := (untouchedDuring_succ_iff σ k x).mp h
      change lapIter k (lapSymbols σ) x = σ x
      rw [iter_symbol k x hk, untouched_symbol h0]

/-- P1 for tiles. -/
theorem iter_tile (k : Nat) {σ : SymbolField} (x : Cell) (h : UntouchedDuring σ k x) :
    tiling (lapIter k σ) x = tiling σ x := by
  rw [tiling_apply, tiling_apply, iter_symbol k x h]

/-- P1 for the abstract crossing counters: each of the four counters of the cell is unchanged. -/
theorem iter_counters : ∀ (k : Nat) {σ : SymbolField} (x : Cell), UntouchedDuring σ k x →
    ∀ (t : Counters) (s : Side), countersIter k σ t ⟨x, s⟩ = t ⟨x, s⟩
  | 0, _, _, _, _, _ => rfl
  | k + 1, σ, x, h, t, s => by
      obtain ⟨h0, hk⟩ := (untouchedDuring_succ_iff σ k x).mp h
      change countersIter k (lapSymbols σ) (lapCounters σ t) ⟨x, s⟩ = t ⟨x, s⟩
      rw [iter_counters k x hk, untouched_counters h0]

/-- P1 for labels: the label of each arc of the cell is unchanged. -/
theorem iter_labels : ∀ (k : Nat) {σ : SymbolField} (x : Cell), UntouchedDuring σ k x →
    ∀ (τ : Labels) (s : Side), labelsIter k σ τ ⟨x, s⟩ = τ ⟨x, s⟩
  | 0, _, _, _, _, _ => rfl
  | k + 1, σ, x, h, τ, s => by
      obtain ⟨h0, hk⟩ := (untouchedDuring_succ_iff σ k x).mp h
      change labelsIter k (lapSymbols σ) (lapLabels σ τ) ⟨x, s⟩ = τ ⟨x, s⟩
      rw [iter_labels k x hk, untouched_labels h0]

theorem iter_visited : ∀ (k : Nat) {σ : SymbolField} (x : Cell), UntouchedDuring σ k x →
    ∀ (V : Cell → Bool), visitedIter k σ V x = V x
  | 0, _, _, _, _ => rfl
  | k + 1, σ, x, h, V => by
      obtain ⟨h0, hk⟩ := (untouchedDuring_succ_iff σ k x).mp h
      change visitedIter k (lapSymbols σ) (lapVisited σ V) x = V x
      rw [iter_visited k x hk, untouched_visited h0]

/-- P1(c): the initial and final curve labels through each arc of an untouched cell agree, although the
two components may differ as sets. -/
theorem Certificate.iter_curveLabel {σ : SymbolField} {V : Cell → Bool} {o : Parity}
    (C : Certificate σ V o) (k : Nat) (x : Cell) (h : UntouchedDuring σ k x) (s : Side) :
    (C.propagateIter k).curveLabel ((tiling (lapIter k σ)).curveComponent ⟨x, s⟩) =
      C.curveLabel ((tiling σ).curveComponent ⟨x, s⟩) := by
  rw [Certificate.curveLabel_component, Certificate.curveLabel_component, Certificate.propagateIter_τ]
  exact iter_labels k x h C.τ s

/-- The propagated labels of an untouched cell equal the original ones. -/
theorem Certificate.iter_label {σ : SymbolField} {V : Cell → Bool} {o : Parity}
    (C : Certificate σ V o) (k : Nat) (x : Cell) (h : UntouchedDuring σ k x) (s : Side) :
    (C.propagateIter k).τ ⟨x, s⟩ = C.τ ⟨x, s⟩ := by
  rw [Certificate.propagateIter_τ]
  exact iter_labels k x h C.τ s

end TurmiteLean.Parity
