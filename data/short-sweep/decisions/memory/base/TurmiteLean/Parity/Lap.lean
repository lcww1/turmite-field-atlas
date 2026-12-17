import TurmiteLean.Parity.Certificate

/-!
# The bounded lap operation

One lap of the manuscript (THEOREM.md Step 6; M7_PARITY_REDUCTION.md §1.1 (T2)) is the traversal of the
distinguished curve Γ_j of the frozen tiling. Its net effect on the configuration is modelled here as a
function of the symbol field alone:

* `OnGamma σ p`: the half-edge `p` lies on Γ(σ), the curve component of the axis edge in `tiling σ`;
* `visitCount σ x`: the visit multiplicity of a cell — the number of its two arcs lying on Γ(σ), counted on
  the two entry sides (one per arc);
* `lapSymbols σ x = σ x + visitCount σ x` (mod 4): (T2);
* `lapVisited σ V`: the visited set grows by the cells of Γ(σ);
* `lapCounters σ t p = t p + [p ∈ Γ(σ)]`: one traversal crosses every edge of Γ once (abstract counters);
* `lapLabels σ τ p = τ p + [p ∈ Γ(σ)]` (mod 2): the label update of P0′.

`Exchanged σ x` is derived (the rotor changes), and `tiling_lap` proves that the new tiling is the old one
with the exchanged tiles switched. The walker/history bridge — that the actual walker's lap j realises
exactly this net update — is not formalised here (see the correspondence report).
-/

namespace TurmiteLean.Parity
open Classical

/-- The distinguished curve Γ(σ): the half-edges curve-connected to the axis edge in the tiling of σ. -/
def OnGamma (σ : SymbolField) (p : LatticeHalfEdge) : Prop := (tiling σ).CurveConnected axisEdge p

theorem onGamma_axis (σ : SymbolField) : OnGamma σ axisEdge := .refl _

theorem onGamma_cross (σ : SymbolField) (p : LatticeHalfEdge) :
    OnGamma σ (cross p) ↔ OnGamma σ p := by
  constructor
  · intro h
    have h' : (tiling σ).CurveConnected axisEdge (cross (cross p)) := h.segment
    rw [cross_involutive] at h'
    exact h'
  · intro h; exact h.segment

theorem onGamma_internal (σ : SymbolField) (p : LatticeHalfEdge) :
    OnGamma σ ((tiling σ).internal p) ↔ OnGamma σ p := by
  constructor
  · intro h
    have h' : (tiling σ).CurveConnected axisEdge ((tiling σ).internal ((tiling σ).internal p)) := h.repairing
    rw [Configuration.internal_involutive] at h'
    exact h'
  · intro h; exact h.repairing

theorem onGamma_mate (σ : SymbolField) (x : Cell) (s : Side) :
    OnGamma σ ⟨x, (tiling σ x).mate s⟩ ↔ OnGamma σ ⟨x, s⟩ := onGamma_internal σ ⟨x, s⟩

theorem onGamma_arcEntry (σ : SymbolField) (x : Cell) (s : Side) :
    OnGamma σ ⟨x, arcEntry (oddColour x) (tiling σ x) s⟩ ↔ OnGamma σ ⟨x, s⟩ := by
  rcases arcEntry_mem (oddColour x) (tiling σ x) s with h | h
  · rw [h]
  · rw [h]; exact onGamma_mate σ x s

/-- Membership indicator of Γ(σ), as a natural number. -/
noncomputable def gammaIndicator (σ : SymbolField) (p : LatticeHalfEdge) : Nat :=
  if OnGamma σ p then 1 else 0

/-- Membership indicator of Γ(σ), as a parity. -/
noncomputable def gammaParity (σ : SymbolField) (p : LatticeHalfEdge) : Parity :=
  if OnGamma σ p then 1 else 0

theorem gammaIndicator_le_one (σ : SymbolField) (p : LatticeHalfEdge) : gammaIndicator σ p ≤ 1 := by
  unfold gammaIndicator; split <;> decide

/-- Visit multiplicity: the number of arcs of `x` on Γ(σ), counted on the entry sides. -/
noncomputable def visitCount (σ : SymbolField) (x : Cell) : Nat :=
  gammaIndicator σ ⟨x, (entryPair (oddColour x)).1⟩ + gammaIndicator σ ⟨x, (entryPair (oddColour x)).2⟩

theorem visitCount_le_two (σ : SymbolField) (x : Cell) : visitCount σ x ≤ 2 := by
  unfold visitCount
  have h1 := gammaIndicator_le_one σ ⟨x, (entryPair (oddColour x)).1⟩
  have h2 := gammaIndicator_le_one σ ⟨x, (entryPair (oddColour x)).2⟩
  omega

