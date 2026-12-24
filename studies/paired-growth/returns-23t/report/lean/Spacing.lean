import WindowLogic
/- A silent trip can interrupt the six contacts. Slot g counts the
   contacts preceding it. Start the silent trip with the contact flag
   already set, which forbids any entrance before the next home. -/
namespace Spacing
open TwoRow Window
def outcome (g k : Nat) (t : Bool) (b : Options) (go : Nat → List Nat → Bool → Options → Bool) :=
  if t then go 4 [] ((k+1)==g) b else true
-- go switches to the next trip only at finish. Every terminal path
-- found by a counterexample or by exceeding the fuel budget returns false.
def branches (g k : Nat) (seen : List Nat) (t : Bool) (b : Options) (q : Nat)
    (go : Nat → Nat → List Nat → Bool → Options → Bool) :=
  if q<16 then go k q seen t b else
  if q=16 then outcome g k t b (go (k+1)) else
  if q=17 then (k == 7 || t || go k 11 seen true b) else
  if q=18 then true else
  (!(q==20 && k==7) && outcome g k t b (go (k+1)) &&
    go k (if q=19 then 8 else 7) seen t b)
def branch (g k p : Nat) (seen : List Nat) (t : Bool) (a : Options)
    (go : Nat → Nat → List Nat → Bool → Options → Bool) (l : Bool) :=
  let vs := remain (a (p/2)) l
  vs.isEmpty || branches g k (p::seen) t (replace a (p/2) vs) (edge p l) go
def safe (g : Nat) : Nat → Nat → Nat → List Nat → Bool → Options → Bool
  | 0,_,_,_,_,_ => false
  | f+1,k,p,seen,t,a =>
    seen.contains p ||
    (branch g k p seen t a (safe g f) true && branch g k p seen t a (safe g f) false)
set_option maxRecDepth 16000
set_option maxHeartbeats 60000000

theorem start : ∀ g ∈ [1,2,4,5], safe g 130 0 4 [] false initial = true := by decide +kernel
#print axioms start
end Spacing
