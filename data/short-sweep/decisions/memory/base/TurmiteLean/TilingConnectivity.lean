import TurmiteLean.TruchetTiles

namespace TurmiteLean
namespace Configuration
def internal (T : Configuration) (p : LatticeHalfEdge) : LatticeHalfEdge := ⟨p.cell, (T p.cell).mate p.side⟩
@[simp] theorem internal_cell (T : Configuration) (p : LatticeHalfEdge) : (T.internal p).cell = p.cell := rfl
@[simp] theorem internal_involutive (T : Configuration) (p : LatticeHalfEdge) : T.internal (T.internal p) = p := by
  obtain ⟨c,s⟩ := p
  simp [internal]
theorem internal_ne (T : Configuration) (p : LatticeHalfEdge) : T.internal p ≠ p := by
  intro h
  exact (T p.cell).mate_ne p.side (congrArg HalfEdge.side h)
def internalMatching (T : Configuration) : PerfectMatching LatticeHalfEdge :=
  ⟨T.internal, T.internal_involutive, T.internal_ne⟩
/-- No finiteness or closure restriction on the infinite configuration. -/
def curveGraph (T : Configuration) : AlternatingGraph LatticeHalfEdge := ⟨externalMatching, T.internalMatching⟩
def CurveConnected (T : Configuration) := T.curveGraph.Connected
theorem curve_equivalence (T : Configuration) : Equivalence T.CurveConnected := T.curveGraph.componentSetoid.iseqv
abbrev CurveComponent (T : Configuration) := T.curveGraph.Component
def curveComponent (T : Configuration) (p : LatticeHalfEdge) : T.CurveComponent := T.curveGraph.component p
end Configuration
end TurmiteLean
