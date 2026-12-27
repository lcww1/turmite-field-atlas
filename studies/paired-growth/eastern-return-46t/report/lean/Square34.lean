import Std

/- Two observed weighted graphs after contracting the unedited interiors.
   0,1,2,3 are four successive poses from home. 4..7 are their opposites.
   8 is the centre. The four bits say which sites switch their turn.
   Straight-line computation by kernel reduction. -/
namespace Square34
abbrev Graph := Nat → Nat × Nat
def west : Graph
  | 0 => (1,1) | 1 => (2,1) | 2 => (3,1) | 3 => (0,1)
  | 4 => (7,3) | 5 => (8,259) | 6 => (5,3) | 7 => (4,41)
  | _ => (6,270)
def east : Graph
  | 0 => (1,1) | 1 => (2,1) | 2 => (3,1) | 3 => (0,1)
  | 4 => (8,260) | 5 => (5,4) | 6 => (6,4) | 7 => (4,41)
  | _ => (7,271)
def edited (g : Graph) (a b c d : Bool) : Graph
  | 0 => g (if a then 4 else 0) | 4 => g (if a then 0 else 4)
  | 1 => g (if b then 5 else 1) | 5 => g (if b then 1 else 5)
  | 2 => g (if c then 6 else 2) | 6 => g (if c then 2 else 6)
  | 3 => g (if d then 7 else 3) | 7 => g (if d then 3 else 7)
  | k => g k

/-- A positive return length certifies closure. A positive second
    component is the distance to the first arrival at the centre. -/
def walk (g : Graph) (p t first : Nat) : Nat → Nat × Nat
  | 0 => (0,0)
  | n+1 =>
    let (q,k) := g p
    if q=0 then (t+k,first)
    else walk g q (t+k) (if q=8 ∧ first=0 then t+k else first) n

def result (g : Graph) (a b c d : Bool) := walk (edited g a b c d) 0 0 0 9

theorem failed (a b c d : Bool) :
    (result west a b c d).1 > 0 ∧
    ((result west a b c d).2 > 0 ↔ (b=true ∨ c=true) ∧ ¬(a=true ∧ d=true)) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide
theorem survived (a b c d : Bool) :
    (result east a b c d).1 > 0 ∧
    ((result east a b c d).2 > 0 ↔ a=true ∨ d=true) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide
theorem fixedArrival (b c d : Bool) : (result east true b c d).2 = 260 := by
  cases b <;> cases c <;> cases d <;> decide
theorem wholeTrip (b c : Bool) : result east true b c true = (532,260) := by
  cases b <;> cases c <;> decide

#print axioms failed
#print axioms survived
#print axioms fixedArrival
#print axioms wholeTrip
end Square34
