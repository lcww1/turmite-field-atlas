import PairRate
import Seventh
/- The two five-column projections. w=true spans -3..1, false spans -2..2.
   Codes 0..29 are legal incoming poses. 30 ends the upper half, 31/32
   leave at a side, 33/34 cross at -1/+1, and 35 is another top crossing.
   All digits outside the box and all detour lengths are unconstrained. -/
namespace Third
open West Flow Paint Axis PairBounds

abbrev Sets := Array Nat
def off (w : Bool) : Nat := if w then 3 else 2
def start (w : Bool) := 2*off w
def limit (e : Bool) : Nat := if e then 22 else 20
def decode (w : Bool) (i : Nat) : Pose :=
  let x := ((i/2%5:Int)-(off w:Int))
  let y := (i/10:Int)
  (x,y,((x+y)%2).toNat+2*(i%2))
def edge (w : Bool) (i : Nat) (left : Bool) : Nat :=
  let a : Array Nat := if w then
    (if left then #[10,30,1,4,14,30,5,8,18,30,31,12,22,3,13,16,26,7,17,32,35,11,21,24,33,15,25,28,34,19] else #[30,10,4,1,30,14,8,5,30,18,12,31,3,22,16,13,7,26,32,17,11,35,24,21,15,33,28,25,19,34])
    else (if left then #[31,2,12,30,3,6,16,30,7,32,20,1,11,14,24,5,15,18,28,9,31,22,33,13,23,26,34,17,27,32] else #[2,31,30,12,6,3,30,16,32,7,1,20,14,11,5,24,18,15,9,28,22,31,13,33,26,23,17,34,32,27])
  a.getD i 35
def homeMask (k : Nat) := (#[515,6,12,24,48,224,896,515,6,12,24,48,224] : Array Nat).getD k 1023
def eastMask (k : Nat) := (#[899,775,519,7,6,4,8,16,48,112,240,496,992] : Array Nat).getD k 1023
-- The two searches partition the unknown digit at (1,1).
def splitMask (w : Bool) := if w then 514 else 509
def initial (w : Bool) : Sets :=
  (Array.replicate 15 1023).setIfInBounds (off w+6) (splitMask w)
def trim (w : Bool) (k : Nat) (a : Sets) : Sets :=
  let j := off w
  let b := a.setIfInBounds j (a.getD j 0 &&& homeMask k)
  b.setIfInBounds (j+1) (a.getD (j+1) 0 &&& eastMask k)
def alt (p : Nat) := if p%2=0 then p+1 else p-1
def takeMask (left second : Bool) : Nat :=
  (if left then 30 else 993) &&& (if second then 341 else 1023)
def rotate (n : Nat) := ((n <<< 1) &&& 1023) ||| (n >>> 9)
abbrev Go := Nat → Nat → Nat → Bool → Sets → Bool
def finish (w e : Bool) (k : Nat) (t : Bool) (a : Sets) (go : Go) :=
  if (t=true ∨ 12≤k) ∧ k+1<limit e then
    go (k+1) (start w) 0 false (trim w (k+1) a)
  else true
def side (w e east : Bool) (k s : Nat) (t : Bool) (a : Sets) (go : Go) :=
  (!(east && decide (12≤k))) && finish w e k t a go &&
    (if w then go k (if east then 9 else 0) s t a &&
               go k (if east then 29 else 20) s t a
     else go k (if east then 19 else 10) s t a)
def shortLand (e : Bool) (k : Nat) := k<5 ∨ (k=5 ∧ e=false)
instance (e : Bool) (k : Nat) : Decidable (shortLand e k) := by unfold shortLand;infer_instance
def branches (w e : Bool) (k s : Nat) (t : Bool) (a : Sets) (q : Nat) (go : Go) :=
  if q<30 then go k q s t a else
  if q=30 then finish w e k t a go else
  if q=31 then side w e false k s t a go else
  if q=32 then side w e true k s t a go else
  if k<12 ∧ t=false ∧ q=(if k<6 then 33 else 34) then
    if shortLand e k then go k (if w then 23 else 21) s true a
    else side w e false k s true a go
  else true
def branch (w e : Bool) (k p s : Nat) (t : Bool) (a : Sets) (go : Go) (l : Bool) :=
  let v := a.getD (p/2) 0 &&& takeMask l (s.testBit (alt p))
  v == 0 || branches w e k (s ||| (2^p)) t (a.setIfInBounds (p/2) (rotate v)) (edge w p l) go
def safe (w e : Bool) : Nat → Go
  | 0,_,_,_,_,_ => false
  | f+1,k,p,s,t,a =>
    s.testBit p ||
     (branch w e k p s t a (safe w e f) true && branch w e k p s t a (safe w e f) false)
-- If fuel is exhausted the check fails. No bound on physical moves is used.
def test (w e : Bool) := safe w e 700 0 (start w) 0 false (trim w 0 (initial w))
end Third
