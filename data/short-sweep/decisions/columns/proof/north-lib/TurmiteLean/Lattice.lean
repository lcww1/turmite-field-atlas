import TurmiteLean.FiniteCardinality

namespace TurmiteLean
abbrev Cell := Int × Int
abbrev LatticeHalfEdge := HalfEdge Cell

namespace Side
def opposite : Side → Side
  | .north => .south | .east => .west | .south => .north | .west => .east
@[simp] theorem opposite_involutive (s : Side) : s.opposite.opposite = s := by cases s <;> rfl
theorem opposite_ne (s : Side) : s.opposite ≠ s := by cases s <;> decide
def enumeration : Bijection Side (Fin 4) where
  toFun s := match s with | .north => 0 | .east => 1 | .south => 2 | .west => 3
  invFun i := if i = 0 then .north else if i = 1 then .east else if i = 2 then .south else .west
  left_inv s := by cases s <;> rfl
  right_inv := by decide
end Side

def neighbour (c : Cell) : Side → Cell
  | .north => (c.1, c.2+1) | .east => (c.1+1, c.2)
  | .south => (c.1, c.2-1) | .west => (c.1-1, c.2)
def cross (p : LatticeHalfEdge) : LatticeHalfEdge := ⟨neighbour p.cell p.side, p.side.opposite⟩
@[simp] theorem cross_involutive (p : LatticeHalfEdge) : cross (cross p) = p := by
  obtain ⟨⟨x,y⟩,s⟩ := p
  cases s <;> simp [cross, neighbour, Side.opposite]
theorem cross_ne (p : LatticeHalfEdge) : cross p ≠ p := by
  intro h
  exact p.side.opposite_ne (congrArg HalfEdge.side h)
def externalMatching : PerfectMatching LatticeHalfEdge := ⟨cross, cross_involutive, cross_ne⟩
def Adjacent (c d : Cell) : Prop := ∃ s, neighbour c s = d
theorem adjacency_symmetric {c d : Cell} (h : Adjacent c d) : Adjacent d c := by
  obtain ⟨s, rfl⟩ := h
  refine ⟨s.opposite, ?_⟩
  exact congrArg HalfEdge.cell (cross_involutive (⟨c,s⟩ : LatticeHalfEdge))

/-- Exact midpoint positions in doubled integer coordinates. -/
def midpoint (p : LatticeHalfEdge) : Cell := match p.side with
  | .north => (2*p.cell.1, 2*p.cell.2+1)
  | .east => (2*p.cell.1+1, 2*p.cell.2)
  | .south => (2*p.cell.1, 2*p.cell.2-1)
  | .west => (2*p.cell.1-1, 2*p.cell.2)
theorem cross_midpoint (p : LatticeHalfEdge) : midpoint (cross p) = midpoint p := by
  obtain ⟨⟨x,y⟩,s⟩ := p
  cases s <;> apply Prod.ext <;> simp [midpoint, cross, neighbour, Side.opposite] <;> omega
theorem shared_midpoint_distinct_labels (p : LatticeHalfEdge) :
    midpoint (cross p) = midpoint p ∧ cross p ≠ p := ⟨cross_midpoint p, cross_ne p⟩
end TurmiteLean
