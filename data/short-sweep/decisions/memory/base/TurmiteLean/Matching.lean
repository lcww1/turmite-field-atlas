import Std

namespace TurmiteLean

/-- An exhaustive finite list. Repeated entries do not affect finiteness. -/
def FinitePorts (P : Type u) : Prop := ∃ ports : List P, ∀ p, p ∈ ports

inductive Side where
  | north | east | south | west
  deriving DecidableEq, Repr

/-- Manuscript ports: Cell is the type of exchanged cells, not all lattice cells.
The two cell-side labels at a shared midpoint are kept distinct. -/
structure HalfEdge (Cell : Type u) where
  cell : Cell
  side : Side
  deriving DecidableEq, Repr

theorem finite_halfEdges {Cell : Type u} (finite : FinitePorts Cell) :
    FinitePorts (HalfEdge Cell) := by
  obtain ⟨cells, covers⟩ := finite
  let sides : List Side := [.north, .east, .south, .west]
  refine ⟨cells.flatMap (fun c => sides.map (fun s => HalfEdge.mk c s)), ?_⟩
  intro p
  apply List.mem_flatMap.mpr
  refine ⟨p.cell, covers p.cell, ?_⟩
  apply List.mem_map.mpr
  refine ⟨p.side, ?_, ?_⟩
  · cases p.side <;> simp [sides]
  · cases p; rfl

/-- A bijection with its inverse, using only Lean's standard library. -/
structure Bijection (A : Sort u) (B : Sort v) where
  toFun : A → B
  invFun : B → A
  left_inv : ∀ a, invFun (toFun a) = a
  right_inv : ∀ b, toFun (invFun b) = b

/-- The two fields are the manuscript's matching hypotheses, not the result. -/
structure PerfectMatching (P : Type u) where
  mate : P → P
  involutive : ∀ p, mate (mate p) = p
  fixedPointFree : ∀ p, mate p ≠ p

namespace PerfectMatching
variable {P : Type u} (M : PerfectMatching P)

theorem injective {p q : P} (h : M.mate p = M.mate q) : p = q := by
  have := congrArg M.mate h
  simpa [M.involutive] using this

theorem surjective (p : P) : ∃ q, M.mate q = p := ⟨M.mate p, M.involutive p⟩

theorem matching_symmetry (p q : P) : M.mate p = q ↔ M.mate q = p := by
  constructor <;> intro h <;> subst_vars <;> simp [M.involutive]

def bijection : Bijection P P :=
  ⟨M.mate, M.mate, M.involutive, M.involutive⟩

/-- Identifying the two endpoints of one undirected matching edge. -/
def edgeSetoid : Setoid P where
  r p q := p = q ∨ M.mate p = q
  iseqv := ⟨fun _ => Or.inl rfl,
    fun h => h.elim (fun h => Or.inl h.symm)
      (fun h => Or.inr ((M.matching_symmetry _ _).mp h)),
    by
      intro p q r hpq hqr
      rcases hpq with h | h <;> rcases hqr with k | k
      · exact Or.inl (h.trans k)
      · exact Or.inr (by simpa [h] using k)
      · exact Or.inr (h.trans k)
      · exact Or.inl (by simpa [← h, M.involutive] using k)⟩

def Edge := Quotient M.edgeSetoid
def edge (p : P) : M.Edge := Quotient.mk _ p

theorem edge_eq_iff (p q : P) : M.edge p = M.edge q ↔ p = q ∨ M.mate p = q :=
  ⟨fun h => Quotient.exact h, fun h => Quotient.sound (s := M.edgeSetoid) h⟩

theorem edge_mate (p : P) : M.edge (M.mate p) = M.edge p :=
  Quotient.sound (Or.inr (M.involutive p))

end PerfectMatching
end TurmiteLean
