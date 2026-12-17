import TurmiteLean.Parity.FiniteSupport
import TurmiteLean.Parity.Transport

/-!
# Preservation of finite rotor support by the lap

Under `FiniteOrigin σ` the cells of the origin curve — exactly the cells of positive visit multiplicity
(`originCell_iff`) — form a finite set (`originCells_finite`, an exact set). A cell whose rotor is R after the
lap either had rotor R before or lies on the origin curve (`rotor_right_lap`: a cell off the curve has visit
multiplicity zero and keeps its symbol, `untouched_symbol`), so the R-rotor cells after the lap are covered by
the initial R-rotor cells together with the origin cells (a covering set, not claimed exact), and finite rotor
support is preserved (`finiteRotorSupport_lap`), hence persists along the iterated lap
(`finiteRotorSupport_iter`, `finiteOrigin_iter`). The exchanged cells of a lap form a finite set
(`exchanged_finite`, exact) and an `ExchangedCells` value (`exchangedCells`, exact: `exchangedCells_contains`),
and switching them in `tiling σ` gives `tiling (lapSymbols σ)` (`tiling_lap_eq_switch`). No H1 and no
certificate is used.
-/

namespace TurmiteLean.Parity
open Classical

/-- The cells of the origin curve are exactly the cells of positive visit multiplicity. -/
theorem originCell_iff (σ : SymbolField) (x : Cell) :
    (∃ s, OnGamma σ ⟨x, s⟩) ↔ 0 < visitCount σ x := by
  rw [Nat.pos_iff_ne_zero]
  constructor
  · rintro ⟨s, hs⟩ h0
    exact (visitCount_zero_iff σ x).mp h0 s hs
  · intro hne
    apply Classical.byContradiction
    intro hno
    exact hne ((visitCount_zero_iff σ x).mpr (fun s hs => hno ⟨s, hs⟩))

