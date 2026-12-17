import TurmiteLean.Parity.Lap

/-!
# The frozen itinerary of the origin curve

The directed frozen orbit of the axis edge in the tiling of `σ` is `itinerary σ n = Q^n axisEdge`, where
`Q = cross ∘ internal` is the existing product of the two matchings of `curveGraph` (composition order: first
the tile pairing `internal`, then `cross` — exactly the walker's "exit through the mate, enter the
neighbour"). Four objects are kept apart:

* half-edge representatives (`LatticeHalfEdge`), two per physical edge (`cross`);
* physical edges (the `cross`-pairs);
* tile arcs (the `internal`-pairs within a cell);
* the directed entry-side orbit `itinerary σ`, which consists of entry half-edges only
  (`itinerary_entry`) and is one of the two `Q`-orbits of the undirected origin component
  (`connected_iff_two_orbits`); the other orbit consists of exit half-edges.

Under `FiniteOrigin σ` (the origin component has an exhaustive list, the existing `FinitePorts` form) a
positive minimal period exists (`exists_lap`); a `Lap σ` records that primitive geometric datum. The counting
facts for the realisation theorem follow: every entry half-edge of the origin curve occurs exactly once in a
period (`onGamma_entry_iff` with `injective`), each cell occurs `visitCount σ x` times
(`occurrences_eq_visitCount`, hence 0, 1 or 2 times), each physical edge of the curve is crossed exactly once
(`crossings_eq_gammaIndicator`), and the axis edge recurs only at multiples of the period (`axis_iff`).
-/

namespace TurmiteLean.Parity
open Classical

/-- The frozen directed itinerary: the Q-orbit of the axis edge. -/
def itinerary (σ : SymbolField) (n : Nat) : LatticeHalfEdge := (tiling σ).curveGraph.power n axisEdge

theorem itinerary_zero (σ : SymbolField) : itinerary σ 0 = axisEdge := rfl

/-- Composition order of the frozen step: exit through the tile mate, then cross to the neighbour. -/
theorem itinerary_succ (σ : SymbolField) (n : Nat) :
    itinerary σ (n + 1) = cross ((tiling σ).internal (itinerary σ n)) := rfl

theorem itinerary_succ_q (σ : SymbolField) (n : Nat) :
    itinerary σ (n + 1) = (tiling σ).curveGraph.Q (itinerary σ n) := rfl

theorem isEntry_axisEdge : TruchetOrientation.isEntry axisEdge = true := by decide

theorem isEntry_eq' (p : LatticeHalfEdge) :
    TruchetOrientation.isEntry p = entryB (oddColour p.cell) p.side := by
  cases p; exact isEntry_eq _ _

/-- The itinerary consists of entry half-edges. -/
theorem itinerary_entry (σ : SymbolField) (n : Nat) :
    TruchetOrientation.isEntry (itinerary σ n) = true := by
  unfold itinerary
  rw [TruchetOrientation.power_entry]
  exact isEntry_axisEdge

theorem itinerary_onGamma (σ : SymbolField) (n : Nat) : OnGamma σ (itinerary σ n) :=
  (tiling σ).curveGraph.connected_power axisEdge n

theorem itinerary_succ_injective (σ : SymbolField) {m n : Nat}
    (h : itinerary σ (m + 1) = itinerary σ (n + 1)) : itinerary σ m = itinerary σ n :=
  (tiling σ).curveGraph.q_injective h

/-- Finiteness of the origin component, in the existing finite-carrier form. -/
def FiniteOrigin (σ : SymbolField) : Prop := FinitePorts {s : LatticeHalfEdge // OnGamma σ s}

/-- A lap: the minimal positive period of the frozen directed orbit of the axis edge. -/
structure Lap (σ : SymbolField) where
  length : Nat
  positive : 0 < length
  period : itinerary σ length = axisEdge
  minimal : ∀ m, m < length → ¬ (0 < m ∧ itinerary σ m = axisEdge)

/-- A finite origin component has a minimal positive period. -/
theorem exists_lap {σ : SymbolField} (hfin : FiniteOrigin σ) : Nonempty (Lap σ) := by
  obtain ⟨i, j, hij, he⟩ :=
    finite_sequence_repeats hfin (fun n => ⟨itinerary σ n, itinerary_onGamma σ n⟩)
  have he' : itinerary σ i = itinerary σ j := congrArg Subtype.val he
  obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le (Nat.le_of_lt hij)
  have hper : itinerary σ k = axisEdge := by
    apply (tiling σ).curveGraph.power_injective i
    unfold itinerary at he'
    rw [hk, (tiling σ).curveGraph.power_add] at he'
    exact he'.symm
  obtain ⟨l, ⟨hl, hp⟩, hmin⟩ :=
    exists_least_nat (fun n => 0 < n ∧ itinerary σ n = axisEdge) ⟨k, by omega, hper⟩
  exact ⟨⟨l, hl, hp, hmin⟩⟩

namespace Lap
variable {σ : SymbolField} (lap : Lap σ)

theorem itinerary_mod (n : Nat) : itinerary σ n = itinerary σ (n % lap.length) :=
  (tiling σ).curveGraph.power_mod_period lap.period n

/-- Within one period the itinerary is injective: every entry half-edge of the curve occurs once. -/
theorem injective (i j : Nat) (hi : i < lap.length) (hj : j < lap.length)
    (h : itinerary σ i = itinerary σ j) : i = j := by
  have := (tiling σ).curveGraph.period_representatives_injective lap.minimal
    (i := ⟨i, hi⟩) (j := ⟨j, hj⟩) h
  exact congrArg Fin.val this

theorem succ_injective (i j : Nat) (hi : i < lap.length) (hj : j < lap.length)
    (h : itinerary σ (i + 1) = itinerary σ (j + 1)) : i = j :=
  lap.injective i j hi hj (itinerary_succ_injective σ h)

/-- The axis edge recurs exactly at the multiples of the period. -/
theorem axis_iff (n : Nat) : itinerary σ n = axisEdge ↔ n % lap.length = 0 := by
  rw [lap.itinerary_mod n]
  constructor
  · intro h
    apply Classical.byContradiction
    intro hne
    exact lap.minimal (n % lap.length) (Nat.mod_lt _ lap.positive) ⟨Nat.pos_of_ne_zero hne, h⟩
  · intro h
    rw [h]
    rfl

theorem not_axis_of_lt (n : Nat) (h0 : 0 < n) (hn : n < lap.length) : itinerary σ n ≠ axisEdge :=
  fun h => lap.minimal n hn ⟨h0, h⟩

/-- An entry half-edge lies on the origin curve iff the itinerary reaches it within one period. The other
Q-orbit of the component consists of exit half-edges. -/
theorem onGamma_entry_iff (p : LatticeHalfEdge) (hp : TruchetOrientation.isEntry p = true) :
    OnGamma σ p ↔ ∃ n, n < lap.length ∧ itinerary σ n = p := by
  constructor
  · intro h
    rcases ((tiling σ).curveGraph.connected_iff_two_orbits axisEdge p).mp h with ho | ho
    · obtain ⟨i, hi⟩ :=
        ((tiling σ).curveGraph.orbit_iff_period_representatives lap.positive lap.period p).mp ho
      exact ⟨i.val, i.isLt, hi⟩
    · exfalso
      obtain ⟨m, n, hmn⟩ := ho
      have hA : TruchetOrientation.isEntry (cross axisEdge) = false := by
        rw [TruchetOrientation.cross_entry, isEntry_axisEdge]
        rfl
      have h1 : TruchetOrientation.isEntry ((tiling σ).curveGraph.power m (cross axisEdge)) = false := by
        rw [TruchetOrientation.power_entry]
        exact hA
      have h2 : TruchetOrientation.isEntry ((tiling σ).curveGraph.power n p) = true := by
        rw [TruchetOrientation.power_entry]
        exact hp
      have hmn' : (tiling σ).curveGraph.power m (cross axisEdge) = (tiling σ).curveGraph.power n p := hmn
      rw [hmn', h2] at h1
      cases h1
  · rintro ⟨n, _, rfl⟩
    exact itinerary_onGamma σ n

end Lap

/-! ## Counting on lists -/

theorem countP_or_disjoint {α : Type u} (p q : α → Bool) (l : List α)
    (h : ∀ a, a ∈ l → ¬ (p a = true ∧ q a = true)) :
    l.countP (fun a => p a || q a) = l.countP p + l.countP q := by
  induction l with
  | nil => rfl
  | cons a l ih =>
    rw [List.countP_cons, List.countP_cons, List.countP_cons,
      ih (fun b hb => h b (List.mem_cons_of_mem a hb))]
    have ha := h a (List.mem_cons_self ..)
    cases hp : p a <;> cases hq : q a <;> simp [hp, hq] at ha ⊢ <;> omega

theorem countP_le_one_of_injective {α : Type u} [DecidableEq α] (f : Nat → α) (l : List Nat)
    (hl : l.Nodup) (hinj : ∀ i, i ∈ l → ∀ j, j ∈ l → f i = f j → i = j) (q : α) :
    l.countP (fun n => decide (f n = q)) ≤ 1 := by
  induction l with
  | nil => simp
  | cons a l ih =>
    rw [List.nodup_cons] at hl
    rw [List.countP_cons]
    by_cases hfa : f a = q
    · have hz : l.countP (fun n => decide (f n = q)) = 0 := by
        apply List.countP_eq_zero.mpr
        intro b hb hfb
        have hfb' : f b = q := of_decide_eq_true hfb
        have : b = a := hinj b (List.mem_cons_of_mem a hb) a (List.mem_cons_self ..) (hfb'.trans hfa.symm)
        exact hl.1 (this ▸ hb)
      rw [hz]
      simp [hfa]
    · have := ih hl.2 (fun i hi j hj => hinj i (List.mem_cons_of_mem a hi) j (List.mem_cons_of_mem a hj))
      simp [hfa]
      exact this

/-- A sequence injective on `range L` hits a target at most once; the count is the indicator of a hit. -/
theorem countP_range_injective {α : Type u} [DecidableEq α] (f : Nat → α) (L : Nat)
    (hinj : ∀ i j, i < L → j < L → f i = f j → i = j) (q : α) :
    (List.range L).countP (fun n => decide (f n = q)) = if (∃ n, n < L ∧ f n = q) then 1 else 0 := by
  by_cases hex : ∃ n, n < L ∧ f n = q
  · simp only [hex, ↓reduceIte]
    obtain ⟨n, hn, hq⟩ := hex
    have pos : 0 < (List.range L).countP (fun m => decide (f m = q)) :=
      List.countP_pos_iff.mpr ⟨n, List.mem_range.mpr hn, by simp [hq]⟩
    have le : (List.range L).countP (fun m => decide (f m = q)) ≤ 1 :=
      countP_le_one_of_injective f (List.range L) List.nodup_range
        (fun i hi j hj => hinj i j (List.mem_range.mp hi) (List.mem_range.mp hj)) q
    omega
  · simp only [hex, ↓reduceIte]
    exact List.countP_eq_zero.mpr
      (fun n hn hq => hex ⟨n, List.mem_range.mp hn, of_decide_eq_true hq⟩)

theorem halfEdge_eq_of (p : LatticeHalfEdge) {x : Cell} {s : Side} (hc : p.cell = x) (hs : p.side = s) :
    p = ⟨x, s⟩ := by
  cases p
  cases hc
  cases hs
  rfl

/-! ## Prefix counts and the counting facts of a lap -/

/-- Visits of `x` among the first `n` itinerary cells. -/
noncomputable def visitsBefore (σ : SymbolField) (n : Nat) (x : Cell) : Nat :=
  (List.range n).countP (fun k => decide ((itinerary σ k).cell = x))

/-- Crossings of the physical edge of `p` by the first `n` moves: move `k` goes from the exit half-edge
`internal (itinerary σ k)` to the entry half-edge `itinerary σ (k + 1)`. -/
noncomputable def crossingsBefore (σ : SymbolField) (n : Nat) (p : LatticeHalfEdge) : Nat :=
  (List.range n).countP
    (fun k => decide ((tiling σ).internal (itinerary σ k) = p ∨ itinerary σ (k + 1) = p))

theorem visitsBefore_zero (σ : SymbolField) (x : Cell) : visitsBefore σ 0 x = 0 := rfl
theorem crossingsBefore_zero (σ : SymbolField) (p : LatticeHalfEdge) : crossingsBefore σ 0 p = 0 := rfl

theorem visitsBefore_succ (σ : SymbolField) (n : Nat) (x : Cell) :
    visitsBefore σ (n + 1) x = visitsBefore σ n x + if (itinerary σ n).cell = x then 1 else 0 := by
  unfold visitsBefore
  rw [List.range_succ, List.countP_append, List.countP_cons, List.countP_nil]
  simp

theorem crossingsBefore_succ (σ : SymbolField) (n : Nat) (p : LatticeHalfEdge) :
    crossingsBefore σ (n + 1) p = crossingsBefore σ n p +
      if (tiling σ).internal (itinerary σ n) = p ∨ itinerary σ (n + 1) = p then 1 else 0 := by
  unfold crossingsBefore
  rw [List.range_succ, List.countP_append, List.countP_cons, List.countP_nil]
  simp

theorem visitsBefore_mono (σ : SymbolField) {m n : Nat} (h : m ≤ n) (x : Cell) :
    visitsBefore σ m x ≤ visitsBefore σ n x :=
  List.Sublist.countP_le (List.range_sublist.mpr h)

namespace Lap
variable {σ : SymbolField} (lap : Lap σ)

/-- The number of times a cell occurs in one period of the itinerary. -/
noncomputable def occurrences (x : Cell) : Nat := visitsBefore σ lap.length x

/-- The number of times the physical edge of `p` is crossed in one period. -/
noncomputable def crossings (p : LatticeHalfEdge) : Nat := crossingsBefore σ lap.length p

/-- Each cell occurs `visitCount σ x` times — zero, one or two — in one period. -/
theorem occurrences_eq_visitCount (x : Cell) : lap.occurrences x = visitCount σ x := by
  unfold occurrences visitsBefore visitCount
  have hcongr : (List.range lap.length).countP (fun n => decide ((itinerary σ n).cell = x)) =
      (List.range lap.length).countP (fun n =>
        decide (itinerary σ n = ⟨x, (entryPair (oddColour x)).1⟩) ||
        decide (itinerary σ n = ⟨x, (entryPair (oddColour x)).2⟩)) := by
    apply List.countP_congr
    intro n _
    constructor
    · intro h
      have hc : (itinerary σ n).cell = x := of_decide_eq_true h
      have he : entryB (oddColour x) (itinerary σ n).side = true := by
        have := itinerary_entry σ n
        rw [isEntry_eq', hc] at this
        exact this
      rcases (entry_iff_pair _ _).mp he with hs | hs
      · have : itinerary σ n = ⟨x, (entryPair (oddColour x)).1⟩ := halfEdge_eq_of _ hc hs
        simp [this]
      · have : itinerary σ n = ⟨x, (entryPair (oddColour x)).2⟩ := halfEdge_eq_of _ hc hs
        simp [this]
    · intro h
      rcases Bool.or_eq_true_iff.mp h with h' | h'
      · rw [of_decide_eq_true h']; simp
      · rw [of_decide_eq_true h']; simp
  rw [hcongr, countP_or_disjoint]
  · rw [countP_range_injective (itinerary σ) lap.length lap.injective,
      countP_range_injective (itinerary σ) lap.length lap.injective]
    unfold gammaIndicator
    have e1 := entryPair_fst_entry (oddColour x)
    have e2 := entryPair_snd_entry (oddColour x)
    have i1 : OnGamma σ ⟨x, (entryPair (oddColour x)).1⟩ ↔
        ∃ n, n < lap.length ∧ itinerary σ n = ⟨x, (entryPair (oddColour x)).1⟩ :=
      lap.onGamma_entry_iff _ (by rw [isEntry_eq']; exact e1)
    have i2 : OnGamma σ ⟨x, (entryPair (oddColour x)).2⟩ ↔
        ∃ n, n < lap.length ∧ itinerary σ n = ⟨x, (entryPair (oddColour x)).2⟩ :=
      lap.onGamma_entry_iff _ (by rw [isEntry_eq']; exact e2)
    simp only [i1, i2]
  · intro n _ ⟨h1, h2⟩
    have h1' := of_decide_eq_true h1
    have h2' := of_decide_eq_true h2
    rw [h1'] at h2'
    exact entryPair_ne (oddColour x) (congrArg HalfEdge.side h2')

/-- Shifting the itinerary by one within a period does not change the set of half-edges reached. -/
theorem exists_succ_iff (p : LatticeHalfEdge) :
    (∃ n, n < lap.length ∧ itinerary σ (n + 1) = p) ↔ (∃ m, m < lap.length ∧ itinerary σ m = p) := by
  constructor
  · rintro ⟨n, hn, hp⟩
    by_cases h : n + 1 < lap.length
    · exact ⟨n + 1, h, hp⟩
    · have hL : n + 1 = lap.length := by omega
      refine ⟨0, lap.positive, ?_⟩
      rw [itinerary_zero, ← lap.period, ← hL]
      exact hp
  · rintro ⟨m, hm, hp⟩
    cases m with
    | zero =>
      refine ⟨lap.length - 1, by omega, ?_⟩
      rw [Nat.sub_add_cancel lap.positive, lap.period]
      exact hp
    | succ k => exact ⟨k, by omega, hp⟩

/-- Each physical edge of the origin curve is crossed exactly once per period, and no other edge is
crossed: the count is the Γ-indicator of either representative. -/
theorem crossings_eq_gammaIndicator (p : LatticeHalfEdge) : lap.crossings p = gammaIndicator σ p := by
  unfold crossings crossingsBefore
  by_cases hp : TruchetOrientation.isEntry p = true
  · -- the exit representative of a move is never the entry half-edge p
    have hcongr : (List.range lap.length).countP
        (fun k => decide ((tiling σ).internal (itinerary σ k) = p ∨ itinerary σ (k + 1) = p)) =
        (List.range lap.length).countP (fun k => decide (itinerary σ (k + 1) = p)) := by
      apply List.countP_congr
      intro k _
      constructor
      · intro h
        rcases of_decide_eq_true h with h' | h'
        · exfalso
          have := TruchetOrientation.internal_entry (tiling σ) (itinerary σ k)
          rw [h', itinerary_entry, hp] at this
          cases this
        · simp [h']
      · intro h
        have h' := of_decide_eq_true h
        simp [h']
    rw [hcongr, countP_range_injective (fun k => itinerary σ (k + 1)) lap.length lap.succ_injective]
    unfold gammaIndicator
    simp only [lap.exists_succ_iff p, lap.onGamma_entry_iff p hp]
  · -- p is an exit half-edge: only the exit representative of a move can equal it
    have hp' : TruchetOrientation.isEntry p = false := by
      cases h : TruchetOrientation.isEntry p
      · rfl
      · exact absurd h hp
    have hcongr : (List.range lap.length).countP
        (fun k => decide ((tiling σ).internal (itinerary σ k) = p ∨ itinerary σ (k + 1) = p)) =
        (List.range lap.length).countP (fun k => decide (itinerary σ k = (tiling σ).internal p)) := by
      apply List.countP_congr
      intro k _
      constructor
      · intro h
        rcases of_decide_eq_true h with h' | h'
        · have : itinerary σ k = (tiling σ).internal p := by
            rw [← h', Configuration.internal_involutive]
          simp [this]
        · exfalso
          have := itinerary_entry σ (k + 1)
          rw [h', hp'] at this
          cases this
      · intro h
        have h' := of_decide_eq_true h
        have : (tiling σ).internal (itinerary σ k) = p := by
          rw [h', Configuration.internal_involutive]
        simp [this]
    rw [hcongr, countP_range_injective (itinerary σ) lap.length lap.injective]
    have hint : TruchetOrientation.isEntry ((tiling σ).internal p) = true := by
      rw [TruchetOrientation.internal_entry, hp']
      rfl
    unfold gammaIndicator
    simp only [← lap.onGamma_entry_iff _ hint, onGamma_internal]

end Lap
end TurmiteLean.Parity
