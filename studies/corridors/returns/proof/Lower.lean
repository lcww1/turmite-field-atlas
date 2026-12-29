import Wave

/- Given Wave's translation counts, exactly which parts of the lower
   two rows determine the next square? This is a colour calculation,
   separate from the physical argument that supplies the counts. -/
namespace Lower
open Wave (K writes)
abbrev Board := Int → Int → Nat
def View (g : Board) (r : Int) :=
  ∀ i j, -r ≤ i → i ≤ r → -r ≤ j → j ≤ r → g i j = K i j

structure Transition (g h : Board) (r : Int) : Prop where
  radius : 3 ≤ r
  old : View g r
  fresh : ∀ x y, 0 ≤ x → g x y = 0
  update : ∀ x y, -r ≤ x → x ≤ r+2 → -r-2 ≤ y → y ≤ r →
    h (x-1) (y+1) = g x y + writes x y

variable {g h : Board} {r : Int} (p : Transition g h r)
include p

theorem agrees {x y : Int} (a : -r ≤ x) (b : x ≤ r+2) (c : -r-2 ≤ y) (d : y ≤ r) :
    h (x-1) (y+1) = K (x-1) (y+1) ↔ g x y = K x y := by
  rw [p.update x y a b c d,←Wave.translation x y]
  omega

theorem forecast (s : Int) (lo : r-1 ≤ s) (hi : s ≤ r+1) :
    View h s ↔ ∀ x y, 1-s ≤ x → x<0 → -1-s ≤ y → y < -r → g x y = K x y := by
  have := p.radius
  constructor
  · intro v x y a b c d
    apply (agrees p (by omega) (by omega) (by omega) (by omega)).mp
    exact v _ _ (by omega) (by omega) (by omega) (by omega)
  · intro incoming i j a b c d
    have eq : g (i+1) (j-1) = K (i+1) (j-1) := by
      by_cases right : 0≤i+1
      · simp [p.fresh _ _ right, K, right]
      by_cases above : -r≤j-1
      · exact p.old _ _ (by omega) (by omega) above (by omega)
      exact incoming _ _ (by omega) (by omega) (by omega) (by omega)
    simpa using (agrees p (x:=i+1) (y:=j-1) (by omega) (by omega)
      (by omega) (by omega)).mpr eq

theorem floor : View h (r-1) := by
  apply (forecast p (r-1) (by omega) (by omega)).mpr
  intros;omega

theorem preserve :
    View h r ↔ ∀ x, 1-r≤x → x<0 → g x (-1-r) = K x (-1-r) := by
  rw [forecast p r (by omega) (by omega)]
  constructor
  · exact fun a x b c => a x _ b c (by omega) (by omega)
  · intro a x y b c d f
    rw [show y= -1-r by omega]
    exact a x b c

theorem grow :
    View h (r+1) ↔ ∀ x y, -r ≤ x → x<0 → -r-2 ≤ y → y < -r → g x y = K x y := by
  rw [forecast p (r+1) (by omega) (by omega)]
  rw [show 1-(r+1) = -r by omega,show -1-(r+1) = -r-2 by omega]

#print axioms floor
#print axioms preserve
#print axioms grow
end Lower