/-- A finite subtype restricts to a finite subtype along an implication. -/
theorem finitePorts_mono {P Q : Cell → Prop} (h : ∀ x, P x → Q x)
    (hQ : FinitePorts {x : Cell // Q x}) : FinitePorts {x : Cell // P x} := by
  obtain ⟨l, hl⟩ := hQ
  refine ⟨l.filterMap (fun a => if hp : P a.val then some ⟨a.val, hp⟩ else none), ?_⟩
  rintro ⟨x, hx⟩
  apply List.mem_filterMap.mpr
  refine ⟨⟨x, h x hx⟩, hl _, ?_⟩
  simp [hx]

/-- Finite subtypes are closed under disjunction. -/
theorem finitePorts_or {P Q : Cell → Prop} (hP : FinitePorts {x : Cell // P x})
    (hQ : FinitePorts {x : Cell // Q x}) : FinitePorts {x : Cell // P x ∨ Q x} := by
  obtain ⟨l1, h1⟩ := hP
  obtain ⟨l2, h2⟩ := hQ
  refine ⟨l1.map (fun a => ⟨a.val, Or.inl a.property⟩) ++ l2.map (fun a => ⟨a.val, Or.inr a.property⟩), ?_⟩
  rintro ⟨x, hx | hx⟩
  · exact List.mem_append.mpr (Or.inl (List.mem_map.mpr ⟨⟨x, hx⟩, h1 _, rfl⟩))
  · exact List.mem_append.mpr (Or.inr (List.mem_map.mpr ⟨⟨x, hx⟩, h2 _, rfl⟩))

/-- Under a finite origin component the cells of the origin curve form a finite set (exact). -/
theorem originCells_finite (σ : SymbolField) (hfin : FiniteOrigin σ) :
    FinitePorts {x : Cell // 0 < visitCount σ x} := by
  obtain ⟨l, hl⟩ := hfin
  refine ⟨l.filterMap (fun s => if h : 0 < visitCount σ s.val.cell then some ⟨s.val.cell, h⟩ else none), ?_⟩
  rintro ⟨x, hx⟩
  obtain ⟨s, hs⟩ := (originCell_iff σ x).mpr hx
  apply List.mem_filterMap.mpr
  refine ⟨⟨⟨x, s⟩, hs⟩, hl _, ?_⟩
  simp [hx]

/-- Support containment: a cell with rotor R after the lap had rotor R before, or lies on the origin
curve (a cell off the curve has visit multiplicity zero and keeps its symbol). -/
theorem rotor_right_lap (σ : SymbolField) (x : Cell) (h : rotorOf (lapSymbols σ x) = .right) :
    rotorOf (σ x) = .right ∨ 0 < visitCount σ x := by
  by_cases h0 : visitCount σ x = 0
  · left
    rw [← untouched_symbol (σ := σ) (x := x) h0]
    exact h
  · right
    exact Nat.pos_of_ne_zero h0

/-- **Finite rotor support is preserved by the lap.** -/
theorem finiteRotorSupport_lap (σ : SymbolField) (h : FiniteRotorSupport σ) :
    FiniteRotorSupport (lapSymbols σ) :=
  finitePorts_mono (fun x hx => rotor_right_lap σ x hx)
    (finitePorts_or h (originCells_finite σ (finiteOrigin_of_finiteRotorSupport h)))

theorem finiteRotorSupport_iter : ∀ (k : Nat) (σ : SymbolField), FiniteRotorSupport σ →
    FiniteRotorSupport (lapIter k σ)
  | 0, _, h => h
  | k + 1, σ, h => finiteRotorSupport_iter k (lapSymbols σ) (finiteRotorSupport_lap σ h)

/-- The origin component is finite at every stage of the iterated lap. -/
theorem finiteOrigin_iter (k : Nat) (σ : SymbolField) (h : FiniteRotorSupport σ) :
    FiniteOrigin (lapIter k σ) :=
  finiteOrigin_of_finiteRotorSupport (finiteRotorSupport_iter k σ h)

/-! ## The exchanged cells of a lap as an exchanged set -/

/-- The exchanged cells of a lap form a finite set (exact) under a finite origin component. -/
theorem exchanged_finite (σ : SymbolField) (hfin : FiniteOrigin σ) :
    FinitePorts {x : Cell // Exchanged σ x} :=
  finitePorts_mono (fun x hx => Nat.pos_of_ne_zero (fun h0 => not_exchanged_of_zero σ x h0 hx))
    (originCells_finite σ hfin)

/-- The exchanged cells as an `ExchangedCells` value (exact). -/
noncomputable def exchangedCells (σ : SymbolField) (hfin : FiniteOrigin σ) : ExchangedCells :=
  ⟨dedup ((Classical.choose (exchanged_finite σ hfin)).map Subtype.val), dedup_nodup _⟩

theorem exchangedCells_contains (σ : SymbolField) (hfin : FiniteOrigin σ) (c : Cell) :
    (exchangedCells σ hfin).Contains c ↔ Exchanged σ c := by
  unfold exchangedCells ExchangedCells.Contains
  simp only [mem_dedup]
  constructor
  · intro hc
    obtain ⟨⟨c', hc'⟩, _, he⟩ := List.mem_map.mp hc
    simp only at he
    rw [← he]
    exact hc'
  · intro hc
    exact List.mem_map.mpr ⟨⟨c, hc⟩, Classical.choose_spec (exchanged_finite σ hfin) ⟨c, hc⟩, rfl⟩

/-- Switching the lap's exchanged cells in `tiling σ` gives the tiling after the lap. -/
theorem tiling_lap_eq_switch (σ : SymbolField) (hfin : FiniteOrigin σ) :
    (exchangedCells σ hfin).switchConfiguration (tiling σ) = tiling (lapSymbols σ) := by
  funext c
  rw [tiling_lap]
  by_cases hc : Exchanged σ c
  · rw [(exchangedCells σ hfin).switched_on_set _ c ((exchangedCells_contains σ hfin c).mpr hc)]
    simp only [hc, ↓reduceIte]
  · rw [(exchangedCells σ hfin).unchanged_off_set _ c
      (fun h => hc ((exchangedCells_contains σ hfin c).mp h))]
    simp only [hc, ↓reduceIte]

end TurmiteLean.Parity
