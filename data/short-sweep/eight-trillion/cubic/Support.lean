import Future
namespace Cubic
open StripMotion StripGeometry
set_option maxRecDepth 100000
set_option maxHeartbeats 80000000

def census := panel.cells.filter (fun z=>decide (old z))
theorem size402 : census.length=402 := by decide +kernel
def ordered (f : Cell → Nat) : Nat → List Cell → Bool
  | _,[] => true
  | i,x::l => decide (i≤f x) && ordered f (f x+1) l

theorem ordered_unique {l : List Cell} {i : Nat} {f : Cell → Nat}
    (h : ordered f i l=true) : l.Nodup ∧ ∀ x,x∈l→i≤f x := by
  induction l generalizing i with
  | nil => simp
  | cons x l ih =>
    simp only [ordered,Bool.and_eq_true,decide_eq_true_eq] at h
    obtain ⟨n,a⟩:=ih h.2
    refine ⟨List.nodup_cons.mpr ⟨fun g=>by have:=a _ g;omega,n⟩,?_⟩
    intro y hy
    rcases List.mem_cons.mp hy with e|e
    · subst y;exact h.1
    · have:=a y e
      omega

theorem unique : census.Nodup :=
  (ordered_unique (i:=0) (f:=panel.slot) (l:=census) (by decide +kernel)).1
theorem clear : rim topPose.loc=0 := by decide +kernel
theorem head_ext : outside topPose.loc := by decide +kernel

theorem listed (z : Cell) : z∈census ↔ old z := by
  simp only [census,List.mem_filter,decide_eq_true_eq,and_iff_right_iff_imp]
  intro e
  by_cases h:panel.Inside z
  · exact panel.covers h
  · have ext:=off_panel h
    simp [old,ext,rim_empty h] at e

end Cubic
