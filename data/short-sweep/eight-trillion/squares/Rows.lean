import Finite
/-! Split the finite boundary check into short independent kernel reductions. -/
namespace StripMotion.Band
open StripGeometry

variable (b : Band) (s t : Packed)

def rowOK (j : Nat) :=
  ((List.range b.frame.width).map (fun (i : Nat) => (b.frame.west+i,b.frame.south+j))).all
    fun z => !b.keep z || (b.destinations z).all (b.test s t z)

def rowTest (l r : Nat) := (List.range (r-l)).all fun i => b.rowOK s t (l+i)
def Rows (l r : Nat) : Prop := ∀ j,l≤j → j<r → b.rowOK s t j=true

theorem verifyRows (l r : Nat) (ok : b.rowTest s t l r=true) :
    b.Rows s t l r := by
  intro j lo hi
  have h:=List.all_eq_true.mp ok (j-l) (List.mem_range.mpr (by omega))
  simpa [Nat.add_sub_of_le lo] using h

theorem Rows.append {b : Band} {s t : Packed} {l m r : Nat}
    (h : b.Rows s t l m) (g : b.Rows s t m r) : b.Rows s t l r := by
  intro j lo hi
  by_cases hm : j<m
  · exact h j lo hm
  · exact g j (by omega) hi

theorem allRows (h : b.Rows s t 0 b.frame.height) : b.closes s t=true := by
  apply List.all_eq_true.mpr
  intro z hz
  obtain ⟨j,hj,member⟩:=List.mem_flatMap.mp hz
  exact List.all_eq_true.mp (h j (by omega) (List.mem_range.mp hj)) z member
end StripMotion.Band
