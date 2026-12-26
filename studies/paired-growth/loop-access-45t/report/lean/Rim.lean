import Shield
/- Slots run clockwise from the reference incoming edge (−56, 0, N).
   This is an index, never a proposed physical starting pose. -/
namespace Rim
open West Flow Paint Axis Bands Shield

def upperSlot (j : Nat) : Pose :=
  if j < 152 then
    (-56 + (if j%4=1 ∨ j%4=2 then 1 else 0), ↑(j/2), if j%2=0 then 0 else j%4)
  else if j < 416 then
    (-56 + (↑((j-151)/2) : Int), if j%4 < 2 then 76 else 75,
       if j%4=3 then 1 else j%4)
  else if j < 420 then
    (if j=416 ∨ j=419 then 76 else 77, if j < 418 then 76 else 75, j%4)
  else
    (if j%4=1 ∨ j%4=2 then 77 else 76, 74 - (↑((j-420)/2) : Int),
       if j%2=0 then 2 else j%4)

def slot (j : Nat) := if j ≤ 570 then upperSlot j else rev (upperSlot (1140-j))
def inRect (p : Pose) := -55 ≤ p.1 ∧ p.1 ≤ 76 ∧ -76 ≤ p.2.1 ∧ p.2.1 ≤ 75
instance (p : Pose) : Decidable (inRect p) := by unfold inRect;infer_instance
def refDigit (j : Nat) := if inRect (slot j) then 1 else 0
def gateSite (p : Pose) := inRect p ∧
    ¬ ((p.1 = -55 ∨ p.1 = 76) ∧ (p.2.1 = -76 ∨ p.2.1 = 75))

def absY (y : Int) := if 0 ≤ y then y else -1-y

def Local (i : Nat) : Prop :=
  let p := slot i
  legal p ∧ ¬ inside p ∧ nextPose p (refDigit i) = slot (i+1) ∧
  (gateSite p → inside (nextPose p 5)) ∧ -56 ≤ p.1 ∧ p.1 ≤ 77 ∧
  (i < 152 → 0 ≤ p.2.1 ∧ p.2.1 ≤ 75) ∧
  (152 ≤ i → i < 722 →
    -76 ≤ p.2.1 ∧ p.2.1 ≤ 76 ∧ frontier p.1 (absY p.2.1))

instance (i : Nat) : Decidable (Local i) := by
  unfold Local legal inside box gateSite frontier
  infer_instance

def allTrue (test : Nat → Bool) (base : Nat) : Nat → Bool
  | 0 => true
  | n+1 => test (base+n) && allTrue test base n

theorem checked (test : Nat → Bool) (base n : Nat)
    (ok : allTrue test base n = true) (i : Nat) (lo : base ≤ i) (hi : i < base+n) :
    test i = true := by
  induction n with
  | zero => omega
  | succ n ih =>
    simp only [allTrue,Bool.and_eq_true] at ok
    by_cases e : i=base+n
    · exact e.symm ▸ ok.1
    · exact ih ok.2 (by omega)

def test (i : Nat) := decide (Local i)
set_option maxRecDepth 3500 in
set_option maxHeartbeats 10000000 in
theorem table : allTrue test 0 1140 = true := by decide +kernel

theorem checkSlot (i : Nat) (hi : i < 1140) : Local i :=
  of_decide_eq_true (checked test 0 1140 table i (by omega) (by omega))

theorem oddSlot : slot 152 = (-56,76,0) := by decide
theorem evenSlot : slot 722 = (77,-77,2) := by decide
#print axioms table
end Rim
