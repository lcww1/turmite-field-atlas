import TurmiteLean.TilingConnectivity

namespace TurmiteLean
/-- An extensional finite cell set represented by a list without repetition. -/
structure ExchangedCells where
  cells : List Cell
  nodup : cells.Nodup
namespace ExchangedCells
def Contains (F : ExchangedCells) (c : Cell) : Prop := c ∈ F.cells
instance (F : ExchangedCells) (c : Cell) : Decidable (F.Contains c) := inferInstanceAs (Decidable (c ∈ F.cells))
def size (F : ExchangedCells) : Nat := F.cells.length
def CellIn (F : ExchangedCells) := {c : Cell // F.Contains c}
def Port (F : ExchangedCells) := HalfEdge F.CellIn
def global (F : ExchangedCells) (p : F.Port) : LatticeHalfEdge := ⟨p.cell.val, p.side⟩
theorem global_injective (F : ExchangedCells) {p q : F.Port} (h : F.global p = F.global q) : p = q := by
  obtain ⟨c,s⟩ := p
  obtain ⟨d,t⟩ := q
  have hc : c = d := Subtype.ext (congrArg HalfEdge.cell h)
  have hs : s = t := congrArg HalfEdge.side h
  cases hc; cases hs; rfl
noncomputable def cellEnumeration (F : ExchangedCells) : Bijection (Fin F.size) F.CellIn := by
  have ix (c : F.CellIn) : ∃ i : Fin F.size, F.cells[i.val]'i.isLt = c.val := by
    obtain ⟨i, hi, he⟩ := List.mem_iff_getElem.mp c.property
    exact ⟨⟨i,hi⟩,he⟩
  exact {
    toFun := fun i => ⟨F.cells[i.val]'i.isLt, List.getElem_mem i.isLt⟩
    invFun := fun c => Classical.choose (ix c)
    left_inv := fun i => Fin.ext (F.nodup.eq_of_getElem_eq _ _ (Classical.choose_spec (ix _)))
    right_inv := fun c => Subtype.ext (Classical.choose_spec (ix c)) }
def portProduct (F : ExchangedCells) : Bijection F.Port (F.CellIn × Side) :=
  ⟨fun p => (p.cell,p.side), fun p => ⟨p.1,p.2⟩, fun p => by cases p; rfl, fun p => rfl⟩
theorem cell_cardinality (F : ExchangedCells) : HasCardinality F.CellIn F.size := ⟨F.cellEnumeration.symm⟩
theorem port_cardinality (F : ExchangedCells) : HasCardinality F.Port (4*F.size) := by
  have h : F.size*4 = 4*F.size := Nat.mul_comm _ _
  rw [← h]
  exact ⟨F.portProduct.trans ((F.cellEnumeration.symm.prod Side.enumeration).trans (finProduct F.size 4))⟩
theorem finite_ports (F : ExchangedCells) : FinitePorts F.Port := finite_of_cardinality F.port_cardinality

def switchConfiguration (F : ExchangedCells) (T : Configuration) : Configuration :=
  fun c => if F.Contains c then (T c).switch else T c
theorem unchanged_off_set (F : ExchangedCells) (T : Configuration) (c : Cell) (h : ¬ F.Contains c) :
    F.switchConfiguration T c = T c := by simp [switchConfiguration, h]
theorem switched_on_set (F : ExchangedCells) (T : Configuration) (c : Cell) (h : F.Contains c) :
    F.switchConfiguration T c = (T c).switch := by simp [switchConfiguration, h]
theorem switchConfiguration_involutive (F : ExchangedCells) (T : Configuration) :
    F.switchConfiguration (F.switchConfiguration T) = T := by
  funext c
  by_cases h : F.Contains c <;> simp [switchConfiguration, h]

def Affected (F : ExchangedCells) (T : Configuration) (c : T.CurveComponent) : Prop :=
  ∃ p : F.Port, T.curveComponent (F.global p) = c
def AffectedComponents (F : ExchangedCells) (T : Configuration) := {c : T.CurveComponent // F.Affected T c}
def Unaffected (F : ExchangedCells) (T : Configuration) (c : T.CurveComponent) : Prop := ¬ F.Affected T c
theorem affected_iff_meets (F : ExchangedCells) (T : Configuration) (c : T.CurveComponent) :
    F.Affected T c ↔ ∃ h : LatticeHalfEdge, F.Contains h.cell ∧ T.curveComponent h = c := by
  constructor
  · rintro ⟨p,h⟩; exact ⟨F.global p,p.cell.property,h⟩
  · rintro ⟨⟨x,s⟩,hx,h⟩; exact ⟨⟨⟨x,hx⟩,s⟩,h⟩
end ExchangedCells
end TurmiteLean
