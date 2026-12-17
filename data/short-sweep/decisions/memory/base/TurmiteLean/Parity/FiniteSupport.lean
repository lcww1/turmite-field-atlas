import TurmiteLean.Parity.Itinerary
import TurmiteLean.UnaffectedComponents
import TurmiteLean.TruchetOrientation

/-!
# Finite rotor support gives finite curves

`FiniteRotorSupport σ` is finiteness of the R-rotor cells `{x | rotorOf (σ x) = right}` in the existing
finite-carrier form `FinitePorts` (an exhaustive list). It is weaker than finite symbol support: the symbol 1
has rotor L.

THEOREM.md Step 2's finiteness argument is followed on the existing machinery:

* `allLeft` is the all-L configuration — the existing checkerboard-twisted rotor table with every rotor `left`,
  so an even cell carries `neSw` and an odd cell `nwSe`; it is not a spatially constant tile. Every curve of
  `allLeft` is a four-arc loop around a lattice vertex: `allLeft_power_four` proves the frozen step has period
  4 at every half-edge, and `allLeft_component_finite` lists each component by its two orbits.
* The finitely many R-rotor cells form an `ExchangedCells` value `rightCells` (a duplicate-free list with the
  membership characterisation `rightCells_contains`), and switching them in `allLeft` gives `tiling σ`
  (`switch_allLeft_eq_tiling`).
* The termination hypothesis of the reconstruction machinery is derived from the all-L finiteness
  (`allLeft_terminates`, through the existing `finite_affected_implies_termination`).
* A component of `tiling σ` meeting a switched cell is finite by the existing affected-component result
  `TruchetOrientation.component_finite`; a component avoiding every switched cell is a component of `allLeft`
  (the existing `unaffected_new_path_old`), hence finite. So every component is finite
  (`component_finite_of_finiteRotorSupport`), in particular the origin component
  (`finiteOrigin_of_finiteRotorSupport`), which is the hypothesis of `one_lap_realisation`.

No H1, certificate, block alignment, reachability, reflection symmetry or prior termination is assumed.
-/

namespace TurmiteLean.Parity
open Classical

