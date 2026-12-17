import TurmiteLean.Parity.Lap

/-!
# P0′ — propagation of a certificate through one bounded lap

For a certificate `C` of `(σ, V, o)` the updated labels `lapLabels σ C.τ p = C.τ p + [p ∈ Γ(σ)]` form a
certificate of `(lapSymbols σ, lapVisited σ V, o + 1)` (`Certificate.propagate`). The proof handles the
three visit cases of each cell explicitly:

* an unvisited cell keeps its tile and both arc labels are shifted by the same indicator (`lapLabels_arc_constant`,
  unexchanged branch);
* at an exchanged cell every updated label equals `o + 1` (`exchanged_uniform`): for a doubly passed cell all
  four half-edges lie on Γ and carry `o`; for a singly passed exchanged cell the flip law (`flip_law_fst`,
  `flip_law_snd`, derived from the exchange rule and the cell equation) gives the companion arc the label
  `o + 1` already, while the Γ arc is shifted from `o` to `o + 1`;
* the cell equation persists because the symbol increment and the label increments are both the number of
  entry sides on Γ (`lapLabels_cell_equation`).

`next_gamma_label` and `next_doubly_passed_even` give the manuscript's consequences: the next distinguished
curve carries the label `o + 1`, and a cell passed twice by it has even symbol (H1 at the next lap).
-/

namespace TurmiteLean.Parity
open Classical

theorem parity_solve (o a : Parity) : o + a = 1 ↔ a = o + 1 := by
  revert o a; decide
theorem parity_add_zero (a : Parity) : a + 0 = a := by
  revert a; decide
theorem parity_double (a : Parity) : a + a = 0 := by
  revert a; decide

namespace Certificate
variable {σ : SymbolField} {V : Cell → Bool} {o : Parity} (C : Certificate σ V o)

/-- Every half-edge of the distinguished curve carries the origin label. -/
theorem gamma_label {p : LatticeHalfEdge} (h : OnGamma σ p) : C.τ p = o :=
  (C.constant_on_connected h).symm.trans C.origin_label

theorem lapLabels_cross (p : LatticeHalfEdge) :
    lapLabels σ C.τ (cross p) = lapLabels σ C.τ p := by
  unfold lapLabels
  rw [C.cross_consistent]
  by_cases h : OnGamma σ p
  · rw [gammaParity_of σ _ h, gammaParity_of σ _ ((onGamma_cross σ p).mpr h)]
  · rw [gammaParity_of_not σ _ h, gammaParity_of_not σ _ (fun h' => h ((onGamma_cross σ p).mp h'))]

/-- Flip law at a singly passed cell (first entry side on Γ): the lap exchanges the cell iff the label of
its other arc is `o + 1`. -/
theorem flip_law_fst (x : Cell)
    (h1 : OnGamma σ ⟨x, (entryPair (oddColour x)).1⟩)
    (h2 : ¬ OnGamma σ ⟨x, (entryPair (oddColour x)).2⟩) :
    Exchanged σ x ↔ C.τ ⟨x, (entryPair (oddColour x)).2⟩ = o + 1 := by
  have hc : visitCount σ x = 1 := (visitCount_one_iff σ x).mpr (Or.inl ⟨h1, h2⟩)
  rw [exchanged_single_iff σ x hc, C.cell_equation x, C.gamma_label h1]
  exact parity_solve o _

/-- Flip law at a singly passed cell (second entry side on Γ). -/
theorem flip_law_snd (x : Cell)
    (h1 : ¬ OnGamma σ ⟨x, (entryPair (oddColour x)).1⟩)
    (h2 : OnGamma σ ⟨x, (entryPair (oddColour x)).2⟩) :
    Exchanged σ x ↔ C.τ ⟨x, (entryPair (oddColour x)).1⟩ = o + 1 := by
  have hc : visitCount σ x = 1 := (visitCount_one_iff σ x).mpr (Or.inr ⟨h1, h2⟩)
  rw [exchanged_single_iff σ x hc, C.cell_equation x, C.gamma_label h2, parity_add_comm]
  exact parity_solve o _

