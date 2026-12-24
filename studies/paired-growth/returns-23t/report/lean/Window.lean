import TwoRow
import Axis
/- A second implementation using explicit digit lists. Every transition
   below will be connected to the physical Trip relation. -/
namespace Window
open West Flow Paint Axis TwoRow
abbrev Options := Nat → List Nat
def initial : Options := fun _ => [0,1,2,3,4,5,6,7,8,9]
def hand (c : Nat) := decide (1≤c ∧ c≤4)
def remain (ds : List Nat) (l : Bool) :=
  (ds.filter fun c => hand c == l).map (fun c => (c+1)%10)
def replace (a : Options) (i : Nat) (vs : List Nat) : Options :=
  fun j => if i=j then vs else a j
def correct (c : Nat) : Bool := c==1 || c==3 || c==4
def outcome (k : Nat) (t : Bool) (b : Options) (go : Nat → List Nat → Bool → Options → Bool) :=
  if t then (k != 5 || (b 2).all correct) && go 4 [] false b else true
-- go switches to the next trip only at finish. Every terminal path
-- found by a counterexample or by exceeding the fuel budget returns false.
def branches (k : Nat) (seen : List Nat) (t : Bool) (b : Options) (q : Nat)
    (go : Nat → Nat → List Nat → Bool → Options → Bool) :=
  if q<16 then go k q seen t b else
  if q=16 then outcome k t b (go (k+1)) else
  if q=17 then (k != 6 && (t || go k 11 seen true b)) else
  if q=18 then true else
  (!(q==20 && k==6) && outcome k t b (go (k+1)) &&
    go k (if q=19 then 8 else 7) seen t b)
def branch (k p : Nat) (seen : List Nat) (t : Bool) (a : Options)
    (go : Nat → Nat → List Nat → Bool → Options → Bool) (l : Bool) :=
  let vs := remain (a (p/2)) l
  vs.isEmpty || branches k (p::seen) t (replace a (p/2) vs) (edge p l) go
def safe : Nat → Nat → Nat → List Nat → Bool → Options → Bool
  | 0,_,_,_,_,_ => false
  | f+1,k,p,seen,t,a =>
    seen.contains p ||
    (branch k p seen t a (safe f) true && branch k p seen t a (safe f) false)
set_option maxRecDepth 16000
set_option maxHeartbeats 60000000
theorem start : safe 114 0 4 [] false initial = true := by decide +kernel
#print axioms start
end Window
