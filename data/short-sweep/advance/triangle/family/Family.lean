import PreparedBox
import Nines
import RecordLaw
/-!
This family is prepared. The nine-letter blank result is in Results.lean.
The grid is obtained from the reference point b0 by physical projection
to the indicated palette after clipping, rotation and recentering.
-/
namespace StripMotion.Triangle.Prepared
open StripGeometry
set_option maxHeartbeats 4000000

def reference := inflate b0
def paletteGrid (v : Word) := seed reference v

theorem cropped : (inflate b0).tape (142,-61)≠(inflate b19344).tape (142,-61) := by
  decide +kernel

theorem finiteGrid (v : Word) : finite v (paletteGrid v) :=
  bounded _ _ evidence v

theorem identical (v : Word) (pre : Eligible v) (j : Nat) :
    (run v.physical (paletteGrid v) j).head =
      place (run literal.physical blankWalk (clock 0+j)).head :=
  physicalPose evidence pre oldAtMostEight j

theorem shares {v : Word} (pre : Eligible v) : shadow reference v :=
  exactPath evidence pre oldAtMostEight

theorem joinClock (v : Word) (pre : Eligible v) (k : Nat) :
    (run v.physical (paletteGrid v) (clock k-clock 0)).head =
      ⟨(6*k,6*k),(0,1)⟩ := by
  rw [identical _ pre,Nat.add_sub_of_le (monotone (Nat.zero_le _)),headAt evidence.toCertificate]
  simp only [place,marked,image,rot]
  congr 1
  apply Prod.ext <;> simp only <;> omega

theorem far (v : Word) (pre : Eligible v) (m : Nat) :
    ∃ j, (m:Int)<(run v.physical (paletteGrid v) j).head.loc.1 := by
  refine ⟨clock (m+1)-clock 0,?_⟩
  rw [joinClock _ pre];simp only;omega

theorem noPeriod (v : Word) (pre : Eligible v) (p N : Nat) (hp : 0<p) (d : Cell) :
    ¬∀ j, N≤j → journey reference v (j+p)=add (journey reference v j) d :=
  periodImpossible evidence (shares pre) p N hp d

theorem areaExists (v : Word) (j : Nat) : ∃ a, HasSize (Cover reference v j) a :=
  counts reference v j

theorem threeTwentieths (v : Word) (pre : Eligible v) : Rate reference v :=
  rate evidence (shares pre)

theorem sideLengths (v : Word) (pre : Eligible v) (k : Nat) (large : 4≤k) :
    Dimensions reference v (clock k-clock 0) (451+12*k) (97+6*k) :=
  joinDimensions evidence (shares pre) cropped large

theorem rectangleAt (v : Word) (pre : Eligible v) (n j : Nat) (large : 4≤n)
    (lo : clock n ≤ clock 0 + j) (hi : clock 0 + j < clock (n+1)) :
    let a:=rectangle n (clock 0+j)
    Bounds reference v j (-(a.high+6*n)-239) (-(a.low-6*n)-239) (-96) (a.right+6*n-238) := by
  have q:=rectangleLaw n _ large lo hi
  have t:=trim evidence (shares pre) cropped (Nat.le_trans (monotone large) lo) q
  rw [Nat.add_sub_cancel_left] at t
  exact t

theorem boxExists (v : Word) (pre : Eligible v) (j : Nat) (late : 80256≤j) :
    ∃ a b, Dimensions reference v j a b := by
  obtain ⟨k,lo,hi⟩:=clock_index (Nat.le_add_right (clock 0) j)
  have large : 4≤k := by
    by_cases h : 4≤k
    · exact h
    have:=monotone (show k+1≤4 by omega)
    have e : clock 4=clock 0+80256 := by decide
    omega
  exact ⟨_,_,_,_,_,_,rectangleAt v pre k j large lo hi,rfl,rfl⟩

theorem halfFill (v : Word) (pre : Eligible v) : Density reference v :=
  density evidence (shares pre) cropped

/-- Every integer point in this inner triangle belongs to the new history,
regardless of the initial painted support. -/
theorem solid (v : Word) (pre : Eligible v) (n j : Nat) (lo : clock n≤clock 0+j)
    (x y : Int) (base : 14≤y) (front : y≤6*n-1) (left : -y-451≤x) (right : x≤y+1) :
    Cover reference v j (x,y) := by
  have q:=innerTriangle evidence lo (y+238) (-x-239)
    (by omega) (by omega) (by omega) (by omega)
  have r:=movePast evidence (shares pre) q (by simp only;omega)
  rw [Nat.add_sub_cancel_left,show image (y+238,-x-239)=(x,y) by
    apply Prod.ext <;> simp only [image] <;> omega] at r
  exact r

end StripMotion.Triangle.Prepared
#print axioms StripMotion.Triangle.Prepared.finiteGrid
#print axioms StripMotion.Triangle.Prepared.identical
#print axioms StripMotion.Triangle.Prepared.joinClock
#print axioms StripMotion.Triangle.Prepared.far
#print axioms StripMotion.Triangle.Prepared.noPeriod
#print axioms StripMotion.Triangle.Prepared.areaExists
#print axioms StripMotion.Triangle.Prepared.threeTwentieths
#print axioms StripMotion.Triangle.Prepared.sideLengths
#print axioms StripMotion.Triangle.Prepared.rectangleAt
#print axioms StripMotion.Triangle.Prepared.boxExists
#print axioms StripMotion.Triangle.Prepared.halfFill
#print axioms StripMotion.Triangle.Prepared.solid