/-- At an exchanged cell every updated label equals `o + 1`. -/
theorem exchanged_uniform (x : Cell) (hx : Exchanged σ x) (s : Side) :
    lapLabels σ C.τ ⟨x, s⟩ = o + 1 := by
  unfold lapLabels
  rcases (exchanged_iff σ x).mp hx with ⟨hc, _⟩ | hc
  · rcases (visitCount_one_iff σ x).mp hc with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · have he2 : C.τ ⟨x, (entryPair (oddColour x)).2⟩ = o + 1 := (C.flip_law_fst x h1 h2).mp hx
      have he1 : C.τ ⟨x, (entryPair (oddColour x)).1⟩ = o := C.gamma_label h1
      rcases (entry_iff_pair (oddColour x) _).mp (arcEntry_entry (oddColour x) (tiling σ x) s) with h | h
      · have hs : OnGamma σ ⟨x, s⟩ := (onGamma_arcEntry σ x s).mp (by rw [h]; exact h1)
        rw [C.label_arcEntry x s, h, he1, gammaParity_of σ _ hs]
      · have hs : ¬ OnGamma σ ⟨x, s⟩ :=
          fun hs' => h2 (by rw [← h]; exact (onGamma_arcEntry σ x s).mpr hs')
        rw [C.label_arcEntry x s, h, he2, gammaParity_of_not σ _ hs, parity_add_zero]
    · have he1 : C.τ ⟨x, (entryPair (oddColour x)).1⟩ = o + 1 := (C.flip_law_snd x h1 h2).mp hx
      have he2 : C.τ ⟨x, (entryPair (oddColour x)).2⟩ = o := C.gamma_label h2
      rcases (entry_iff_pair (oddColour x) _).mp (arcEntry_entry (oddColour x) (tiling σ x) s) with h | h
      · have hs : ¬ OnGamma σ ⟨x, s⟩ :=
          fun hs' => h1 (by rw [← h]; exact (onGamma_arcEntry σ x s).mpr hs')
        rw [C.label_arcEntry x s, h, he1, gammaParity_of_not σ _ hs, parity_add_zero]
      · have hs : OnGamma σ ⟨x, s⟩ := (onGamma_arcEntry σ x s).mp (by rw [h]; exact h2)
        rw [C.label_arcEntry x s, h, he2, gammaParity_of σ _ hs]
  · have hall := (visitCount_two_iff σ x).mp hc
    rw [C.gamma_label (hall s), gammaParity_of σ _ (hall s)]

/-- Constancy of the updated labels along the arcs of the new tiling. -/
theorem lapLabels_arc_constant (p : LatticeHalfEdge) :
    lapLabels σ C.τ ((tiling (lapSymbols σ)).internal p) = lapLabels σ C.τ p := by
  obtain ⟨x, s⟩ := p
  change lapLabels σ C.τ ⟨x, (tiling (lapSymbols σ) x).mate s⟩ = lapLabels σ C.τ ⟨x, s⟩
  by_cases hx : Exchanged σ x
  · rw [C.exchanged_uniform x hx, C.exchanged_uniform x hx]
  · rw [tiling_lap_of_not σ x hx]
    unfold lapLabels
    rw [C.mate_label]
    by_cases hs : OnGamma σ ⟨x, s⟩
    · rw [gammaParity_of σ _ hs, gammaParity_of σ _ ((onGamma_mate σ x s).mpr hs)]
    · rw [gammaParity_of_not σ _ hs, gammaParity_of_not σ _ (fun h' => hs ((onGamma_mate σ x s).mp h'))]

