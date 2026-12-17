import TurmiteLean.BoundingBoxReconstruction
import TurmiteLean.UnaffectedComponents

namespace TurmiteLean
namespace SequentialRepairing
open SegmentExtraction Reconstruction ReconstructionConnectivity

/-- Old segment extraction depends only on the tiling outside the full exchanged set. -/
def AgreeOutside (T U : Configuration) (F : ExchangedCells) : Prop :=
  ∀ c, ¬ F.Contains c → U c = T c

theorem matching_ext {P : Type u} {M N : PerfectMatching P} (h : ∀ p, M.mate p = N.mate p) : M = N := by
  cases M; cases N; have := funext h; simp_all

theorem firstReturn_transport (T U : Configuration) (F : ExchangedCells) (agree : AgreeOutside T U F)
    {p q : F.Port} {n : Nat} (h : FirstReturn T F p q n) : FirstReturn U F p q n := by
  have same (k : Nat) (hk : k ≤ n) : trajectory U (F.global p) k = trajectory T (F.global p) k := by
    induction k with
    | zero => rfl
    | succ k ih =>
      rw [trajectory_succ,trajectory_succ,ih (by omega)]
      have hc := agree _ (h.2 k (by omega))
      simp only [Configuration.internal,hc]
  exact ⟨(same n (Nat.le_refl n)).trans h.1,fun k hk => by rw [same k (by omega)]; exact h.2 k hk⟩

theorem termination_transport (T U : Configuration) (F : ExchangedCells) (agree : AgreeOutside T U F)
    (termination : Terminates T F) : Terminates U F := by
  intro p
  obtain ⟨q,n,h⟩ := firstReturn_exists T F termination p
  have hu := firstReturn_transport T U F agree h
  exact ⟨n,hu.1 ▸ q.cell.property⟩

theorem segment_matching_transport (T U : Configuration) (F : ExchangedCells) (agree : AgreeOutside T U F)
    (hT : Terminates T F) (hU : Terminates U F) : matching U F hU = matching T F hT := by
  apply matching_ext
  intro p
  obtain ⟨n,hn⟩ := endpoint_segment T F hT p
  exact (segment_endpoint_iff U F hU p _).mp ⟨n,firstReturn_transport T U F agree hn⟩

/-- Current tile pairing at F, with old pairings retained at not-yet-switched cells. -/
def localMate (U : Configuration) (F : ExchangedCells) (p : F.Port) : F.Port :=
  ⟨p.cell,(U p.cell.val).mate p.side⟩
def localMatching (U : Configuration) (F : ExchangedCells) : PerfectMatching F.Port where
  mate := localMate U F
  involutive p := by cases p; simp only [localMate,Tile.mate_involutive]; rfl
  fixedPointFree p := by intro h; exact (U p.cell.val).mate_ne p.side (congrArg HalfEdge.side h)

noncomputable def fixedSkeleton (T : Configuration) (F : ExchangedCells) (termination : Terminates T F)
    (U : Configuration) : AlternatingGraph F.Port := ⟨matching T F termination,localMatching U F⟩

theorem unswitch_agrees (T U : Configuration) (F : ExchangedCells) (agree : AgreeOutside T U F) :
    AgreeOutside T (F.switchConfiguration U) F := by
  intro c hc; rw [F.unchanged_off_set]; exact agree c hc; exact hc

theorem unswitch_matching (U : Configuration) (F : ExchangedCells) :
    GeometricSkeleton.repairingMatching (F.switchConfiguration U) F = localMatching U F := by
  apply matching_ext
  intro p
  simp [GeometricSkeleton.repairingMatching,GeometricSkeleton.repairingMate,localMatching,localMate,
    F.switched_on_set U p.cell.val p.cell.property]
  rfl

theorem fixedSkeleton_unswitch (T U : Configuration) (F : ExchangedCells) (h : Terminates T F)
    (agree : AgreeOutside T U F) :
    fixedSkeleton T F h U = GeometricSkeleton.graph (F.switchConfiguration U) F
      (termination_transport T (F.switchConfiguration U) F (unswitch_agrees T U F agree) h) := by
  unfold fixedSkeleton GeometricSkeleton.graph
  rw [segment_matching_transport T (F.switchConfiguration U) F (unswitch_agrees T U F agree),unswitch_matching]

/-- Verified fixed-F intermediate bridge, derived from B2 by unswitching the current tiling. -/
noncomputable def intermediateBijection (T U : Configuration) (F : ExchangedCells) (h : Terminates T F)
    (agree : AgreeOutside T U F) : Bijection (fixedSkeleton T F h U).Component (F.AffectedComponents U) := by
  have e := reconstructionBijection (F.switchConfiguration U) F
    (termination_transport T (F.switchConfiguration U) F (unswitch_agrees T U F agree) h)
  rw [← fixedSkeleton_unswitch T U F h agree,F.switchConfiguration_involutive] at e
  exact e

theorem intermediate_port_connectivity (T U : Configuration) (F : ExchangedCells) (h : Terminates T F)
    (agree : AgreeOutside T U F) (p q : F.Port) :
    (fixedSkeleton T F h U).Connected p q ↔ U.CurveConnected (F.global p) (F.global q) := by
  have e := skeleton_connected_iff_new_curve_connected (F.switchConfiguration U) F
    (termination_transport T (F.switchConfiguration U) F (unswitch_agrees T U F agree) h) p q
  rw [← fixedSkeleton_unswitch T U F h agree,F.switchConfiguration_involutive] at e
  exact e

theorem affected_finite (U : Configuration) (F : ExchangedCells) : FinitePorts (F.AffectedComponents U) := by
  obtain ⟨ps,covers⟩ := F.finite_ports
  refine ⟨ps.map (fun p => (⟨U.curveComponent (F.global p),p,rfl⟩ : F.AffectedComponents U)),?_⟩
  intro c; obtain ⟨p,hp⟩ := c.property
  exact List.mem_map.mpr ⟨p,covers p,Subtype.ext hp⟩

