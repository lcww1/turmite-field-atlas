import TurmiteLean.BoundingBox
import TurmiteLean.GeometricSkeleton

namespace TurmiteLean
namespace SegmentGeometry
open SegmentExtraction BoundingBox
variable (T : Configuration) (F : ExchangedCells)

/-- Only unchanged internal arcs contribute cells; boundary endpoints at F do not. -/
def Support (s : GeometricSegment T F) (c : Cell) : Prop :=
  ∃ r : LatticeHalfEdge, r.cell = c ∧ ¬ F.Contains r.cell ∧ survivingComponent T F r = s.val

/-- The actual first-return trace enumerates exactly the internal arc-supporting cells. -/
theorem support_trace {p q : F.Port} {n : Nat} (h : FirstReturn T F p q n) (c : Cell) :
    Support T F (geometricSegment T F p) c ↔
      ∃ j, j < n ∧ (trajectory T (F.global p) j).cell = c := by
  constructor
  · rintro ⟨r,hc,hout,hr⟩
    have conn : SurvivingConnected T F (F.global p) r := Quotient.exact hr.symm
    rcases (firstReturn_trace_iff T F h r).mp conn with he | he | ⟨j,hj,he | he⟩
    · exact False.elim (hout (he ▸ p.cell.property))
    · exact False.elim (hout (he ▸ q.cell.property))
    · exact ⟨j,hj,(congrArg HalfEdge.cell he).symm.trans hc⟩
    · exact ⟨j,hj,(congrArg HalfEdge.cell he).symm.trans hc⟩
  · rintro ⟨j,hj,hc⟩
    exact ⟨trajectory T (F.global p) j,hc,h.2 j hj,
      (Quotient.sound (s := survivingSetoid T F)
        (firstReturn_trajectory_connected T F h j (by omega))).symm⟩

def traceCells (p : F.Port) (n : Nat) : List Cell :=
  (List.range n).map (fun j => (trajectory T (F.global p) j).cell)

theorem traceCells_exact {p q : F.Port} {n : Nat} (h : FirstReturn T F p q n) :
    ∀ c, Support T F (geometricSegment T F p) c ↔ c ∈ traceCells T F p n := by
  intro c; simp only [traceCells,List.mem_map,List.mem_range]
  exact support_trace T F h c

theorem support_finite (termination : Terminates T F) (s : GeometricSegment T F) :
    FiniteSupport (Support T F s) := by
  obtain ⟨p,hp⟩ := s.property
  have hs : geometricSegment T F p = s := Subtype.ext hp
  obtain ⟨q,n,h⟩ := firstReturn_exists T F termination p
  exact ⟨traceCells T F p n,fun c => hs ▸ traceCells_exact T F h c⟩

noncomputable def box (termination : Terminates T F) (s : GeometricSegment T F) : OptionalBox :=
  supportBox (Support T F s) (support_finite T F termination s)

theorem box_exact (termination : Terminates T F) (s : GeometricSegment T F) :
    Exact (Support T F s) (box T F termination s) := supportBox_exact _ _

theorem box_trace (termination : Terminates T F) {p q : F.Port} {n : Nat}
    (h : FirstReturn T F p q n) :
    box T F termination (geometricSegment T F p) = ofCells (traceCells T F p n) := by
  apply exact_unique (box_exact T F termination _)
  have hx := ofCells_exact (traceCells T F p n)
  exact ⟨fun c hc => hx.1 c ((traceCells_exact T F h c).mp hc),
    fun d hd => hx.2 d (fun c hc => hd c ((traceCells_exact T F h c).mpr hc))⟩

theorem empty_support {p q : F.Port} (h : FirstReturn T F p q 0) (c : Cell) :
    ¬ Support T F (geometricSegment T F p) c := by
  intro hc; obtain ⟨j,hj,_⟩ := (support_trace T F h c).mp hc; omega

theorem empty_box (termination : Terminates T F) {p q : F.Port} (h : FirstReturn T F p q 0) :
    box T F termination (geometricSegment T F p) = empty := by
  rw [box_trace T F termination h]; rfl

theorem reverse_segment {p q : F.Port} {n : Nat} (h : FirstReturn T F p q n) :
    geometricSegment T F p = geometricSegment T F q :=
  Subtype.ext (Quotient.sound (s := survivingSetoid T F) (firstReturn_connected T F h))

theorem orientation_support {p q : F.Port} {n : Nat} (h : FirstReturn T F p q n) (c : Cell) :
    Support T F (geometricSegment T F p) c ↔ Support T F (geometricSegment T F q) c := by
  rw [reverse_segment T F h]

theorem orientation_box (termination : Terminates T F) {p q : F.Port} {n : Nat}
    (h : FirstReturn T F p q n) :
    box T F termination (geometricSegment T F p) = box T F termination (geometricSegment T F q) := by
  rw [reverse_segment T F h]

theorem reversed_trace_box {p q : F.Port} {n : Nat} (h : FirstReturn T F p q n) :
    ofCells (traceCells T F p n) = ofCells (traceCells T F q n) := by
  apply exact_unique
  · exact ofCells_exact _
  · have he : (fun c => c ∈ traceCells T F p n) = (fun c => c ∈ traceCells T F q n) := by
      funext c; apply propext
      rw [← traceCells_exact T F h,← traceCells_exact T F (firstReturn_symm T F h)]
      exact orientation_support T F h c
    rw [he]; exact ofCells_exact _
end SegmentGeometry
end TurmiteLean
