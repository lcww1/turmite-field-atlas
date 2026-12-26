import WestAccess
/- A small inverse map avoids a quadratic check of distinct cells.
   Slots 154 and 419 revisit the two already written corners. -/
namespace Digits
open West Flow Paint Axis Bands Shield Rim Passage WestGate FirstSegment Bypass WestAccess
variable {a b start : Board} {p : Pose} {l : List Pose} {s : State} {n k : Nat}

def first (j : Nat) := if j=154 then 150 else if j=419 then 415 else j
def owner (x y : Int) : Int :=
  if x= -55 ∧ y=75 then 150 else
  if y≤74 then 420+2*(74-y)+(x+y)%2 else
  if x=77 then 493-y else
  152+2*(x+56)-(x+y)%2

/-- Indices are absolute perimeter slots. The first arrival is at 152. -/
def predicted (j : Nat) : Nat :=
  if j=154 ∨ j=419 then 2 else
  if j=151 then 0 else if j<416 then (if j%4<2 then 0 else 1)
  else if j<420 then 0 else (if j%4=0 ∨ j%4=3 then 1 else 0)
def row (j : Nat) : Prop :=
    owner (slot j).1 (slot j).2.1 = ↑(first j) ∧
    frontier (slot j).1 (absY (slot j).2.1) ∧
    refDigit j + (if first j<j then 1 else 0) = predicted j
instance (j : Nat) : Decidable (row j) := by unfold row frontier;infer_instance
def assess (j : Nat) := decide (row j)
set_option maxRecDepth 3500 in
set_option maxHeartbeats 10000000 in
theorem data : allTrue assess 150 572 = true := by decide +kernel

theorem info {j : Nat} (lo : 150 ≤ j) (hi : j<722) : row j :=
  of_decide_eq_true (checked assess 150 572 data _ lo hi)

theorem earlier {i j : Nat} (lo : 150 ≤ i) (lt : i<j) (hi : j<722) :
    same (slot j) (slot i) ↔ first j=i := by
  constructor
  · intro h
    have e := (info (by omega) hi).1
    rw [h.1,h.2,(info lo (by omega)).1] at e
    unfold first at *
    split at e <;> repeat' first | omega | split at e | split
  · unfold first
    intro e
    split at e
    · have : j=154 := by assumption
      subst j;subst i;unfold same;decide
    · split at e
      · have : j=419 := by assumption
        subst j;subst i;unfold same;decide
      · omega

def clean (a : Board) := ∀ j, 150 ≤ j → j<722 → val a (slot j) = refDigit j

theorem reads (r : Reach a H) (rim : clear a) (t : along a s)
    (here : s.2=joint 37) (initial : clean s.1) :
    ∀ i<572, val (walk s i).1 (walk s i).2 = predicted (150+i) := by
  have route (i : Nat) (hi : i<572) : (walk s i).2 = slot (150+i) := by
    have loc : s.2=slot 150 := here
    exact (follow r t loc (by omega) (fun j lo h => by
      have row0 := info lo (show j<722 by omega)
      unfold F
      rw [readAt r rim _ row0.2.1]
      exact (checkSlot _ (by omega)).2.2.1)).2
  have paint (i : Nat) : ∀ j, 150+i ≤ j → j<722 →
      val (walk s i).1 (slot j) = refDigit j + (if first j<150+i then 1 else 0) := by
    induction i with
    | zero =>
      intro j lo hi
      have e : ¬first j<150 := by unfold first;split <;> (repeat' first | omega | split)
      simpa [walk,e] using initial j lo hi
    | succ i ih =>
      intro j lo hi
      have h := ih j (by omega) hi
      have r0 := route i (by omega)
      by_cases eq : same (slot j) (slot (150+i))
      · have fresh := (earlier (by omega) (by omega) hi).mp eq
        rw [walk];change val (update (walk s i).1 (walk s i).2) _ = _
        rw [r0,atCell eq,change,← atCell (b:=(walk s i).1) eq,h,fresh]
        unfold refDigit;split <;> simp
      · have diff := mt (earlier (by omega) (by omega) hi).mpr eq
        rw [walk];change val (update (walk s i).1 (walk s i).2) _ = _
        rw [r0,away _ eq,h]
        split <;> split <;> omega
  intro i hi
  rw [route _ hi,paint i _ (by omega) (by omega)]
  exact (info (by omega) (by omega)).2.2
#print axioms reads
end Digits
