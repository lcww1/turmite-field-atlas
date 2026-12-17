import TurmiteLean.SegmentExtraction

namespace TurmiteLean
namespace SegmentExtraction
variable (T : Configuration) (F : ExchangedCells) (termination : Terminates T F)

/-- A segment is the whole surviving connected component containing its ports. -/
noncomputable def geometricSegment (p : F.Port) : GeometricSegment T F :=
  ⟨survivingComponent T F (F.global p), p, rfl⟩

theorem geometricSegment_eq_iff (p q : F.Port) :
    geometricSegment T F p = geometricSegment T F q ↔
      (matching T F termination).edge p = (matching T F termination).edge q := by
  constructor
  · intro h
    have hc := congrArg Subtype.val h
    have hr : SurvivingConnected T F (F.global p) (F.global q) := Quotient.exact hc
    exact ((matching T F termination).edge_eq_iff p q).mpr
      ((surviving_ports_iff T F termination p q).mp hr)
  · intro h
    apply Subtype.ext
    apply Quotient.sound (s := survivingSetoid T F)
    exact (surviving_ports_iff T F termination p q).mpr
      (((matching T F termination).edge_eq_iff p q).mp h)

/-- Every boundary port belongs to exactly one geometric segment; it also contains
its unique distinct matched endpoint, and no other boundary port. -/
theorem unique_geometric_segment (p : F.Port) :
    ∃ c : GeometricSegment T F,
      (survivingComponent T F (F.global p) = c.val) ∧
      ∀ d : GeometricSegment T F, survivingComponent T F (F.global p) = d.val → d = c :=
  ⟨geometricSegment T F p, rfl, fun _d h => Subtype.ext h.symm⟩

/-- Every actual surviving segment has exactly two distinct boundary ports. -/
theorem geometric_segment_two_ports (termination : Terminates T F) (c : GeometricSegment T F) :
    ∃ p q : F.Port, q ≠ p ∧ ∀ r : F.Port,
      survivingComponent T F (F.global r) = c.val ↔ r = p ∨ r = q := by
  obtain ⟨p,hp⟩ := c.property
  refine ⟨p,(matching T F termination).mate p,(matching T F termination).fixedPointFree p,?_⟩
  intro r
  have he : survivingComponent T F (F.global r) = c.val ↔
      SurvivingConnected T F (F.global p) (F.global r) := by
    constructor
    · intro hr
      exact Quotient.exact (hp.trans hr.symm)
    · intro hr
      exact (Quotient.sound (s := survivingSetoid T F) hr).symm.trans hp
  rw [he,surviving_ports_iff T F termination]
  constructor
  · rintro (h | h)
    · exact Or.inl h.symm
    · exact Or.inr h.symm
  · rintro (h | h)
    · exact Or.inl h.symm
    · exact Or.inr h.symm

noncomputable def segmentEdgeBijection :
    Bijection (matching T F termination).Edge (GeometricSegment T F) := by
  let toGeom : (matching T F termination).Edge → GeometricSegment T F :=
    Quotient.lift (geometricSegment T F) (fun p q h =>
      (geometricSegment_eq_iff T F termination p q).mpr (Quotient.sound h))
  let rep (c : GeometricSegment T F) : F.Port := Classical.choose c.property
  have repSpec (c : GeometricSegment T F) : geometricSegment T F (rep c) = c :=
    Subtype.ext (Classical.choose_spec c.property)
  exact {
    toFun := toGeom
    invFun := fun c => (matching T F termination).edge (rep c)
    left_inv := by
      intro e
      induction e using Quotient.inductionOn with
      | h p => exact (geometricSegment_eq_iff T F termination _ _).mp (repSpec (geometricSegment T F p))
    right_inv := repSpec }

theorem segment_edge_cardinality : HasCardinality (matching T F termination).Edge (2*F.size) :=
  (matching T F termination).edge_cardinality (by
    rw [show 2*(2*F.size) = 4*F.size by omega]
    exact F.port_cardinality)

theorem geometric_segment_cardinality (termination : Terminates T F) :
    HasCardinality (GeometricSegment T F) (2*F.size) := by
  obtain ⟨e⟩ := segment_edge_cardinality T F termination
  exact ⟨(segmentEdgeBijection T F termination).symm.trans e⟩

end SegmentExtraction

namespace GeometricSkeleton
variable (T : Configuration) (F : ExchangedCells)

/-- The switched physical tile at each exchanged cell. -/
def repairingMate (p : F.Port) : F.Port := ⟨p.cell, (T p.cell.val).switch.mate p.side⟩
theorem repairing_involutive (p : F.Port) : repairingMate T F (repairingMate T F p) = p := by
  obtain ⟨c,s⟩ := p
  simp only [repairingMate, Tile.mate_involutive]
  rfl
theorem repairing_ne (p : F.Port) : repairingMate T F p ≠ p := by
  intro h
  exact (T p.cell.val).switch.mate_ne p.side (congrArg HalfEdge.side h)
def repairingMatching : PerfectMatching F.Port := ⟨repairingMate T F, repairing_involutive T F, repairing_ne T F⟩
theorem repairing_is_new_arc (p : F.Port) :
    F.global ((repairingMatching T F).mate p) = (F.switchConfiguration T).internal (F.global p) := by
  simp [repairingMatching,repairingMate,Configuration.internal,ExchangedCells.global,
    ExchangedCells.switchConfiguration,p.cell.property]
theorem repairing_edge_cardinality : HasCardinality (repairingMatching T F).Edge (2*F.size) :=
  (repairingMatching T F).edge_cardinality (by
    rw [show 2*(2*F.size) = 4*F.size by omega]
    exact F.port_cardinality)

/-- Instantiates the existing alternating graph from extracted geometric matchings. -/
noncomputable def graph (termination : SegmentExtraction.Terminates T F) : AlternatingGraph F.Port :=
  ⟨SegmentExtraction.matching T F termination,repairingMatching T F⟩

theorem skeleton_finite_cycles (termination : SegmentExtraction.Terminates T F) (p : F.Port) :
    Nonempty ((graph T F termination).AlternatingCycle p) :=
  (graph T F termination).component_alternating_cycle F.finite_ports p

noncomputable def skeleton_orbit_pair_bijection (termination : SegmentExtraction.Terminates T F) :
    Bijection (graph T F termination).Component (graph T F termination).OrbitPair :=
  (graph T F termination).componentOrbitPairBijection

end GeometricSkeleton
end TurmiteLean