theorem visitCount_cases (σ : SymbolField) (x : Cell) :
    visitCount σ x = 0 ∨ visitCount σ x = 1 ∨ visitCount σ x = 2 := by
  have := visitCount_le_two σ x; omega

/-- (T2): the lap adds the visit multiplicity to every symbol. -/
noncomputable def lapSymbols (σ : SymbolField) : SymbolField :=
  fun x => σ x + increment (visitCount σ x)

/-- The visited set after the lap. -/
noncomputable def lapVisited (σ : SymbolField) (V : Cell → Bool) : Cell → Bool :=
  fun x => V x || decide (0 < visitCount σ x)

/-- The cells whose tile the lap exchanges (derived: the rotor changes). -/
def Exchanged (σ : SymbolField) (x : Cell) : Prop := rotorOf (lapSymbols σ x) ≠ rotorOf (σ x)

/-- Abstract edge-crossing counters. -/
abbrev Counters := LatticeHalfEdge → Nat

/-- One traversal of Γ(σ) crosses each of its edges once. -/
noncomputable def lapCounters (σ : SymbolField) (t : Counters) : Counters :=
  fun p => t p + gammaIndicator σ p

/-- The label update of P0′: τ′(e) = τ(e) + [e ∈ Γ(σ)]. -/
noncomputable def lapLabels (σ : SymbolField) (τ : Labels) : Labels :=
  fun p => τ p + gammaParity σ p

theorem gammaParity_of (σ : SymbolField) (p : LatticeHalfEdge) (h : OnGamma σ p) : gammaParity σ p = 1 := by
  simp [gammaParity, h]
theorem gammaParity_of_not (σ : SymbolField) (p : LatticeHalfEdge) (h : ¬ OnGamma σ p) :
    gammaParity σ p = 0 := by
  simp [gammaParity, h]
theorem gammaIndicator_of (σ : SymbolField) (p : LatticeHalfEdge) (h : OnGamma σ p) :
    gammaIndicator σ p = 1 := by
  simp [gammaIndicator, h]
theorem gammaIndicator_of_not (σ : SymbolField) (p : LatticeHalfEdge) (h : ¬ OnGamma σ p) :
    gammaIndicator σ p = 0 := by
  simp [gammaIndicator, h]

/-- The counter recurrence and the label update agree modulo 2. -/
theorem lapLabels_eq_counters_mod (σ : SymbolField) (τ : Labels) (t : Counters)
    (h : ∀ p, τ p = ⟨t p % 2, Nat.mod_lt _ (by decide)⟩) (p : LatticeHalfEdge) :
    lapLabels σ τ p = ⟨lapCounters σ t p % 2, Nat.mod_lt _ (by decide)⟩ := by
  unfold lapLabels lapCounters
  rw [h p]
  by_cases hp : OnGamma σ p
  · rw [gammaParity_of σ p hp, gammaIndicator_of σ p hp]
    all_goals (apply Fin.ext; (try simp [Fin.val_add]) <;> omega)
  · rw [gammaParity_of_not σ p hp, gammaIndicator_of_not σ p hp]
    all_goals (apply Fin.ext; (try simp) <;> omega)

/-! ## Local exchange behaviour derived from the definitions -/

/-- The new tiling is the old one with the exchanged tiles switched. -/
theorem tiling_lap (σ : SymbolField) (x : Cell) :
    tiling (lapSymbols σ) x = if Exchanged σ x then (tiling σ x).switch else tiling σ x := by
  rw [tiling_apply, tiling_apply]
  by_cases h : Exchanged σ x
  · have hs : rotorOf (lapSymbols σ x) = Tile.switchRotor (rotorOf (σ x)) :=
      (rotor_ne_iff_switch _ _).mp h
    simp [h, hs, Tile.rotor_switch_table]
  · have he : rotorOf (lapSymbols σ x) = rotorOf (σ x) :=
      Classical.byContradiction (fun hne => h hne)
    simp [h, he]

theorem tiling_lap_of_not (σ : SymbolField) (x : Cell) (h : ¬ Exchanged σ x) :
    tiling (lapSymbols σ) x = tiling σ x := by
  rw [tiling_lap]; simp [h]

theorem tiling_lap_of (σ : SymbolField) (x : Cell) (h : Exchanged σ x) :
    tiling (lapSymbols σ) x = (tiling σ x).switch := by
  rw [tiling_lap]; simp [h]

/-- The exchange rule, in both visit cases: a singly passed cell is exchanged iff its symbol is odd
(THEOREM.md Step 1 with Step 6), and a doubly passed cell is exchanged (Addendum 2(2), net effect). -/
theorem exchanged_iff (σ : SymbolField) (x : Cell) :
    Exchanged σ x ↔ (visitCount σ x = 1 ∧ parity (σ x) = 1) ∨ visitCount σ x = 2 := by
  unfold Exchanged lapSymbols
  rcases visitCount_cases σ x with h | h | h <;> rw [h]
  · rw [add_increment_zero]; simp
  · rw [rotorOf_add_one]
    by_cases hp : parity (σ x) = 1
    · simp [hp, switchRotor_ne]
    · simp [hp]
  · rw [rotorOf_add_two]; simp [switchRotor_ne]

