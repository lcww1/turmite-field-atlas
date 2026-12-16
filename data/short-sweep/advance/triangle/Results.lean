import Fill
import Comparison
import Columns
import Entrance

/-!
Theorems about the literal nine-letter word from a blank board. No
premise about simulation, phase, prior support or future reads remains.
-/
namespace StripMotion.Triangle
open StripGeometry

set_option maxRecDepth 1500
set_option maxHeartbeats 12000000

theorem actualEntrance : Goes start b0 500195 := arrived
theorem starts : run w blankWalk (clock 0)=inflate b0 := by
  exact blank ▸ actualEntrance.eq
theorem baseline : fresh w blankWalk (clock 0)=departed 0 := by
  have g:=actualEntrance.cost
  rw [blank,show start.gain=0 by decide,Nat.add_zero] at g
  exact g

theorem corners : shiftOK (inflate b0) (inflate b19344) := by
  unfold shiftOK
  decide +kernel

theorem evidence : Evidence (inflate b0) (inflate b19344) where
  frames := corners
  approach := starts
  first := baseline
  bond := closed
  through := lap.route
  early := earlyPoints b0 (by decide +kernel)
  west := by decide +kernel
  core := allColumns b0 (by decide +kernel)
  during := lap.inside

theorem blockJoins (n : Nat) :
    (run literal.physical blankWalk (clock n)).head=marked n ∧
    Area literal (clock n)=66722+2991*n+36*(n*n) := by
  refine ⟨headAt evidence.toCertificate n,?_⟩
  rw [areaAt evidence.toCertificate]
  unfold departed
  omega

theorem growth : ThreeTwentieths literal := limit evidence.toCertificate

theorem cardinality (t : Nat) : HasSize (Territory literal t) (Area literal t) :=
  area_cardinality literal t

theorem escapes (k : Nat) : ∃ time, (k:Int)<(pathOf literal time).1 :=
  unbounded evidence.toCertificate k

theorem noTranslation (period start : Nat) (pos : 0<period) (drift : Cell) :
    ¬∀ i, start≤i → pathOf literal (i+period)=add (pathOf literal i) drift :=
  highwayImpossible evidence.toCertificate period start pos drift

theorem movingBounds {i n : Nat} (h : clock n≤i) (u : i<clock (n+1)) :
    frame n (pathOf literal i) := blockFrame evidence h u

theorem sizesAtJoins (n : Nat) (large : 4≤n) :
    BoxAt (clock n) (-43) (238+6*n) (-239-6*n) (211+6*n) :=
  exactBox evidence n large

theorem triangle {i n : Nat} (h : clock n≤i) (u : i<clock (n+1)) (x y : Int) :
    (232≤x → x≤237+6*n → -x-2≤y → y≤x-26 → Territory literal i (x,y)) ∧
    (Territory literal i (x,y) → -43≤x ∧ x≤251+6*n ∧ -291≤x+y ∧ y≤x+274) := by
  refine ⟨innerTriangle evidence h x y,?_⟩
  intro seen
  obtain ⟨left,right,down,up,_⟩:=outerTriangle evidence u seen
  exact ⟨left,right,down,up⟩

theorem filled : HalfFill := half evidence

theorem aspect {i a b : Nat} (big : clock 4≤i) (size : Size i a b) :
    b+101≤2*a ∧ 2*a≤b+125 := boundedAspect evidence big size

theorem dimensions {n : Nat} (large : 4≤n) :
    Size (clock n) (282+6*n) (451+12*n) := joinSize evidence large

end StripMotion.Triangle
#print axioms StripMotion.Triangle.evidence
#print axioms StripMotion.Triangle.blockJoins
#print axioms StripMotion.Triangle.growth
#print axioms StripMotion.Triangle.cardinality
#print axioms StripMotion.Triangle.escapes
#print axioms StripMotion.Triangle.noTranslation
#print axioms StripMotion.Triangle.movingBounds
#print axioms StripMotion.Triangle.sizesAtJoins
#print axioms StripMotion.Triangle.triangle

#print axioms StripMotion.Triangle.measured
#print axioms StripMotion.Triangle.filled
#print axioms StripMotion.Triangle.aspect
#print axioms StripMotion.Triangle.dimensions
