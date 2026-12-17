import TurmiteLean.GeometricSupport

namespace TurmiteLean
namespace BoundingBoxReconstruction
open BoundingBox SegmentExtraction GeometricSupport Reconstruction
variable (T : Configuration) (F : ExchangedCells) (termination : Terminates T F)

noncomputable def curveBox (c : F.AffectedComponents (F.switchConfiguration T)) : OptionalBox :=
  supportBox ((F.switchConfiguration T).CurveSupport c.val) (every_affected_support_finite T F termination c)

theorem curveBox_exact (c : F.AffectedComponents (F.switchConfiguration T)) :
    Exact ((F.switchConfiguration T).CurveSupport c.val) (curveBox T F termination c) := supportBox_exact _ _

noncomputable def segmentContribution (C : (GeometricSkeleton.graph T F termination).Component)
    (p : F.Port) : OptionalBox := by
  classical
  exact if (GeometricSkeleton.graph T F termination).component p = C then
    SegmentGeometry.box T F termination (geometricSegment T F p) else empty

noncomputable def exchangedContribution (C : (GeometricSkeleton.graph T F termination).Component)
    (p : F.Port) : OptionalBox := by
  classical
  exact if (GeometricSkeleton.graph T F termination).component p = C then point p.cell.val else empty

/-- Finite hull of actual segment boxes and the particular exchanged-arc cells of C.
Each endpoint list repeats its undirected edges; idempotence removes those repetitions. -/
noncomputable def reconstructedBox (C : (GeometricSkeleton.graph T F termination).Component)
    (ports : List F.Port) : OptionalBox :=
  hull (unionList (ports.map (segmentContribution T F termination C)))
    (unionList (ports.map (exchangedContribution T F termination C)))

theorem exact_restrict {P : Cell → Prop} {b : OptionalBox} (h : Exact P b) (hit : Prop) [Decidable hit] :
    Exact (fun c => hit ∧ P c) (if hit then b else empty) := by
  classical
  by_cases hh : hit
  · simpa [hh] using h
  · simpa [hh] using exact_empty

theorem exact_point (x : Cell) : Exact (fun c => x = c) (point x) := by
  simpa [ofCells,unionList,hull_empty_right,eq_comm] using ofCells_exact [x]

theorem reconstructedBox_exact (C : (GeometricSkeleton.graph T F termination).Component)
    (ports : List F.Port) (covers : ∀ p, p ∈ ports) :
    Exact ((F.switchConfiguration T).CurveSupport ((reconstructionBijection T F termination).toFun C).val)
      (reconstructedBox T F termination C ports) := by
  classical
  have hs := exact_family ports
    (fun p c => (GeometricSkeleton.graph T F termination).component p = C ∧
      SegmentGeometry.Support T F (geometricSegment T F p) c)
    (segmentContribution T F termination C)
    (fun p _ => exact_restrict (SegmentGeometry.box_exact T F termination _) _)
  have hx := exact_family ports
    (fun p c => (GeometricSkeleton.graph T F termination).component p = C ∧ p.cell.val = c)
    (exchangedContribution T F termination C) (fun p _ => exact_restrict (exact_point _) _)
  have he : ((F.switchConfiguration T).CurveSupport ((reconstructionBijection T F termination).toFun C).val) =
      (fun c => (∃ p, p ∈ ports ∧ (GeometricSkeleton.graph T F termination).component p = C ∧
        SegmentGeometry.Support T F (geometricSegment T F p) c) ∨
        ∃ p, p ∈ ports ∧ (GeometricSkeleton.graph T F termination).component p = C ∧ p.cell.val = c) := by
    funext c; apply propext
    rw [support_ports]
    constructor
    · rintro ⟨p,hp,hc | hc⟩
      · exact Or.inl ⟨p,covers p,hp,hc⟩
      · exact Or.inr ⟨p,covers p,hp,hc⟩
    · rintro (⟨p,_,hp,hc⟩ | ⟨p,_,hp,hc⟩)
      · exact ⟨p,hp,Or.inl hc⟩
      · exact ⟨p,hp,Or.inr hc⟩
  rw [he]
  exact exact_hull hs hx

/-- S1′: equality of the independently defined actual curve box and all contributions.
Only T, finite F and termination are mathematical inputs. Any exhaustive endpoint list works. -/
theorem bounding_box_reconstruction_on (C : (GeometricSkeleton.graph T F termination).Component)
    (ports : List F.Port) (covers : ∀ p, p ∈ ports) :
    curveBox T F termination ((reconstructionBijection T F termination).toFun C) =
      reconstructedBox T F termination C ports :=
  exact_unique (curveBox_exact T F termination _) (reconstructedBox_exact T F termination C ports covers)

