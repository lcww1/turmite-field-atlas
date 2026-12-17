import TurmiteLean.ReconstructionConnectivity

namespace TurmiteLean
namespace ExchangedCells
/-- Uses the B1 predicate; no new definition of geometric components. -/
def UnaffectedComponents (F : ExchangedCells) (T : Configuration) :=
  {c : T.CurveComponent // F.Unaffected T c}
end ExchangedCells

namespace Reconstruction
open ReconstructionConnectivity
variable (T : Configuration) (F : ExchangedCells)

theorem unaffected_iff_avoids (p : LatticeHalfEdge) :
    F.Unaffected T (T.curveComponent p) ↔
      ∀ r, T.CurveConnected p r → ¬ F.Contains r.cell := by
  constructor
  · intro unaffected r connected hit
    apply unaffected
    refine ⟨portAt F r hit,?_⟩
    rw [global_portAt]
    exact Quotient.sound (s := T.curveGraph.componentSetoid) (T.curveGraph.connected_symm connected)
  · intro avoids
    rintro ⟨p',he⟩
    exact avoids (F.global p') (Quotient.exact he.symm) p'.cell.property

theorem unaffected_old_path_new (p : LatticeHalfEdge)
    (unaffected : F.Unaffected T (T.curveComponent p)) {r : LatticeHalfEdge}
    (h : T.CurveConnected p r) : (F.switchConfiguration T).CurveConnected p r := by
  have avoids := (unaffected_iff_avoids T F p).mp unaffected
  induction h with
  | refl => exact .refl _
  | segment _ ih => exact ih.segment
  | @repairing r hr ih =>
    change (F.switchConfiguration T).CurveConnected p (T.internal r)
    rw [← internal_unchanged T F r (avoids r hr)]
    exact ih.repairing

theorem unaffected_new_path_old (p : LatticeHalfEdge)
    (unaffected : F.Unaffected T (T.curveComponent p)) {r : LatticeHalfEdge}
    (h : (F.switchConfiguration T).CurveConnected p r) : T.CurveConnected p r := by
  have avoids := (unaffected_iff_avoids T F p).mp unaffected
  induction h with
  | refl => exact .refl _
  | segment _ ih => exact ih.segment
  | @repairing r _ ih =>
    change T.CurveConnected p ((F.switchConfiguration T).internal r)
    rw [internal_unchanged T F r (avoids r ih)]
    exact ih.repairing

theorem unaffected_connected_iff (p : LatticeHalfEdge)
    (unaffected : F.Unaffected T (T.curveComponent p)) (r : LatticeHalfEdge) :
    T.CurveConnected p r ↔ (F.switchConfiguration T).CurveConnected p r :=
  ⟨unaffected_old_path_new T F p unaffected,unaffected_new_path_old T F p unaffected⟩

theorem unaffected_switch (p : LatticeHalfEdge)
    (unaffected : F.Unaffected T (T.curveComponent p)) :
    F.Unaffected (F.switchConfiguration T) ((F.switchConfiguration T).curveComponent p) := by
  apply (unaffected_iff_avoids (F.switchConfiguration T) F p).mpr
  intro r hr
  exact (unaffected_iff_avoids T F p).mp unaffected r
    (unaffected_new_path_old T F p unaffected hr)

theorem unaffected_switch_iff (p : LatticeHalfEdge) :
    F.Unaffected T (T.curveComponent p) ↔
      F.Unaffected (F.switchConfiguration T) ((F.switchConfiguration T).curveComponent p) := by
  constructor
  · exact unaffected_switch T F p
  · intro h
    have hu := unaffected_switch (F.switchConfiguration T) F p h
    have he := congrArg (fun U : Configuration => F.Unaffected U (U.curveComponent p))
      (F.switchConfiguration_involutive T)
    exact he ▸ hu

theorem curve_component_has_representative (c : T.CurveComponent) :
    ∃ p : LatticeHalfEdge, T.curveComponent p = c := by
  induction c using Quotient.inductionOn with
  | h p => exact ⟨p,rfl⟩
noncomputable def curveRepresentative (c : T.CurveComponent) : LatticeHalfEdge :=
  Classical.choose (curve_component_has_representative T c)
theorem curveRepresentative_spec (c : T.CurveComponent) :
    T.curveComponent (curveRepresentative T c) = c :=
  Classical.choose_spec (curve_component_has_representative T c)

noncomputable def unaffectedForward (c : F.UnaffectedComponents T) :
    F.UnaffectedComponents (F.switchConfiguration T) :=
  ⟨(F.switchConfiguration T).curveComponent (curveRepresentative T c.val),
    unaffected_switch T F _ (by rw [curveRepresentative_spec]; exact c.property)⟩

noncomputable def unaffectedBackward (c : F.UnaffectedComponents (F.switchConfiguration T)) :
    F.UnaffectedComponents T :=
  ⟨T.curveComponent (curveRepresentative (F.switchConfiguration T) c.val),
    (unaffected_switch_iff T F _).mpr (by rw [curveRepresentative_spec]; exact c.property)⟩

theorem unaffected_forward_component (p : LatticeHalfEdge)
    (unaffected : F.Unaffected T (T.curveComponent p)) :
    (unaffectedForward T F ⟨T.curveComponent p,unaffected⟩).val =
      (F.switchConfiguration T).curveComponent p := by
  have hc : T.CurveConnected p (curveRepresentative T (T.curveComponent p)) :=
    Quotient.exact (curveRepresentative_spec T (T.curveComponent p)).symm
  exact (Quotient.sound (s := (F.switchConfiguration T).curveGraph.componentSetoid)
    (unaffected_old_path_new T F p unaffected hc)).symm

theorem unaffected_backward_component (p : LatticeHalfEdge)
    (unaffected : F.Unaffected (F.switchConfiguration T) ((F.switchConfiguration T).curveComponent p)) :
    (unaffectedBackward T F ⟨(F.switchConfiguration T).curveComponent p,unaffected⟩).val =
      T.curveComponent p := by
  have hc : (F.switchConfiguration T).CurveConnected p
      (curveRepresentative (F.switchConfiguration T) ((F.switchConfiguration T).curveComponent p)) :=
    Quotient.exact (curveRepresentative_spec (F.switchConfiguration T) _).symm
  exact (Quotient.sound (s := T.curveGraph.componentSetoid)
    (unaffected_new_path_old T F p ((unaffected_switch_iff T F p).mpr unaffected) hc)).symm

/-- Unchanged curve classes, including infinite curves; no termination hypothesis. -/
noncomputable def unaffectedBijection :
    Bijection (F.UnaffectedComponents T) (F.UnaffectedComponents (F.switchConfiguration T)) where
  toFun := unaffectedForward T F
  invFun := unaffectedBackward T F
  left_inv := by
    rintro ⟨c,hc⟩
    induction c using Quotient.inductionOn with
    | h p =>
      change unaffectedBackward T F (unaffectedForward T F ⟨T.curveComponent p,hc⟩) =
        ⟨T.curveComponent p,hc⟩
      have he : unaffectedForward T F ⟨T.curveComponent p,hc⟩ =
          ⟨(F.switchConfiguration T).curveComponent p,unaffected_switch T F p hc⟩ :=
        Subtype.ext (unaffected_forward_component T F p hc)
      rw [he]
      exact Subtype.ext (unaffected_backward_component T F p (unaffected_switch T F p hc))
  right_inv := by
    rintro ⟨c,hc⟩
    induction c using Quotient.inductionOn with
    | h p =>
      change unaffectedForward T F
        (unaffectedBackward T F ⟨(F.switchConfiguration T).curveComponent p,hc⟩) =
        ⟨(F.switchConfiguration T).curveComponent p,hc⟩
      have hu := (unaffected_switch_iff T F p).mpr hc
      have he : unaffectedBackward T F ⟨(F.switchConfiguration T).curveComponent p,hc⟩ =
          ⟨T.curveComponent p,hu⟩ := Subtype.ext (unaffected_backward_component T F p hc)
      rw [he]
      exact Subtype.ext (unaffected_forward_component T F p hu)

end Reconstruction
end TurmiteLean
