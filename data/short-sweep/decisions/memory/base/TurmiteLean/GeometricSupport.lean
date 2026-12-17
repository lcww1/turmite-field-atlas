import TurmiteLean.SegmentGeometry
import TurmiteLean.ExchangedArcGeometry

namespace TurmiteLean
namespace GeometricSupport
open SegmentExtraction SegmentGeometry ExchangedArcGeometry Reconstruction ReconstructionConnectivity
variable (T : Configuration) (F : ExchangedCells) (termination : Terminates T F)

/-- Membership of an actual segment via a port on its S-edge. -/
def SegmentIn (C : (GeometricSkeleton.graph T F termination).Component) (s : GeometricSegment T F) : Prop :=
  ∃ p : F.Port, (GeometricSkeleton.graph T F termination).component p = C ∧ geometricSegment T F p = s

/-- Arc identities remain distinct until after component membership is proved. -/
def SegmentArcs (s : GeometricSegment T F) (a : (F.switchConfiguration T).Arc) : Prop :=
  ∃ r : LatticeHalfEdge, ¬ F.Contains r.cell ∧ survivingComponent T F r = s.val ∧
    (F.switchConfiguration T).arc r = a

def RepairArcs (C : (GeometricSkeleton.graph T F termination).Component)
    (a : (F.switchConfiguration T).Arc) : Prop :=
  ∃ e : (GeometricSkeleton.repairingMatching T F).Edge,
    exchangedClass T F termination e = C ∧ exchangedArc T F e = a

/-- Explicit compatibility with the existing B1 edge/segment bijection. -/
theorem segmentIn_edge (C : (GeometricSkeleton.graph T F termination).Component)
    (e : (matching T F termination).Edge) :
    SegmentIn T F termination C ((segmentEdgeBijection T F termination).toFun e) ↔
      ∃ p : F.Port, (matching T F termination).edge p = e ∧
        (GeometricSkeleton.graph T F termination).component p = C := by
  obtain ⟨p,rfl⟩ := (matching T F termination).edge_has_representative e
  constructor
  · rintro ⟨q,hq,hs⟩
    exact ⟨q,(geometricSegment_eq_iff T F termination q p).mp hs,hq⟩
  · rintro ⟨q,he,hq⟩
    exact ⟨q,hq,(geometricSegment_eq_iff T F termination q p).mpr he⟩

theorem residual_new_class {q : F.Port} {r : LatticeHalfEdge}
    (hr : survivingComponent T F r = (geometricSegment T F q).val) :
    (F.switchConfiguration T).curveComponent r = (newComponent T F q).val := by
  apply Quotient.sound (s := (F.switchConfiguration T).curveGraph.componentSetoid)
  exact surviving_connected_new T F (Quotient.exact hr)

/-- Both inclusions of the arc-level identity, from actual new-tiling connectivity. -/
theorem arc_decomposition (C : (GeometricSkeleton.graph T F termination).Component)
    (a : (F.switchConfiguration T).Arc) :
    (F.switchConfiguration T).CurveArcs ((reconstructionBijection T F termination).toFun C).val a ↔
      (∃ s : GeometricSegment T F, SegmentIn T F termination C s ∧ SegmentArcs T F s a) ∨
        RepairArcs T F termination C a := by
  constructor
  · induction C using Quotient.inductionOn with
    | h p =>
      induction a using Quotient.inductionOn with
      | h r =>
        intro ha
        have hn : (F.switchConfiguration T).CurveConnected (F.global p) r := Quotient.exact ha.symm
        by_cases hit : F.Contains r.cell
        · let q := portAt F r hit
          have hg : F.global q = r := global_portAt F r hit
          have hq := new_curve_connected_skeleton T F termination (hg.symm ▸ hn)
          right
          refine ⟨(GeometricSkeleton.repairingMatching T F).edge q,?_,?_⟩
          · exact ((GeometricSkeleton.graph T F termination).component_eq_iff q p).mpr
              ((GeometricSkeleton.graph T F termination).connected_symm hq)
          · exact congrArg (F.switchConfiguration T).arc hg
        · obtain ⟨q,hq,hr⟩ := new_path_decomposition T F termination p hn
          left
          exact ⟨geometricSegment T F q,⟨q,
            ((GeometricSkeleton.graph T F termination).component_eq_iff q p).mpr
              ((GeometricSkeleton.graph T F termination).connected_symm hq),rfl⟩,
            r,hit,(Quotient.sound (s := survivingSetoid T F) hr).symm,rfl⟩
  · rintro (⟨s,⟨q,hq,hs⟩,r,hout,hr,ha⟩ | ⟨e,he,ha⟩)
    · subst s; subst a
      change (F.switchConfiguration T).curveComponent r = _
      rw [residual_new_class T F hr,← hq,reconstruction_port]
    · subst a
      change (F.switchConfiguration T).arcCurve (exchangedArc T F e) = _
      rw [exchangedArc_reconstruction T F termination e,he]

def ExchangedSupport (C : (GeometricSkeleton.graph T F termination).Component) (c : Cell) : Prop :=
  ∃ e : (GeometricSkeleton.repairingMatching T F).Edge,
    exchangedClass T F termination e = C ∧ (F.switchConfiguration T).arcCell (exchangedArc T F e) = c