/-- A finite endpoint enumeration supplied by the already proved port finiteness. -/
noncomputable def ports : List F.Port := Classical.choose F.finite_ports

theorem ports_cover (p : F.Port) : p ∈ ports F := Classical.choose_spec F.finite_ports p

noncomputable def segmentEdges : List (matching T F termination).Edge :=
  Classical.choose ((matching T F termination).finite_edges F.finite_ports)

noncomputable def repairingEdges : List (GeometricSkeleton.repairingMatching T F).Edge :=
  Classical.choose ((GeometricSkeleton.repairingMatching T F).finite_edges F.finite_ports)

theorem segmentEdges_cover (e : (matching T F termination).Edge) : e ∈ segmentEdges T F termination :=
  Classical.choose_spec ((matching T F termination).finite_edges F.finite_ports) e

theorem repairingEdges_cover (e : (GeometricSkeleton.repairingMatching T F).Edge) : e ∈ repairingEdges T F :=
  Classical.choose_spec ((GeometricSkeleton.repairingMatching T F).finite_edges F.finite_ports) e

noncomputable def segmentEdgeContribution (C : (GeometricSkeleton.graph T F termination).Component)
    (e : (matching T F termination).Edge) : OptionalBox := by
  classical
  let s := (segmentEdgeBijection T F termination).toFun e
  exact if SegmentIn T F termination C s then SegmentGeometry.box T F termination s else empty

noncomputable def repairingEdgeContribution (C : (GeometricSkeleton.graph T F termination).Component)
    (e : (GeometricSkeleton.repairingMatching T F).Edge) : OptionalBox := by
  classical
  exact if ExchangedArcGeometry.exchangedClass T F termination e = C then
    point ((F.switchConfiguration T).arcCell (ExchangedArcGeometry.exchangedArc T F e)) else empty

/-- Exact finite hull over S-edges (actual geometric segments) and R-edges (actual new arcs). -/
noncomputable def skeletonBox (C : (GeometricSkeleton.graph T F termination).Component) : OptionalBox :=
  hull (unionList ((segmentEdges T F termination).map (segmentEdgeContribution T F termination C)))
    (unionList ((repairingEdges T F).map (repairingEdgeContribution T F termination C)))

theorem skeletonBox_exact (C : (GeometricSkeleton.graph T F termination).Component) :
    Exact ((F.switchConfiguration T).CurveSupport ((reconstructionBijection T F termination).toFun C).val)
      (skeletonBox T F termination C) := by
  classical
  have hs := exact_family (segmentEdges T F termination)
    (fun e c => SegmentIn T F termination C ((segmentEdgeBijection T F termination).toFun e) ∧
      SegmentGeometry.Support T F ((segmentEdgeBijection T F termination).toFun e) c)
    (segmentEdgeContribution T F termination C)
    (fun e _ => exact_restrict (SegmentGeometry.box_exact T F termination _) _)
  have hr := exact_family (repairingEdges T F)
    (fun e c => ExchangedArcGeometry.exchangedClass T F termination e = C ∧
      (F.switchConfiguration T).arcCell (ExchangedArcGeometry.exchangedArc T F e) = c)
    (repairingEdgeContribution T F termination C) (fun e _ => exact_restrict (exact_point _) _)
  have he : ((F.switchConfiguration T).CurveSupport ((reconstructionBijection T F termination).toFun C).val) =
      (fun c => (∃ e, e ∈ segmentEdges T F termination ∧
        SegmentIn T F termination C ((segmentEdgeBijection T F termination).toFun e) ∧
        SegmentGeometry.Support T F ((segmentEdgeBijection T F termination).toFun e) c) ∨
        ∃ e, e ∈ repairingEdges T F ∧ ExchangedArcGeometry.exchangedClass T F termination e = C ∧
          (F.switchConfiguration T).arcCell (ExchangedArcGeometry.exchangedArc T F e) = c) := by
    funext c; apply propext
    rw [support_decomposition]
    constructor
    · rintro (⟨s,hs,hc⟩ | ⟨e,he,hc⟩)
      · refine Or.inl ⟨(segmentEdgeBijection T F termination).invFun s,segmentEdges_cover T F termination _,?_⟩
        simpa only [(segmentEdgeBijection T F termination).right_inv] using And.intro hs hc
      · exact Or.inr ⟨e,repairingEdges_cover T F e,he,hc⟩
    · rintro (⟨e,_,hs,hc⟩ | ⟨e,_,he,hc⟩)
      · exact Or.inl ⟨(segmentEdgeBijection T F termination).toFun e,hs,hc⟩
      · exact Or.inr ⟨e,he,hc⟩
  rw [he]
  exact exact_hull hs hr

