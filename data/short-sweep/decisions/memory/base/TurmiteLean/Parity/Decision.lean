import TurmiteLean.Parity.Transport

/-!
# The affine decision formulas

`Certificate.cell_identity_role` (Certificate.lean) is the general cell identity with a known role-arc
label. Here the role labels are derived — `companion_label` (origin label 1, an odd lap: an exchanged singly
passed cell's other arc has label 0) and `fossil_label` (origin label 0, an even lap: label 1) — from the
exchange rule and the flip law, and transported with P1 to give the manuscript-facing instances
(M7_PARITY_REDUCTION.md (DC), §1.3):

* `node7_formula`: p′(y) = τ_i(K_i(b_y)) — the parity of y's symbol at T_{i+3} equals the T_i-label of y's
  other arc, when y is untouched by laps i, i+1, i+2 and its role arc lies on a companion attached by lap i+2;
* `node11_formula`: π′(z) = 1 + τ_i(K_i(b_z)) — the parity of z's symbol at T_{i+2} is the complement of
  the T_i-label of z's other arc, when z is untouched by laps i, i+1, i+2 and its role arc lies on a fossil
  attached by lap i+3.

Times: the certificate `C` is at the odd return T_i (origin label 1); `lapIter k σ` is T_{i+k}; the
certificates at T_{i+2}, T_{i+3} are `C.propagateIter 2`, `C.propagateIter 3`, with origin labels 1 and 0.
The hypotheses name the site of the role curve explicitly (a singly passed cell exchanged by the lap in
question, whose other arc is curve-connected in that lap's tiling to the decision cell's role arc). The
residual convention is visible in the formulas: an external source supplying τ_i(K_i(b)) gives p′ directly
and π′ as its complement.
-/

namespace TurmiteLean.Parity
open Classical

theorem parity_zero_add (a : Parity) : 0 + a = a := by
  revert a; decide

namespace Certificate
variable {σ : SymbolField} {V : Cell → Bool}

/-- Companion label 0 (odd lap): an exchanged singly passed cell has label 0 on its other arc. -/
theorem companion_label (C : Certificate σ V 1) (x : Cell) (hc : visitCount σ x = 1)
    (hx : Exchanged σ x) (u : Side) (hu : ¬ OnGamma σ ⟨x, u⟩) : C.τ ⟨x, u⟩ = 0 := by
  rcases (visitCount_one_iff σ x).mp hc with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · have he2 : C.τ ⟨x, (entryPair (oddColour x)).2⟩ = 1 + 1 := (C.flip_law_fst x h1 h2).mp hx
    rw [C.label_arcEntry x u]
    rcases (entry_iff_pair (oddColour x) _).mp (arcEntry_entry (oddColour x) (tiling σ x) u) with h | h
    · exact absurd ((onGamma_arcEntry σ x u).mp (by rw [h]; exact h1)) hu
    · rw [h, he2]; decide
  · have he1 : C.τ ⟨x, (entryPair (oddColour x)).1⟩ = 1 + 1 := (C.flip_law_snd x h1 h2).mp hx
    rw [C.label_arcEntry x u]
    rcases (entry_iff_pair (oddColour x) _).mp (arcEntry_entry (oddColour x) (tiling σ x) u) with h | h
    · rw [h, he1]; decide
    · exact absurd ((onGamma_arcEntry σ x u).mp (by rw [h]; exact h2)) hu

/-- Fossil label 1 (even lap): an exchanged singly passed cell has label 1 on its other arc. -/
theorem fossil_label (C : Certificate σ V 0) (x : Cell) (hc : visitCount σ x = 1)
    (hx : Exchanged σ x) (u : Side) (hu : ¬ OnGamma σ ⟨x, u⟩) : C.τ ⟨x, u⟩ = 1 := by
  rcases (visitCount_one_iff σ x).mp hc with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · have he2 : C.τ ⟨x, (entryPair (oddColour x)).2⟩ = 0 + 1 := (C.flip_law_fst x h1 h2).mp hx
    rw [C.label_arcEntry x u]
    rcases (entry_iff_pair (oddColour x) _).mp (arcEntry_entry (oddColour x) (tiling σ x) u) with h | h
    · exact absurd ((onGamma_arcEntry σ x u).mp (by rw [h]; exact h1)) hu
    · rw [h, he2]; decide
  · have he1 : C.τ ⟨x, (entryPair (oddColour x)).1⟩ = 0 + 1 := (C.flip_law_snd x h1 h2).mp hx
    rw [C.label_arcEntry x u]
    rcases (entry_iff_pair (oddColour x) _).mp (arcEntry_entry (oddColour x) (tiling σ x) u) with h | h
    · rw [h, he1]; decide
    · exact absurd ((onGamma_arcEntry σ x u).mp (by rw [h]; exact h2)) hu

/-- **Node (7′).** `C` certifies the odd return T_i. The decision cell `y` is untouched by laps i, i+1, i+2;
its role arc `a` lies on the companion attached at lap i+2 at the site `x` (singly passed by Γ_{i+2},
exchanged by lap i+2, with `u` a side of its other arc); `b` is a side of y's other arc. Then the parity of
y's symbol at T_{i+3} — the bit p′(y) — equals the T_i-label of y's other arc. -/
theorem node7_formula (C : Certificate σ V 1) (y : Cell) (hy : UntouchedDuring σ 3 y)
    (x : Cell) (hx1 : visitCount (lapIter 2 σ) x = 1) (hx : Exchanged (lapIter 2 σ) x)
    (u : Side) (hu : ¬ OnGamma (lapIter 2 σ) ⟨x, u⟩)
    (a : Side) (hinc : (tiling (lapIter 2 σ)).CurveConnected ⟨x, u⟩ ⟨y, a⟩)
    (b : Side) (hb : b ≠ a) (hb' : b ≠ (tiling σ y).mate a) :
    parity (lapIter 3 σ y) = C.τ ⟨y, b⟩ := by
  let C2 := (C.propagateIter 2).castOrigin (by decide : originIter 2 1 = 1)
  have hxu : C2.τ ⟨x, u⟩ = 0 := C2.companion_label x hx1 hx u hu
  have ha2 : (C.propagateIter 2).τ ⟨y, a⟩ = 0 := by
    have := C2.constant_on_connected hinc
    exact this.symm.trans hxu
  have ha : C.τ ⟨y, a⟩ = 0 := by
    rw [← C.iter_label 2 y (untouchedDuring_mono (by omega) hy) a]
    exact ha2
  rw [iter_symbol 3 y hy, C.cell_equation_arcs y a b hb hb', ha, parity_zero_add]

/-- The node-(7′) bit decides membership of F_{i+3}: if y is passed once by Γ_{i+3}, lap i+3 exchanges it
iff the T_i-label of its other arc is 1. -/
theorem node7_decides_exchange (C : Certificate σ V 1) (y : Cell) (hy : UntouchedDuring σ 3 y)
    (x : Cell) (hx1 : visitCount (lapIter 2 σ) x = 1) (hx : Exchanged (lapIter 2 σ) x)
    (u : Side) (hu : ¬ OnGamma (lapIter 2 σ) ⟨x, u⟩)
    (a : Side) (hinc : (tiling (lapIter 2 σ)).CurveConnected ⟨x, u⟩ ⟨y, a⟩)
    (b : Side) (hb : b ≠ a) (hb' : b ≠ (tiling σ y).mate a)
    (hy3 : visitCount (lapIter 3 σ) y = 1) :
    Exchanged (lapIter 3 σ) y ↔ C.τ ⟨y, b⟩ = 1 := by
  rw [exchanged_single_iff _ y hy3, C.node7_formula y hy x hx1 hx u hu a hinc b hb hb']

/-- **Node (11′).** `C` certifies the odd return T_i. The decision cell `z` is untouched by laps i, i+1,
i+2; its role arc `f` lies on the fossil attached at lap i+3 at the site `w` (singly passed by Γ_{i+3},
exchanged by lap i+3, with `u` a side of its other arc); `b` is a side of z's other arc. Then the parity of
z's symbol at T_{i+2} — the stored bit π′(z) — is the complement of the T_i-label of z's other arc. -/
theorem node11_formula (C : Certificate σ V 1) (z : Cell) (hz : UntouchedDuring σ 3 z)
    (w : Cell) (hw1 : visitCount (lapIter 3 σ) w = 1) (hw : Exchanged (lapIter 3 σ) w)
    (u : Side) (hu : ¬ OnGamma (lapIter 3 σ) ⟨w, u⟩)
    (f : Side) (hinc : (tiling (lapIter 3 σ)).CurveConnected ⟨w, u⟩ ⟨z, f⟩)
    (b : Side) (hb : b ≠ f) (hb' : b ≠ (tiling σ z).mate f) :
    parity (lapIter 2 σ z) = 1 + C.τ ⟨z, b⟩ := by
  let C3 := (C.propagateIter 3).castOrigin (by decide : originIter 3 1 = 0)
  have hwu : C3.τ ⟨w, u⟩ = 1 := C3.fossil_label w hw1 hw u hu
  have hf3 : (C.propagateIter 3).τ ⟨z, f⟩ = 1 := by
    have := C3.constant_on_connected hinc
    exact this.symm.trans hwu
  have hf : C.τ ⟨z, f⟩ = 1 := by
    rw [← C.iter_label 3 z hz f]
    exact hf3
  rw [iter_symbol 2 z (untouchedDuring_mono (by omega) hz), C.cell_equation_arcs z f b hb hb', hf]

end Certificate
end TurmiteLean.Parity