/-- Cell support is projected only after the exact arc decomposition. -/
theorem support_decomposition (C : (GeometricSkeleton.graph T F termination).Component) (c : Cell) :
    (F.switchConfiguration T).CurveSupport ((reconstructionBijection T F termination).toFun C).val c ↔
      (∃ s : GeometricSegment T F, SegmentIn T F termination C s ∧ Support T F s c) ∨
        ExchangedSupport T F termination C c := by
  constructor
  · rintro ⟨a,ha,hc⟩
    rcases (arc_decomposition T F termination C a).mp ha with ⟨s,hs,r,hout,hr,he⟩ | ⟨e,he,ha⟩
    · left; exact ⟨s,hs,r,(congrArg (F.switchConfiguration T).arcCell he).trans hc,hout,hr⟩
    · right; exact ⟨e,he,ha ▸ hc⟩
  · rintro (⟨s,hs,r,hc,hout,hr⟩ | ⟨e,he,hc⟩)
    · exact ⟨(F.switchConfiguration T).arc r,
        (arc_decomposition T F termination C _).mpr (Or.inl ⟨s,hs,r,hout,hr,rfl⟩),hc⟩
    · exact ⟨exchangedArc T F e,(arc_decomposition T F termination C _).mpr (Or.inr ⟨e,he,rfl⟩),hc⟩

theorem exchangedSupport_ports (C : (GeometricSkeleton.graph T F termination).Component) (c : Cell) :
    ExchangedSupport T F termination C c ↔
      ∃ p : F.Port, (GeometricSkeleton.graph T F termination).component p = C ∧ p.cell.val = c := by
  constructor
  · rintro ⟨e,he,hc⟩
    obtain ⟨p,rfl⟩ := (GeometricSkeleton.repairingMatching T F).edge_has_representative e
    exact ⟨p,he,hc⟩
  · rintro ⟨p,hp,hc⟩; exact ⟨(GeometricSkeleton.repairingMatching T F).edge p,hp,hc⟩

/-- Endpoint enumeration may repeat an S-edge; its contribution is the same actual segment. -/
def PortSupport (C : (GeometricSkeleton.graph T F termination).Component) (p : F.Port) (c : Cell) : Prop :=
  (GeometricSkeleton.graph T F termination).component p = C ∧
    (Support T F (geometricSegment T F p) c ∨ p.cell.val = c)

theorem support_ports (C : (GeometricSkeleton.graph T F termination).Component) (c : Cell) :
    (F.switchConfiguration T).CurveSupport ((reconstructionBijection T F termination).toFun C).val c ↔
      ∃ p : F.Port, PortSupport T F termination C p c := by
  rw [support_decomposition,exchangedSupport_ports]
  constructor
  · rintro (⟨s,⟨p,hp,hs⟩,hc⟩ | ⟨p,hp,hc⟩)
    · exact ⟨p,hp,Or.inl (hs.symm ▸ hc)⟩
    · exact ⟨p,hp,Or.inr hc⟩
  · rintro ⟨p,hp,hc | hc⟩
    · exact Or.inl ⟨geometricSegment T F p,⟨p,hp,rfl⟩,hc⟩
    · exact Or.inr ⟨p,hp,hc⟩

/-- Finitely many terminated traces plus finitely many exchanged cells suffice. -/
theorem affected_support_finite (C : (GeometricSkeleton.graph T F termination).Component) :
    BoundingBox.FiniteSupport
      ((F.switchConfiguration T).CurveSupport ((reconstructionBijection T F termination).toFun C).val) := by
  classical
  obtain ⟨ps,covers⟩ := F.finite_ports
  have fin (p : F.Port) : BoundingBox.FiniteSupport (PortSupport T F termination C p) := by
    obtain ⟨cs,hcs⟩ := support_finite T F termination (geometricSegment T F p)
    refine ⟨(p.cell.val :: cs).filter (fun c => decide (PortSupport T F termination C p c)),?_⟩
    intro c
    simp only [List.mem_filter,decide_eq_true_eq]
    constructor
    · intro hc
      refine ⟨?_,hc⟩
      rcases hc.2 with hc | hc
      · exact List.mem_cons.mpr (Or.inr ((hcs c).mp hc))
      · exact List.mem_cons.mpr (Or.inl hc.symm)
    · exact fun hc => hc.2
  let cells (p : F.Port) := Classical.choose (fin p)
  refine ⟨ps.flatMap cells,?_⟩
  intro c
  rw [support_ports,List.mem_flatMap]
  constructor
  · rintro ⟨p,hp⟩; exact ⟨p,covers p,(Classical.choose_spec (fin p) c).mp hp⟩
  · rintro ⟨p,_,hc⟩; exact ⟨p,(Classical.choose_spec (fin p) c).mpr hc⟩

/-- Finiteness for every independently defined affected new component. -/
theorem every_affected_support_finite (termination : Terminates T F) (c : F.AffectedComponents (F.switchConfiguration T)) :
    BoundingBox.FiniteSupport ((F.switchConfiguration T).CurveSupport c.val) := by
  have h := affected_support_finite T F termination ((reconstructionBijection T F termination).invFun c)
  simpa [(reconstructionBijection T F termination).right_inv] using h
end GeometricSupport
end TurmiteLean