/-- C1 applied through the verified unswitch reduction gives finite intermediate support. -/
theorem intermediate_support_finite (T U : Configuration) (F : ExchangedCells) (h : Terminates T F)
    (agree : AgreeOutside T U F) (c : F.AffectedComponents U) :
    BoundingBox.FiniteSupport (U.CurveSupport c.val) := by
  have all := GeometricSupport.every_affected_support_finite (F.switchConfiguration U) F
    (termination_transport T (F.switchConfiguration U) F (unswitch_agrees T U F agree) h)
  rw [F.switchConfiguration_involutive] at all
  exact all c

/-- A distinct order of exactly F; enumeration order is representation, not geometry. -/
structure Order (F : ExchangedCells) where
  cells : List Cell
  nodup : cells.Nodup
  covers : ∀ c, c ∈ cells ↔ F.Contains c

def canonicalOrder (F : ExchangedCells) : Order F := ⟨F.cells,F.nodup,fun _ => Iff.rfl⟩

def partialConfiguration (T : Configuration) (cells : List Cell) : Configuration :=
  fun c => if c ∈ cells then (T c).switch else T c

def stage (T : Configuration) {F : ExchangedCells} (order : Order F) (k : Nat) : Configuration :=
  partialConfiguration T (order.cells.take k)

def singleton (c : Cell) : ExchangedCells := ⟨[c],by simp⟩
def toggle (T : Configuration) (c : Cell) : Configuration := (singleton c).switchConfiguration T

@[simp] theorem stage_zero (T : Configuration) {F : ExchangedCells} (order : Order F) : stage T order 0 = T := by
  funext c; simp [stage,partialConfiguration]
@[simp] theorem stage_final (T : Configuration) {F : ExchangedCells} (order : Order F) :
    stage T order order.cells.length = F.switchConfiguration T := by
  funext c; simp [stage,partialConfiguration,ExchangedCells.switchConfiguration,← order.covers c]

theorem stage_agrees (T : Configuration) {F : ExchangedCells} (order : Order F) (k : Nat) :
    AgreeOutside T (stage T order k) F := by
  intro c hc
  have hn : c ∉ order.cells.take k := fun h => hc ((order.covers c).mp (List.mem_of_mem_take h))
  simp [stage,partialConfiguration,hn]

/-- No earlier occurrence of the next cell, so each operation switches it exactly once. -/
theorem next_not_switched {F : ExchangedCells} (order : Order F) (i : Fin order.cells.length) :
    order.cells[i.val] ∉ order.cells.take i.val := by
  intro hc
  obtain ⟨j,hj,he⟩ := List.mem_iff_getElem.mp hc
  have hj' : j < i.val := Nat.lt_of_lt_of_le hj (List.length_take_le _ _)
  have he' : order.cells[j] = order.cells[i.val] := by simpa using he
  have hij := order.nodup.eq_of_getElem_eq (by omega) i.isLt he'
  omega

theorem stage_step (T : Configuration) {F : ExchangedCells} (order : Order F) (i : Fin order.cells.length) :
    stage T order (i.val+1) = toggle (stage T order i.val) order.cells[i.val] := by
  funext c
  have ht := List.take_succ_eq_append_getElem i.isLt
  rw [stage,ht]
  unfold partialConfiguration toggle singleton ExchangedCells.switchConfiguration ExchangedCells.Contains
  simp only [List.mem_append,List.mem_singleton]
  by_cases he : c = order.cells[i.val]
  · subst c
    simp [stage,partialConfiguration,next_not_switched order i]
  · simp [stage,partialConfiguration,he]

theorem stage_next_in_F {F : ExchangedCells} (order : Order F) (i : Fin order.cells.length) :
    F.Contains order.cells[i.val] := (order.covers _).mp (List.getElem_mem i.isLt)

theorem each_cell_once {F : ExchangedCells} (order : Order F) (x : Cell) (hit : F.Contains x) :
    ∃ i : Fin order.cells.length, order.cells[i.val] = x ∧
      ∀ j : Fin order.cells.length, order.cells[j.val] = x → j = i := by
  obtain ⟨k,hk,he⟩ := List.mem_iff_getElem.mp ((order.covers x).mpr hit)
  refine ⟨⟨k,hk⟩,he,?_⟩
  intro j hj; apply Fin.ext
  exact order.nodup.eq_of_getElem_eq j.isLt hk (hj.trans he.symm)

theorem initial_local_matching (T : Configuration) {F : ExchangedCells} (order : Order F) :
    localMatching (stage T order 0) F = localMatching T F := by rw [stage_zero]

noncomputable def stageSkeleton (T : Configuration) (F : ExchangedCells) (h : Terminates T F)
    (order : Order F) (k : Nat) := fixedSkeleton T F h (stage T order k)

noncomputable def stageBijection (T : Configuration) (F : ExchangedCells) (h : Terminates T F)
    (order : Order F) (k : Nat) :
    Bijection (stageSkeleton T F h order k).Component (F.AffectedComponents (stage T order k)) :=
  intermediateBijection T (stage T order k) F h (stage_agrees T order k)

theorem final_local_matching (T : Configuration) (F : ExchangedCells) :
    localMatching (F.switchConfiguration T) F = GeometricSkeleton.repairingMatching T F := by
  apply matching_ext
  intro p; simp [localMatching,localMate,GeometricSkeleton.repairingMatching,GeometricSkeleton.repairingMate,
    F.switched_on_set T p.cell.val p.cell.property]
  rfl
end SequentialRepairing
end TurmiteLean
