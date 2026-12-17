import TurmiteLean.ReconstructionBijection

namespace TurmiteLean
namespace Configuration
/-- One internal arc, retaining its cell and its actual paired sides. -/
abbrev Arc (T : Configuration) := T.internalMatching.Edge

def arc (T : Configuration) (r : LatticeHalfEdge) : T.Arc := T.internalMatching.edge r

def arcCell (T : Configuration) : T.Arc → Cell := Quotient.lift HalfEdge.cell (by
  intro p q h; rcases h with rfl | h
  · rfl
  · simpa [internalMatching,internal] using congrArg HalfEdge.cell h)

def arcCurve (T : Configuration) : T.Arc → T.CurveComponent := Quotient.lift T.curveComponent (by
  intro p q h
  apply Quotient.sound (s := T.curveGraph.componentSetoid)
  rcases h with rfl | h
  · exact .refl _
  · rw [← h]; exact (AlternatingGraph.Connected.refl (G := T.curveGraph) p).repairing)

@[simp] theorem arcCell_arc (T : Configuration) (r : LatticeHalfEdge) : T.arcCell (T.arc r) = r.cell := rfl
@[simp] theorem arcCurve_arc (T : Configuration) (r : LatticeHalfEdge) :
    T.arcCurve (T.arc r) = T.curveComponent r := rfl

theorem arc_eq_iff (T : Configuration) (r s : LatticeHalfEdge) :
    T.arc r = T.arc s ↔ r = s ∨ T.internal r = s := T.internalMatching.edge_eq_iff r s

def CurveArcs (T : Configuration) (c : T.CurveComponent) (a : T.Arc) : Prop := T.arcCurve a = c
/-- Independently from reconstruction: cells of the actual internal arcs of a curve. -/
def CurveSupport (T : Configuration) (c : T.CurveComponent) (x : Cell) : Prop :=
  ∃ a : T.Arc, T.CurveArcs c a ∧ T.arcCell a = x

theorem curveSupport_halfedge (T : Configuration) (c : T.CurveComponent) (x : Cell) :
    T.CurveSupport c x ↔ ∃ r : LatticeHalfEdge, T.curveComponent r = c ∧ r.cell = x := by
  constructor
  · rintro ⟨a,ha,hx⟩
    obtain ⟨r,hr⟩ := T.internalMatching.edge_has_representative a
    subst a; exact ⟨r,ha,hx⟩
  · rintro ⟨r,hr,hx⟩; exact ⟨T.arc r,hr,hx⟩
end Configuration

namespace ExchangedArcGeometry
open Reconstruction GeometricSkeleton
variable (T : Configuration) (F : ExchangedCells)

/-- The actual new arc represented by an R-edge, not an assignment of its cell. -/
def exchangedArc : (repairingMatching T F).Edge → (F.switchConfiguration T).Arc :=
  Quotient.lift (fun p => (F.switchConfiguration T).arc (F.global p)) (by
    intro p q h; rcases h with rfl | h
    · rfl
    · rw [← h,repairing_is_new_arc]
      exact ((F.switchConfiguration T).internalMatching.edge_mate _).symm)

noncomputable def exchangedClass (termination : SegmentExtraction.Terminates T F) :
    (repairingMatching T F).Edge → (graph T F termination).Component :=
  Quotient.lift (graph T F termination).component (by
    intro p q h
    apply Quotient.sound (s := (graph T F termination).componentSetoid)
    rcases h with rfl | h
    · exact .refl _
    · rw [← h]; exact (AlternatingGraph.Connected.refl (G := graph T F termination) p).repairing)

@[simp] theorem exchangedArc_edge (p : F.Port) :
    exchangedArc T F ((repairingMatching T F).edge p) = (F.switchConfiguration T).arc (F.global p) := rfl
@[simp] theorem exchangedClass_edge (termination : SegmentExtraction.Terminates T F) (p : F.Port) :
    exchangedClass T F termination ((repairingMatching T F).edge p) = (graph T F termination).component p := rfl

theorem exchangedArc_cell (p : F.Port) :
    (F.switchConfiguration T).arcCell (exchangedArc T F ((repairingMatching T F).edge p)) = p.cell.val := rfl

theorem exchangedArc_injective {a b : (repairingMatching T F).Edge}
    (h : exchangedArc T F a = exchangedArc T F b) : a = b := by
  induction a using Quotient.inductionOn with
  | h p =>
    induction b using Quotient.inductionOn with
    | h q =>
      apply (repairingMatching T F).edge_eq_iff p q |>.mpr
      rcases ((F.switchConfiguration T).arc_eq_iff _ _).mp h with he | he
      · exact Or.inl (F.global_injective he)
      · exact Or.inr (F.global_injective ((repairing_is_new_arc T F p).trans he))

/-- Exactly the actual new arcs at exchanged cells are represented by R-edges. -/
theorem exchangedArc_image (a : (F.switchConfiguration T).Arc) :
    F.Contains ((F.switchConfiguration T).arcCell a) ↔
      ∃ e : (repairingMatching T F).Edge, exchangedArc T F e = a := by
  constructor
  · induction a using Quotient.inductionOn with
    | h r =>
      intro hit
      let p := ReconstructionConnectivity.portAt F r hit
      exact ⟨(repairingMatching T F).edge p,
        congrArg (F.switchConfiguration T).arc (ReconstructionConnectivity.global_portAt F r hit)⟩
  · rintro ⟨e,rfl⟩
    obtain ⟨p,rfl⟩ := (repairingMatching T F).edge_has_representative e
    exact p.cell.property

theorem exchangedArc_reconstruction (termination : SegmentExtraction.Terminates T F)
    (e : (repairingMatching T F).Edge) :
    (F.switchConfiguration T).arcCurve (exchangedArc T F e) =
      ((reconstructionBijection T F termination).toFun (exchangedClass T F termination e)).val := by
  induction e using Quotient.inductionOn with
  | h p => rfl

/-- Every actual new arc at F has an R-edge, hence exactly one reconstructed class. -/
theorem exchanged_arc_unique_component (termination : SegmentExtraction.Terminates T F)
    (a : (F.switchConfiguration T).Arc) (hit : F.Contains ((F.switchConfiguration T).arcCell a)) :
    ∃ C : (graph T F termination).Component,
      (F.switchConfiguration T).CurveArcs ((reconstructionBijection T F termination).toFun C).val a ∧
      ∀ D, (F.switchConfiguration T).CurveArcs ((reconstructionBijection T F termination).toFun D).val a → D = C := by
  induction a using Quotient.inductionOn with
  | h r =>
    let p := ReconstructionConnectivity.portAt F r hit
    have hg : F.global p = r := ReconstructionConnectivity.global_portAt F r hit
    refine ⟨(graph T F termination).component p,?_,?_⟩
    · change (F.switchConfiguration T).curveComponent r =
        ((reconstructionBijection T F termination).toFun ((graph T F termination).component p)).val
      rw [reconstruction_port]; exact congrArg (F.switchConfiguration T).curveComponent hg.symm
    · intro D hd
      apply reconstruction_injective T F termination
      apply Subtype.ext
      exact hd.symm.trans (by
        change (F.switchConfiguration T).curveComponent r = _
        rw [reconstruction_port]; exact congrArg (F.switchConfiguration T).curveComponent hg.symm)
end ExchangedArcGeometry
end TurmiteLean