/-- Finite rotor support: the R-rotor cells have an exhaustive list. -/
def FiniteRotorSupport (σ : SymbolField) : Prop := FinitePorts {x : Cell // rotorOf (σ x) = .right}

/-! ## The all-L configuration and its four-arc loops -/

/-- The all-L configuration: every rotor `left`, through the checkerboard-twisted table. -/
def allLeft : Configuration := rotorConfiguration (fun _ => .left)

theorem allLeft_apply (c : Cell) : allLeft c = Tile.ofRotor (oddColour c) .left := rfl

theorem decide_parity_flip (z w : Int) (h : w = z + 1 ∨ w = z - 1) :
    (decide (w % 2 = 1) : Bool) = !decide (z % 2 = 1) := by
  by_cases hz : z % 2 = 1
  · have hw : ¬ (w % 2 = 1) := by omega
    simp [hz, hw]
  · have hw : w % 2 = 1 := by omega
    simp [hz, hw]

/-- The checkerboard colour alternates between neighbours. -/
theorem oddColour_neighbour (c : Cell) (s : Side) : oddColour (neighbour c s) = !oddColour c := by
  obtain ⟨x, y⟩ := c
  cases s
  · exact decide_parity_flip (x + y) (x + (y + 1)) (Or.inl (by omega))
  · exact decide_parity_flip (x + y) (x + 1 + y) (Or.inl (by omega))
  · exact decide_parity_flip (x + y) (x + (y - 1)) (Or.inr (by omega))
  · exact decide_parity_flip (x + y) (x - 1 + y) (Or.inr (by omega))

theorem allLeft_Q (c : Cell) (s : Side) :
    allLeft.curveGraph.Q ⟨c, s⟩ = cross ⟨c, (Tile.ofRotor (oddColour c) .left).mate s⟩ := rfl

/-- Every frozen orbit of the all-L configuration has period four: the four-arc loop around a vertex. -/
theorem allLeft_power_four (p : LatticeHalfEdge) : allLeft.curveGraph.power 4 p = p := by
  obtain ⟨c, s⟩ := p
  have step : ∀ (d : Cell) (u : Side), allLeft.curveGraph.Q ⟨d, u⟩ =
      ⟨neighbour d ((Tile.ofRotor (oddColour d) .left).mate u),
        ((Tile.ofRotor (oddColour d) .left).mate u).opposite⟩ := fun _ _ => rfl
  show allLeft.curveGraph.Q (allLeft.curveGraph.Q (allLeft.curveGraph.Q (allLeft.curveGraph.Q ⟨c, s⟩))) =
    ⟨c, s⟩
  cases hb : oddColour c <;> cases s <;>
    simp only [step, oddColour_neighbour, hb, Bool.not_true, Bool.not_false, Tile.ofRotor, Tile.mate,
      Side.opposite, Bool.false_eq_true, ↓reduceIte] <;>
    (obtain ⟨x, y⟩ := c) <;> (try simp [neighbour]) <;> omega

/-- Each component of the all-L configuration is finite: its two orbits have four elements each. -/
theorem allLeft_component_finite (p : LatticeHalfEdge) :
    FinitePorts {q : LatticeHalfEdge // allLeft.CurveConnected p q} := by
  refine ⟨(List.range 4).map (fun i => ⟨allLeft.curveGraph.power i p,
      allLeft.curveGraph.connected_power p i⟩) ++
    (List.range 4).map (fun i => ⟨allLeft.curveGraph.power i (cross p),
      allLeft.curveGraph.connected_trans
        ((AlternatingGraph.Connected.refl (G := allLeft.curveGraph) p).segment)
        (allLeft.curveGraph.connected_power (cross p) i)⟩), ?_⟩
  rintro ⟨q, hq⟩
  rcases (allLeft.curveGraph.connected_iff_two_orbits p q).mp hq with ho | ho
  · obtain ⟨i, hi⟩ := (allLeft.curveGraph.orbit_iff_period_representatives (by decide)
      (allLeft_power_four p) q).mp ho
    apply List.mem_append.mpr
    refine Or.inl (List.mem_map.mpr ⟨i.val, List.mem_range.mpr i.isLt, ?_⟩)
    exact Subtype.ext hi
  · obtain ⟨i, hi⟩ := (allLeft.curveGraph.orbit_iff_period_representatives (by decide)
      (allLeft_power_four (cross p)) q).mp ho
    apply List.mem_append.mpr
    refine Or.inr (List.mem_map.mpr ⟨i.val, List.mem_range.mpr i.isLt, ?_⟩)
    exact Subtype.ext hi

/-- The reconstruction machinery's termination hypothesis holds for `allLeft` and any exchanged set. -/
theorem allLeft_terminates (F : ExchangedCells) : SegmentExtraction.Terminates allLeft F :=
  SegmentExtraction.finite_affected_implies_termination allLeft F
    (fun p => allLeft_component_finite (F.global p))

/-! ## Duplicate-free lists -/

/-- Remove duplicates, keeping the last occurrence of each element. -/
def dedup : List Cell → List Cell
  | [] => []
  | a :: l => if a ∈ l then dedup l else a :: dedup l

theorem mem_dedup (l : List Cell) (a : Cell) : a ∈ dedup l ↔ a ∈ l := by
  induction l with
  | nil => simp [dedup]
  | cons b l ih =>
    unfold dedup
    by_cases hb : b ∈ l
    · simp only [hb, ↓reduceIte]
      rw [ih]
      constructor
      · intro h; exact List.mem_cons_of_mem b h
      · intro h
        rcases List.mem_cons.mp h with h | h
        · rw [h]; exact hb
        · exact h
    · simp only [hb, ↓reduceIte]
      constructor
      · intro h
        rcases List.mem_cons.mp h with h | h
        · rw [h]; exact List.mem_cons_self ..
        · exact List.mem_cons_of_mem b (ih.mp h)
      · intro h
        rcases List.mem_cons.mp h with h | h
        · rw [h]; exact List.mem_cons_self ..
        · exact List.mem_cons_of_mem b (ih.mpr h)

theorem dedup_nodup (l : List Cell) : (dedup l).Nodup := by
  induction l with
  | nil => simp [dedup]
  | cons b l ih =>
    unfold dedup
    by_cases hb : b ∈ l
    · simp only [hb, ↓reduceIte]; exact ih
    · simp only [hb, ↓reduceIte]
      exact List.nodup_cons.mpr ⟨fun h => hb ((mem_dedup l b).mp h), ih⟩

/-! ## The R-rotor cells as an exchanged set -/

/-- The R-rotor cells of a finitely supported field, as an `ExchangedCells` value. -/
noncomputable def rightCells {σ : SymbolField} (h : FiniteRotorSupport σ) : ExchangedCells :=
  ⟨dedup ((Classical.choose h).map Subtype.val), dedup_nodup _⟩

theorem rightCells_contains {σ : SymbolField} (h : FiniteRotorSupport σ) (c : Cell) :
    (rightCells h).Contains c ↔ rotorOf (σ c) = .right := by
  unfold rightCells ExchangedCells.Contains
  simp only [mem_dedup]
  constructor
  · intro hc
    obtain ⟨⟨c', hc'⟩, _, he⟩ := List.mem_map.mp hc
    simp only at he
    rw [← he]
    exact hc'
  · intro hc
    exact List.mem_map.mpr ⟨⟨c, hc⟩, Classical.choose_spec h ⟨c, hc⟩, rfl⟩

/-- Switching the R-rotor cells in the all-L configuration gives the tiling of `σ`. -/
theorem switch_allLeft_eq_tiling {σ : SymbolField} (h : FiniteRotorSupport σ) :
    (rightCells h).switchConfiguration allLeft = tiling σ := by
  funext c
  rw [tiling_apply]
  by_cases hc : (rightCells h).Contains c
  · rw [(rightCells h).switched_on_set allLeft c hc, allLeft_apply,
      (rightCells_contains h c).mp hc, ← Tile.rotor_switch_table]
    rfl
  · rw [(rightCells h).unchanged_off_set allLeft c hc, allLeft_apply]
    have hr : rotorOf (σ c) = .left := by
      cases hr : rotorOf (σ c)
      · rfl
      · exact absurd ((rightCells_contains h c).mpr hr) hc
    rw [hr]

theorem agree_allLeft {σ : SymbolField} (h : FiniteRotorSupport σ) :
    SequentialRepairing.AgreeOutside allLeft (tiling σ) (rightCells h) := by
  intro c hc
  rw [← switch_allLeft_eq_tiling h]
  exact (rightCells h).unchanged_off_set allLeft c hc

/-! ## Every component of a finitely supported tiling is finite -/

/-- Transport of a finite component along connectivity. -/
theorem finitePorts_component_transport (T : Configuration) {p r : LatticeHalfEdge}
    (hpr : T.CurveConnected p r) (hfin : FinitePorts {s : LatticeHalfEdge // T.CurveConnected r s}) :
    FinitePorts {s : LatticeHalfEdge // T.CurveConnected p s} := by
  obtain ⟨l, hl⟩ := hfin
  refine ⟨l.map (fun s => ⟨s.val, T.curveGraph.connected_trans hpr s.property⟩), ?_⟩
  rintro ⟨s, hs⟩
  have hrs : T.CurveConnected r s := T.curveGraph.connected_trans (T.curveGraph.connected_symm hpr) hs
  exact List.mem_map.mpr ⟨⟨s, hrs⟩, hl ⟨s, hrs⟩, rfl⟩

/-- Under finite rotor support every curve component is finite: a component meeting a switched cell by the
affected-component result, a component avoiding them as a component of the all-L configuration. -/
theorem component_finite_of_finiteRotorSupport {σ : SymbolField} (h : FiniteRotorSupport σ)
    (p : LatticeHalfEdge) : FinitePorts {q : LatticeHalfEdge // (tiling σ).CurveConnected p q} := by
  let F := rightCells h
  have hterm := allLeft_terminates F
  have hagree := agree_allLeft h
  by_cases haff : ∃ r, (tiling σ).CurveConnected p r ∧ F.Contains r.cell
  · obtain ⟨r, hpr, hit⟩ := haff
    exact finitePorts_component_transport (tiling σ) hpr
      (TruchetOrientation.component_finite allLeft (tiling σ) F hterm hagree r hit)
  · -- the component avoids F: it is a component of allLeft
    have hsw : F.switchConfiguration allLeft = tiling σ := switch_allLeft_eq_tiling h
    have avoids : ∀ r, (F.switchConfiguration allLeft).CurveConnected p r → ¬ F.Contains r.cell := by
      intro r hr hit
      exact haff ⟨r, hsw ▸ hr, hit⟩
    have hu : F.Unaffected (F.switchConfiguration allLeft)
        ((F.switchConfiguration allLeft).curveComponent p) :=
      (Reconstruction.unaffected_iff_avoids (F.switchConfiguration allLeft) F p).mpr avoids
    have hu' : F.Unaffected allLeft (allLeft.curveComponent p) :=
      (Reconstruction.unaffected_switch_iff allLeft F p).mpr hu
    obtain ⟨l, hl⟩ := allLeft_component_finite p
    refine ⟨l.map (fun s => ⟨s.val,
      hsw ▸ Reconstruction.unaffected_old_path_new allLeft F p hu' s.property⟩), ?_⟩
    rintro ⟨q, hq⟩
    have hq' : (F.switchConfiguration allLeft).CurveConnected p q := hsw.symm ▸ hq
    have hq'' : allLeft.CurveConnected p q := Reconstruction.unaffected_new_path_old allLeft F p hu' hq'
    exact List.mem_map.mpr ⟨⟨q, hq''⟩, hl ⟨q, hq''⟩, rfl⟩

/-- **Finite rotor support gives a finite origin component** — the hypothesis of `one_lap_realisation`. -/
theorem finiteOrigin_of_finiteRotorSupport {σ : SymbolField} (h : FiniteRotorSupport σ) : FiniteOrigin σ :=
  component_finite_of_finiteRotorSupport h axisEdge

end TurmiteLean.Parity
