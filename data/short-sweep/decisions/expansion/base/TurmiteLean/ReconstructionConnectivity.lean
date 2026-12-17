import TurmiteLean.GeometricSkeleton

namespace TurmiteLean
namespace ReconstructionConnectivity
open SegmentExtraction
variable (T : Configuration) (F : ExchangedCells)

/-- Regard a global half-edge at an exchanged cell as its labelled port. -/
def portAt (r : LatticeHalfEdge) (hit : F.Contains r.cell) : F.Port :=
  ⟨⟨r.cell,hit⟩,r.side⟩
@[simp] theorem global_portAt (r : LatticeHalfEdge) (hit : F.Contains r.cell) :
    F.global (portAt F r hit) = r := by cases r; rfl

theorem internal_unchanged (r : LatticeHalfEdge) (outside : ¬ F.Contains r.cell) :
    (F.switchConfiguration T).internal r = T.internal r := by
  simp [Configuration.internal,F.unchanged_off_set T r.cell outside]

/-- Residual paths use only the external edges and unchanged internal arcs. -/
theorem surviving_connected_new {r s : LatticeHalfEdge} (h : SurvivingConnected T F r s) :
    (F.switchConfiguration T).CurveConnected r s := by
  induction h with
  | refl => exact .refl _
  | external _ ih => exact ih.segment
  | @internal s _ outside ih =>
    rw [← internal_unchanged T F s outside]
    exact ih.repairing

theorem segment_connected_new (termination : Terminates T F) (p : F.Port) :
    (F.switchConfiguration T).CurveConnected (F.global p)
      (F.global ((matching T F termination).mate p)) :=
  surviving_connected_new T F
    ((surviving_ports_iff T F termination _ _).mpr (Or.inr rfl))

theorem repairing_connected_new (p : F.Port) :
    (F.switchConfiguration T).CurveConnected (F.global p)
      (F.global ((GeometricSkeleton.repairingMatching T F).mate p)) := by
  rw [GeometricSkeleton.repairing_is_new_arc]
  exact (AlternatingGraph.Connected.refl (G := (F.switchConfiguration T).curveGraph) _).repairing

theorem skeleton_connected_new (termination : Terminates T F) {p q : F.Port}
    (h : (GeometricSkeleton.graph T F termination).Connected p q) :
    (F.switchConfiguration T).CurveConnected (F.global p) (F.global q) := by
  induction h with
  | refl => exact .refl _
  | @segment q _ ih =>
    exact (F.switchConfiguration T).curveGraph.connected_trans ih (segment_connected_new T F termination q)
  | @repairing q _ ih =>
    exact (F.switchConfiguration T).curveGraph.connected_trans ih (repairing_connected_new T F q)

/-- Finite-path decomposition: a skeleton path followed by an actual residual tail. -/
def ResidualTail (termination : Terminates T F) (p : F.Port) (r : LatticeHalfEdge) : Prop :=
  ∃ q : F.Port, (GeometricSkeleton.graph T F termination).Connected p q ∧
    SurvivingConnected T F (F.global q) r

theorem tail_at_port (termination : Terminates T F) {p q : F.Port}
    (tail : ResidualTail T F termination p (F.global q)) :
    (GeometricSkeleton.graph T F termination).Connected p q := by
  obtain ⟨a,ha,hs⟩ := tail
  rcases (surviving_ports_iff T F termination a q).mp hs with he | he
  · exact he ▸ ha
  · rw [← he]
    exact ha.segment

/-- Induction consumes every step of an arbitrary new-tiling path. -/
theorem new_path_decomposition (termination : Terminates T F) (p : F.Port)
    {r : LatticeHalfEdge} (h : (F.switchConfiguration T).CurveConnected (F.global p) r) :
    ResidualTail T F termination p r := by
  induction h with
  | refl => exact ⟨p,.refl _,.refl _⟩
  | @segment r _ ih =>
    obtain ⟨q,hq,hs⟩ := ih
    exact ⟨q,hq,hs.external⟩
  | @repairing r _ ih =>
    by_cases hit : F.Contains r.cell
    · let q := portAt F r hit
      have hq : F.global q = r := global_portAt F r hit
      have hpq := tail_at_port T F termination (p := p) (q := q) (hq.symm ▸ ih)
      refine ⟨(GeometricSkeleton.repairingMatching T F).mate q,hpq.repairing,?_⟩
      rw [GeometricSkeleton.repairing_is_new_arc,hq]
      exact .refl _
    · obtain ⟨q,hq,hs⟩ := ih
      change ResidualTail T F termination p ((F.switchConfiguration T).internal r)
      rw [internal_unchanged T F r hit]
      exact ⟨q,hq,hs.internal hit⟩

theorem new_curve_connected_skeleton (termination : Terminates T F) {p q : F.Port}
    (h : (F.switchConfiguration T).CurveConnected (F.global p) (F.global q)) :
    (GeometricSkeleton.graph T F termination).Connected p q :=
  tail_at_port T F termination (new_path_decomposition T F termination p h)

theorem skeleton_connected_iff_new_curve_connected (termination : Terminates T F) (p q : F.Port) :
    (GeometricSkeleton.graph T F termination).Connected p q ↔
      (F.switchConfiguration T).CurveConnected (F.global p) (F.global q) :=
  ⟨skeleton_connected_new T F termination,new_curve_connected_skeleton T F termination⟩

end ReconstructionConnectivity
end TurmiteLean
