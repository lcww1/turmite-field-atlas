import Std
/- Exact weighted transcript of the eleven marked poses on the
   43,168,028,516,660 board. east44.py checks each contracted edge
   and all sixteen interventions on the full board. -/
namespace Access44
def edge (a b c d : Bool) : Nat → Nat × Nat
  | 0 => (1,179)
  | 1 => if a then (5,6) else (3,13)
  | 2 => if a then (3,13) else (5,6)
  | 3 => if b then (2,7) else (0,180)
  | 4 => if b then (0,180) else (2,7)
  | 5 => if c then (9,6) else (7,1)
  | 6 => if c then (7,1) else (9,6)
  | 7 => if d then (10,6) else (4,6)
  | 8 => if d then (4,6) else (10,6)
  | 9 => (6,6)
  | _ => (8,6)

def trace (f : Nat → Nat × Nat) (i t : Nat) : Nat → List (Nat × Nat)
  | 0 => []
  | n+1 => let (j,w) := f i
           (j,t+w) :: (if j == 0 then [] else trace f j (t+w) n)

/- The first return closes the trace. An upper entry requires either
    first switch and the upper central one. Only the lower switch at
    column 40 is used for the detour, which takes 20 extra moves. -/
set_option maxRecDepth 4000 in
set_option maxHeartbeats 2000000 in
theorem timing (a b c d : Bool) :
    let p := trace (edge a b c d) 0 0 11
    (p.map Prod.fst).getLast? = some 0 ∧
    (p.lookup 9 = if (a || b) && c then some (if a then 191 else 211) else none) ∧
    (p.lookup 5 = if a || b then some (if a then 185 else 205) else none) ∧
    ((p.lookup 10).isSome = ((a || b) && d)) := by
  cases a <;> cases b <;> cases c <;> cases d <;> decide +kernel
#print axioms timing
end Access44
