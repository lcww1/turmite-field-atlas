import TurmiteLean.ReconstructionConnectivity

namespace TurmiteLean
namespace Reconstruction
open SegmentExtraction ReconstructionConnectivity
variable (T : Configuration) (F : ExchangedCells)

/-- Independently defined new curve component at a labelled exchanged-cell port. -/
def newComponent (p : F.Port) : F.AffectedComponents (F.switchConfiguration T) :=
  ⟨(F.switchConfiguration T).curveComponent (F.global p),p,rfl⟩

theorem affected_component_has_port
    (c : F.AffectedComponents (F.switchConfiguration T)) :
    ∃ p : F.Port, (F.switchConfiguration T).curveComponent (F.global p) = c.val :=
  c.property

theorem newComponent_eq_iff (termination : Terminates T F) (p q : F.Port) :
    newComponent T F p = newComponent T F q ↔
      (GeometricSkeleton.graph T F termination).component p =
        (GeometricSkeleton.graph T F termination).component q := by
  constructor
  · intro h
    have hn : (F.switchConfiguration T).CurveConnected (F.global p) (F.global q) :=
      Quotient.exact (congrArg Subtype.val h)
    exact ((GeometricSkeleton.graph T F termination).component_eq_iff p q).mpr
      (new_curve_connected_skeleton T F termination hn)
  · intro h
    apply Subtype.ext
    apply Quotient.sound (s := (F.switchConfiguration T).curveGraph.componentSetoid)
    exact skeleton_connected_new T F termination
      (((GeometricSkeleton.graph T F termination).component_eq_iff p q).mp h)

/-- Reconstruction of precisely the independently defined new curve classes meeting F. -/
noncomputable def reconstructionBijection (termination : Terminates T F) :
    Bijection (GeometricSkeleton.graph T F termination).Component
      (F.AffectedComponents (F.switchConfiguration T)) := by
  let forward := Quotient.lift (newComponent T F) (fun p q h =>
    (newComponent_eq_iff T F termination p q).mpr (Quotient.sound h))
  let rep (c : F.AffectedComponents (F.switchConfiguration T)) : F.Port :=
    Classical.choose (affected_component_has_port T F c)
  have repSpec (c : F.AffectedComponents (F.switchConfiguration T)) :
      newComponent T F (rep c) = c :=
    Subtype.ext (Classical.choose_spec (affected_component_has_port T F c))
  exact {
    toFun := forward
    invFun := fun c => (GeometricSkeleton.graph T F termination).component (rep c)
    left_inv := by
      intro c
      induction c using Quotient.inductionOn with
      | h p => exact (newComponent_eq_iff T F termination _ _).mp (repSpec (newComponent T F p))
    right_inv := repSpec }

theorem reconstruction_port (termination : Terminates T F) (p : F.Port) :
    (reconstructionBijection T F termination).toFun
      ((GeometricSkeleton.graph T F termination).component p) = newComponent T F p := rfl

theorem reconstruction_injective (termination : Terminates T F)
    {c d : (GeometricSkeleton.graph T F termination).Component}
    (h : (reconstructionBijection T F termination).toFun c =
      (reconstructionBijection T F termination).toFun d) : c = d := by
  have he := congrArg (reconstructionBijection T F termination).invFun h
  simpa [(reconstructionBijection T F termination).left_inv] using he

theorem reconstruction_surjective (termination : Terminates T F)
    (c : F.AffectedComponents (F.switchConfiguration T)) :
    ∃ d, (reconstructionBijection T F termination).toFun d = c :=
  ⟨(reconstructionBijection T F termination).invFun c,
    (reconstructionBijection T F termination).right_inv c⟩

noncomputable def reconstruction_of_finite (finite : AffectedOldFinite T F) :
    Bijection
      (GeometricSkeleton.graph T F (finite_affected_implies_termination T F finite)).Component
      (F.AffectedComponents (F.switchConfiguration T)) :=
  reconstructionBijection T F (finite_affected_implies_termination T F finite)

/-- A's unordered Q-orbit pairs now represent actual affected new curves. -/
noncomputable def affectedOrbitPairBijection (termination : Terminates T F) :
    Bijection (F.AffectedComponents (F.switchConfiguration T))
      (GeometricSkeleton.graph T F termination).OrbitPair :=
  (reconstructionBijection T F termination).symm.trans
    (GeometricSkeleton.skeleton_orbit_pair_bijection T F termination)

end Reconstruction
end TurmiteLean