/-- The principal exact reconstruction theorem has no enumeration or finiteness input beyond F. -/
theorem bounding_box_reconstruction (C : (GeometricSkeleton.graph T F termination).Component) :
    curveBox T F termination ((reconstructionBijection T F termination).toFun C) =
      skeletonBox T F termination C :=
  exact_unique (curveBox_exact T F termination _) (skeletonBox_exact T F termination C)

theorem edge_port_boxes (C : (GeometricSkeleton.graph T F termination).Component)
    (ps : List F.Port) (covers : ∀ p, p ∈ ps) :
    skeletonBox T F termination C = reconstructedBox T F termination C ps :=
  (bounding_box_reconstruction T F termination C).symm.trans
    (bounding_box_reconstruction_on T F termination C ps covers)

theorem component_extrema_reconstruction (C : (GeometricSkeleton.graph T F termination).Component) :
    extrema (curveBox T F termination ((reconstructionBijection T F termination).toFun C)) =
      extrema (skeletonBox T F termination C) := by
  rw [bounding_box_reconstruction T F termination C]

theorem extrema_reconstruction (C : (GeometricSkeleton.graph T F termination).Component)
    (ports : List F.Port) (covers : ∀ p, p ∈ ports) :
    extrema (curveBox T F termination ((reconstructionBijection T F termination).toFun C)) =
      extrema (reconstructedBox T F termination C ports) := by
  rw [bounding_box_reconstruction_on T F termination C ports covers]

theorem enumeration_independent (C : (GeometricSkeleton.graph T F termination).Component)
    (as bs : List F.Port) (ha : ∀ p, p ∈ as) (hb : ∀ p, p ∈ bs) :
    reconstructedBox T F termination C as = reconstructedBox T F termination C bs :=
  (bounding_box_reconstruction_on T F termination C as ha).symm.trans
    (bounding_box_reconstruction_on T F termination C bs hb)

/-- Reordering the actual exchanged-cell list changes no switched tile. -/
theorem switch_enumeration_independent (H : ExchangedCells) (same : ∀ c, F.Contains c ↔ H.Contains c) :
    F.switchConfiguration T = H.switchConfiguration T := by
  funext c
  unfold ExchangedCells.switchConfiguration
  by_cases hc : F.Contains c
  · simp [hc,(same c).mp hc]
  · have hh : ¬ H.Contains c := fun h => hc ((same c).mpr h)
    simp [hc,hh]

/-- Termination itself is invariant under re-enumerating the exchanged set. -/
theorem termination_enumeration (H : ExchangedCells) (same : ∀ c, F.Contains c ↔ H.Contains c) :
    Terminates T F ↔ Terminates T H := by
  constructor
  · intro h q
    let p : F.Port := ⟨⟨q.cell.val,(same q.cell.val).mpr q.cell.property⟩,q.side⟩
    obtain ⟨n,hn⟩ := h p
    exact ⟨n,(same _).mp hn⟩
  · intro h p
    let q : H.Port := ⟨⟨p.cell.val,(same p.cell.val).mp p.cell.property⟩,p.side⟩
    obtain ⟨n,hn⟩ := h q
    exact ⟨n,(same _).mpr hn⟩

/-- Therefore exact boxes at the same geometric half-edge are invariant under re-enumerating F.
The inputs are independently proved exact boxes; uniqueness is applied to actual curve support. -/
theorem exchanged_enumeration_boxes (H : ExchangedCells) (same : ∀ c, F.Contains c ↔ H.Contains c)
    (r : LatticeHalfEdge) (a b : OptionalBox)
    (ha : Exact ((F.switchConfiguration T).CurveSupport ((F.switchConfiguration T).curveComponent r)) a)
    (hb : Exact ((H.switchConfiguration T).CurveSupport ((H.switchConfiguration T).curveComponent r)) b) : a = b := by
  have ht := switch_enumeration_independent T F H same
  rw [← ht] at hb
  exact exact_unique ha hb
/-- In particular, the constructed affected curve boxes themselves are invariant under
an extensionally equal enumeration of exchanged cells, at any common half-edge. -/
theorem curveBox_exchange_enumeration (H : ExchangedCells)
    (same : ∀ c, F.Contains c ↔ H.Contains c) (hH : Terminates T H)
    (p : F.Port) (q : H.Port) (sameHalfEdge : F.global p = H.global q) :
    curveBox T F termination (newComponent T F p) = curveBox T H hH (newComponent T H q) := by
  apply exchanged_enumeration_boxes T F H same (F.global p)
  · exact curveBox_exact T F termination (newComponent T F p)
  · rw [sameHalfEdge]; exact curveBox_exact T H hH (newComponent T H q)

end BoundingBoxReconstruction
end TurmiteLean
