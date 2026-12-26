import Projection37
namespace Histories37
open Itinerary36 Projection37

/-- The first two bits say which timing groups survive. The last
    two bits say which gates remain left. A true bit agrees with
    the observed board. -/
structure Bits where
  north : Bool
  south : Bool
  upper : Bool
  lower : Bool
  deriving DecidableEq, Repr

def flags := [false,true]
def states : List Bits := flags.flatMap fun a => flags.flatMap fun b =>
  flags.flatMap fun c => flags.map fun d => ⟨a,b,c,d⟩
def fits (r a : Bits) :=
  (!r.north || a.north) && (!r.south || a.south) &&
  (!r.upper || a.upper) && (!r.lower || a.lower)

/-- Ordered pairs of centre/west membership. Transfer36 gives the
    assignment for an active group. All other offsets are empty under
    the constraints from the two later reads at 35.883... trillion. -/
def emit (a : Bits) (on : Bool) :=
  (on && !(a.upper && a.lower),on && (a.upper || a.lower))
def output (a : Bits) := (emit a a.north,emit a a.south)
def histories (r : Bits) := ((states.filter (fits r)).map output).eraseDups
def unread (x y : Bool) := (!x).toNat + (!y).toNat
def count (r : Bits) :=
  let s := unread r.north r.south
  let g := unread r.upper r.lower
  let e := if s=2 then 1 else 0
  (2^s-e)*(1+g)+e
def union (a b : Bits) : Bits :=
  ⟨a.north || b.north,a.south || b.south,a.upper || b.upper,a.lower || b.lower⟩

theorem recorded (a b : Bits) :
    count (union a a) = count a ∧ count (union a b)=count (union b a) := by
  have p : union a a=a := by cases a;simp [union]
  have q : union a b=union b a := by simp [union,Bool.or_comm]
  exact ⟨congrArg count p,congrArg count q⟩

set_option maxRecDepth 8000 in
set_option maxHeartbeats 3000000 in
theorem formula (r : Bits) : (histories r).length=count r := by
  rcases r with ⟨a,b,c,d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> decide +kernel

theorem strict (r t : Bits) (h : union r t ≠ r) :
    (histories (union r t)).length < (histories r).length := by
  rw [formula,formula]
  revert h
  have table : (states.all fun x => states.all fun y =>
      decide (union x y = x) || decide (count (union x y)<count x)) = true := by decide +kernel
  have mem (a : Bits) : a ∈ states := by
    rcases a with ⟨b,c,d,e⟩
    cases b <;> cases c <;> cases d <;> cases e <;> decide +kernel
  have p := List.all_eq_true.mp (List.all_eq_true.mp table r (mem r)) t (mem t)
  simp only [Bool.or_eq_true,decide_eq_true_eq] at p
  exact p.resolve_left

def digits (c n : Nat) := (List.range 10).filter fun j => agreesAt c j n

/-- Actual starts 6 and 9 have read counts 5 and 2 by the cutoff.
    Their next reads are both 1. Precisely one further read fixes
    each starting digit, even without retaining the read colours. -/
theorem localTable :
    digits 6 5=[5,6] ∧ digits 6 6=[6] ∧
    digits 9 2=[5,6,7,8,9] ∧ digits 9 3=[9] ∧
    (digits 6 5).map (fun c => later c 5)=[0,1] ∧
    (digits 9 2).map (fun c => later c 2)=[7,8,9,0,1] := by decide +kernel

theorem initial :
    count ⟨false,false,false,false⟩=10 ∧
    count ⟨true,false,false,false⟩=6 ∧ count ⟨false,false,true,false⟩=7 ∧
    count ⟨true,true,true,true⟩=1 := by decide +kernel

#print axioms formula
#print axioms strict
#print axioms localTable
end Histories37
