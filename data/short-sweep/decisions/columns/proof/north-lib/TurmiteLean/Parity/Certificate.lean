import TurmiteLean.Parity.Symbols

/-!
# Parity certificates

A certificate (M7_PARITY_REDUCTION.md §1.1 and the class 𝒜 of its preamble) is a parity label on the
half-edges of the lattice which is

* consistent on the two half-edge representatives of a physical edge (`cross_consistent`),
* constant along each tile arc of the frozen tiling of the symbol field (`arc_constant`) — hence, by
  `constant_on_connected`, constant along every curve component of the existing `curveGraph`,
* related to the symbols by the cell equation (PI): the symbol parity equals the sum of the labels on the
  cell's two arcs, stated on the two entry sides (one per arc; `cell_equation_arcs` gives the form for any
  two sides on different arcs),
* equal to the distinguished origin label `o` on the axis edge (`origin_label`), and
* zero on every half-edge of every unvisited cell (`unvisited_zero`).

The axis edge is the south side of the origin cell: THEOREM.md's start state is (0, N), reached by crossing
the edge with midpoint m₀ = (0, −½) northward, which is the south edge of the cell (0, 0); in the lattice's
doubled coordinates `midpoint axisEdge = (0, −1)`. The distinguished curve of a tiling is the curve component
of this half-edge (`Lap.lean`).
-/

namespace TurmiteLean.Parity

/-- Half-edge labels modulo 2. -/
abbrev Labels := LatticeHalfEdge → Parity

/-- The axis edge: the south side of the origin cell. -/
def axisEdge : LatticeHalfEdge := ⟨(0, 0), .south⟩

theorem axisEdge_midpoint : midpoint axisEdge = (0, -1) := rfl

/-- A parity certificate for the symbol field `σ`, the visited set `V` and the origin label `o`. -/
structure Certificate (σ : SymbolField) (V : Cell → Bool) (o : Parity) where
  τ : Labels
  cross_consistent : ∀ p, τ (cross p) = τ p
  arc_constant : ∀ p, τ ((tiling σ).internal p) = τ p
  cell_equation : ∀ x, parity (σ x) =
    τ ⟨x, (entryPair (oddColour x)).1⟩ + τ ⟨x, (entryPair (oddColour x)).2⟩
  origin_label : τ axisEdge = o
  unvisited_zero : ∀ x, V x = false → ∀ s, τ ⟨x, s⟩ = 0

namespace Certificate
variable {σ : SymbolField} {V : Cell → Bool} {o : Parity} (C : Certificate σ V o)

/-- Labels are constant along curve components of the frozen tiling. -/
theorem constant_on_connected {p q : LatticeHalfEdge} (h : (tiling σ).CurveConnected p q) :
    C.τ p = C.τ q := by
  induction h with
  | refl => rfl
  | segment _ ih => exact ih.trans (C.cross_consistent _).symm
  | repairing _ ih => exact ih.trans (C.arc_constant _).symm

/-- The curve label: the common label of a curve component. -/
def curveLabel : (tiling σ).CurveComponent → Parity :=
  Quotient.lift C.τ (fun _ _ h => C.constant_on_connected h)

theorem curveLabel_component (p : LatticeHalfEdge) :
    C.curveLabel ((tiling σ).curveComponent p) = C.τ p := rfl

/-- Edge labels and curve labels determine each other on a component. -/
theorem label_eq_iff_curveLabel (p q : LatticeHalfEdge) (h : (tiling σ).CurveConnected p q) :
    C.τ p = C.curveLabel ((tiling σ).curveComponent q) := by
  rw [curveLabel_component]; exact C.constant_on_connected h

theorem mate_label (x : Cell) (s : Side) : C.τ ⟨x, (tiling σ x).mate s⟩ = C.τ ⟨x, s⟩ :=
  C.arc_constant ⟨x, s⟩

/-- A side's label is the label of the entry side on its arc. -/
theorem label_arcEntry (x : Cell) (s : Side) :
    C.τ ⟨x, s⟩ = C.τ ⟨x, arcEntry (oddColour x) (tiling σ x) s⟩ := by
  rcases arcEntry_mem (oddColour x) (tiling σ x) s with h | h
  · rw [h]
  · rw [h, C.mate_label]

/-- The cell equation for any two sides on different arcs: the symbol parity is the sum of the two arc
labels. -/
theorem cell_equation_arcs (x : Cell) (s u : Side) (hu : u ≠ s) (hm : u ≠ (tiling σ x).mate s) :
    parity (σ x) = C.τ ⟨x, s⟩ + C.τ ⟨x, u⟩ := by
  rw [C.label_arcEntry x s, C.label_arcEntry x u, C.cell_equation x]
  rcases arcEntry_pair (oddColour x) (tiling σ x) s u hu hm with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · rw [h1, h2]
  · rw [h1, h2, parity_add_comm]

/-- The general cell identity with a known role-arc label `r`. -/
theorem cell_identity_role (x : Cell) (s u : Side) (hu : u ≠ s) (hm : u ≠ (tiling σ x).mate s)
    (r : Parity) (hr : C.τ ⟨x, s⟩ = r) : parity (σ x) = r + C.τ ⟨x, u⟩ := by
  rw [C.cell_equation_arcs x s u hu hm, hr]

/-- Changing the origin parameter along an equality. -/
def castOrigin {o' : Parity} (h : o = o') : Certificate σ V o' :=
  { C with origin_label := C.origin_label.trans h }

@[simp] theorem castOrigin_τ {o' : Parity} (h : o = o') : (C.castOrigin h).τ = C.τ := rfl

end Certificate

/-- Sanity example: an everywhere-even symbol field with all-zero labels is a certificate with origin
label 0 for any visited set. -/
def evenZeroCertificate (σ : SymbolField) (h : ∀ x, parity (σ x) = 0) (V : Cell → Bool) :
    Certificate σ V 0 where
  τ := fun _ => 0
  cross_consistent := fun _ => rfl
  arc_constant := fun _ => rfl
  cell_equation := fun x => by rw [h x]; rfl
  origin_label := rfl
  unvisited_zero := fun _ _ _ => rfl

end TurmiteLean.Parity