/-- Preservation of the cell equation. -/
theorem lapLabels_cell_equation (x : Cell) :
    parity (lapSymbols σ x) =
      lapLabels σ C.τ ⟨x, (entryPair (oddColour x)).1⟩ +
        lapLabels σ C.τ ⟨x, (entryPair (oddColour x)).2⟩ := by
  unfold lapSymbols lapLabels visitCount
  rw [parity_add, C.cell_equation x]
  by_cases h1 : OnGamma σ ⟨x, (entryPair (oddColour x)).1⟩ <;>
  by_cases h2 : OnGamma σ ⟨x, (entryPair (oddColour x)).2⟩
  · rw [gammaIndicator_of σ _ h1, gammaIndicator_of σ _ h2, gammaParity_of σ _ h1, gammaParity_of σ _ h2]
    generalize C.τ ⟨x, (entryPair (oddColour x)).1⟩ = a
    generalize C.τ ⟨x, (entryPair (oddColour x)).2⟩ = b
    revert a b; decide
  · rw [gammaIndicator_of σ _ h1, gammaIndicator_of_not σ _ h2, gammaParity_of σ _ h1,
      gammaParity_of_not σ _ h2]
    generalize C.τ ⟨x, (entryPair (oddColour x)).1⟩ = a
    generalize C.τ ⟨x, (entryPair (oddColour x)).2⟩ = b
    revert a b; decide
  · rw [gammaIndicator_of_not σ _ h1, gammaIndicator_of σ _ h2, gammaParity_of_not σ _ h1,
      gammaParity_of σ _ h2]
    generalize C.τ ⟨x, (entryPair (oddColour x)).1⟩ = a
    generalize C.τ ⟨x, (entryPair (oddColour x)).2⟩ = b
    revert a b; decide
  · rw [gammaIndicator_of_not σ _ h1, gammaIndicator_of_not σ _ h2, gammaParity_of_not σ _ h1,
      gammaParity_of_not σ _ h2]
    generalize C.τ ⟨x, (entryPair (oddColour x)).1⟩ = a
    generalize C.τ ⟨x, (entryPair (oddColour x)).2⟩ = b
    revert a b; decide

/-- The axis edge lies on Γ, so its label becomes `o + 1`. -/
theorem lapLabels_origin : lapLabels σ C.τ axisEdge = o + 1 := by
  unfold lapLabels
  rw [C.origin_label, gammaParity_of σ _ (onGamma_axis σ)]

theorem lapVisited_false_iff (x : Cell) :
    lapVisited σ V x = false ↔ V x = false ∧ visitCount σ x = 0 := by
  unfold lapVisited
  cases V x <;> simp

/-- Labels stay zero through the cells outside the updated visited set. -/
theorem lapLabels_unvisited (x : Cell) (h : lapVisited σ V x = false) (s : Side) :
    lapLabels σ C.τ ⟨x, s⟩ = 0 := by
  obtain ⟨hv, hc⟩ := (lapVisited_false_iff (σ := σ) (V := V) x).mp h
  have hs : ¬ OnGamma σ ⟨x, s⟩ := (visitCount_zero_iff σ x).mp hc s
  unfold lapLabels
  rw [C.unvisited_zero x hv s, gammaParity_of_not σ _ hs]
  exact parity_add_zero 0

/-- **P0′.** The propagated labels certify the next return, with origin label `o + 1`. -/
noncomputable def propagate : Certificate (lapSymbols σ) (lapVisited σ V) (o + 1) where
  τ := lapLabels σ C.τ
  cross_consistent := C.lapLabels_cross
  arc_constant := C.lapLabels_arc_constant
  cell_equation := C.lapLabels_cell_equation
  origin_label := C.lapLabels_origin
  unvisited_zero := C.lapLabels_unvisited

theorem propagate_τ (p : LatticeHalfEdge) : C.propagate.τ p = C.τ p + gammaParity σ p := rfl

/-- The next distinguished curve carries the label `o + 1`. -/
theorem next_gamma_label {p : LatticeHalfEdge} (h : OnGamma (lapSymbols σ) p) :
    C.propagate.τ p = o + 1 :=
  Certificate.gamma_label C.propagate h

/-- H1 at the next lap: a cell passed twice by the next distinguished curve has even symbol. -/
theorem next_doubly_passed_even (C : Certificate σ V o) (x : Cell) (h : visitCount (lapSymbols σ) x = 2) :
    parity (lapSymbols σ x) = 0 := by
  have hall := (visitCount_two_iff _ x).mp h
  rw [Certificate.cell_equation C.propagate x, Certificate.gamma_label C.propagate (hall _),
    Certificate.gamma_label C.propagate (hall _)]
  exact parity_double _

end Certificate
end TurmiteLean.Parity