theorem exchanged_of_double (σ : SymbolField) (x : Cell) (h : visitCount σ x = 2) : Exchanged σ x :=
  (exchanged_iff σ x).mpr (Or.inr h)

theorem exchanged_single_iff (σ : SymbolField) (x : Cell) (h : visitCount σ x = 1) :
    Exchanged σ x ↔ parity (σ x) = 1 := by
  rw [exchanged_iff]
  constructor
  · rintro (⟨_, hp⟩ | h2)
    · exact hp
    · omega
  · intro hp; exact Or.inl ⟨h, hp⟩

theorem not_exchanged_of_zero (σ : SymbolField) (x : Cell) (h : visitCount σ x = 0) : ¬ Exchanged σ x := by
  rw [exchanged_iff]
  rintro (⟨h1, _⟩ | h2) <;> omega

/-! ## Visit multiplicity and the sides of a cell -/

/-- No arc of `x` lies on Γ iff no side of `x` does. -/
theorem visitCount_zero_iff (σ : SymbolField) (x : Cell) :
    visitCount σ x = 0 ↔ ∀ s, ¬ OnGamma σ ⟨x, s⟩ := by
  constructor
  · intro h s hs
    have h1 : ¬ OnGamma σ ⟨x, (entryPair (oddColour x)).1⟩ := by
      intro hg; unfold visitCount at h; rw [gammaIndicator_of σ _ hg] at h; omega
    have h2 : ¬ OnGamma σ ⟨x, (entryPair (oddColour x)).2⟩ := by
      intro hg; unfold visitCount at h; rw [gammaIndicator_of σ _ hg] at h; omega
    have he := (onGamma_arcEntry σ x s).mpr hs
    rcases (entry_iff_pair (oddColour x) _).mp (arcEntry_entry (oddColour x) (tiling σ x) s) with h' | h'
    · rw [h'] at he; exact h1 he
    · rw [h'] at he; exact h2 he
  · intro h
    unfold visitCount
    rw [gammaIndicator_of_not σ _ (h _), gammaIndicator_of_not σ _ (h _)]

/-- Both arcs of `x` lie on Γ iff every side of `x` does. -/
theorem visitCount_two_iff (σ : SymbolField) (x : Cell) :
    visitCount σ x = 2 ↔ ∀ s, OnGamma σ ⟨x, s⟩ := by
  constructor
  · intro h s
    have h1 : OnGamma σ ⟨x, (entryPair (oddColour x)).1⟩ := by
      apply Classical.byContradiction; intro hg
      unfold visitCount at h; rw [gammaIndicator_of_not σ _ hg] at h
      have := gammaIndicator_le_one σ ⟨x, (entryPair (oddColour x)).2⟩; omega
    have h2 : OnGamma σ ⟨x, (entryPair (oddColour x)).2⟩ := by
      apply Classical.byContradiction; intro hg
      unfold visitCount at h; rw [gammaIndicator_of_not σ _ hg] at h
      have := gammaIndicator_le_one σ ⟨x, (entryPair (oddColour x)).1⟩; omega
    rw [← onGamma_arcEntry σ x s]
    rcases (entry_iff_pair (oddColour x) _).mp (arcEntry_entry (oddColour x) (tiling σ x) s) with h' | h'
    · rw [h']; exact h1
    · rw [h']; exact h2
  · intro h
    unfold visitCount
    rw [gammaIndicator_of σ _ (h _), gammaIndicator_of σ _ (h _)]

/-- Exactly one arc of `x` lies on Γ iff exactly one entry side does. -/
theorem visitCount_one_iff (σ : SymbolField) (x : Cell) :
    visitCount σ x = 1 ↔
      (OnGamma σ ⟨x, (entryPair (oddColour x)).1⟩ ∧ ¬ OnGamma σ ⟨x, (entryPair (oddColour x)).2⟩) ∨
      (¬ OnGamma σ ⟨x, (entryPair (oddColour x)).1⟩ ∧ OnGamma σ ⟨x, (entryPair (oddColour x)).2⟩) := by
  unfold visitCount
  by_cases h1 : OnGamma σ ⟨x, (entryPair (oddColour x)).1⟩ <;>
    by_cases h2 : OnGamma σ ⟨x, (entryPair (oddColour x)).2⟩ <;>
    simp [gammaIndicator, h1, h2]

end TurmiteLean.Parity
