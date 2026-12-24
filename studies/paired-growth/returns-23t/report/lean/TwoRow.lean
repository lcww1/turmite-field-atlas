import Flow
/- A finite abstract test. No restriction on the initial eight digits.
   Sites numbered in row-major order from (-2,0) to (1,1).
   Each site has two legal incoming headings, N/S or E/W.
   Code 16 ends the upper path, 17 is the requested crossing, 18 another
   crossing, 19 and 20 are potential detours on the left and right.
   The geometric reduction to this test is explained separately. -/
namespace TwoRow
def edge (p : Nat) (l : Bool) : Nat :=
  let pair := match p with
    | 0 => (19,2) | 1 => (2,19) | 2 => (10,16) | 3 => (16,10)
    | 4 => (3,6) | 5 => (6,3) | 6 => (14,16) | 7 => (16,14)
    | 8 => (18,1) | 9 => (1,18) | 10 => (9,12) | 11 => (12,9)
    | 12 => (17,5) | 13 => (5,17) | 14 => (13,20) | _ => (20,13)
  if l then pair.1 else pair.2

-- One 10-bit set of possible current digits per site.
def active (a p : Nat) := (a >>> (10*(p/2))) % 1024
def write (a p v : Nat) :=
  let shift := 10*(p/2)
  a - (active a p <<< shift) + (((2*v)%1024+v/512) <<< shift)

-- true admits a possible counterexample. Fuel exhaustion always fails
-- the certificate, as does a seventh home digit outside {1,3,4}.
def bad : Nat → Nat → Nat → Nat → Bool → Nat → Bool
  | 0, _, _, _, _, _ => true
  | fuel+1, k, p, seen, used, a =>
    if (seen >>> p)%2=1 then false else
    let seen' := seen + (1 <<< p)
    let turn := fun l =>
      let v := active a p &&& (if l then 30 else 993)
      if v=0 then false else
      let b := write a p v
      let q := edge p l
      let finish := fun (_ : Unit) =>
        if used then
          ((k==5 && (active b 4 &&& 997) != 0) || bad fuel (k+1) 4 0 false b)
        else false
      if q<16 then bad fuel k q seen' used b else
      if q=16 then finish () else
      if q=17 then
        if k==6 then true else if used then false else bad fuel k 11 seen' true b
      else if q=18 then false else
      if q=20 && k==6 then true else
        finish () || bad fuel k (if q=19 then 8 else 7) seen' used b
    turn true || turn false

def anyBoard : Nat := 2^80-1
set_option maxRecDepth 12000
set_option maxHeartbeats 30000000
theorem search : bad 114 0 4 0 false anyBoard = false := by decide +kernel
#print axioms search

open West Flow
def decode (p : Nat) : Pose :=
  let x := ((p/2%4:Int)-2)
  let y := ((p/8:Int))
  (x,y,((x+y)%2).toNat+2*(p%2))

def expected (q : Nat) (p : Pose) : Bool :=
  if q<16 then p==decode q else
  if q=16 then p.2.1 == -1 && p.2.2 == 2 else
  if q=17 then p==(0,2,0) else
  if q=18 then p==(-2,2,0) else
  if q=19 then p==(-3,0,3) else q==20 && p==(2,1,1)

def checkEdge (p c : Nat) :=
  expected (edge p (decide (1≤c ∧ c≤4))) (nextPose (decode p) c)
theorem edges : ∀ p ∈ List.range 16, ∀ c ∈ List.range 10,
    checkEdge p c = true := by decide +kernel
theorem ports :
    decode 4=(0,0,0) ∧ decode 11=(-1,1,2) ∧ decode 8=(-2,1,1) ∧
    decode 7=(1,0,3) := by decide +kernel
#print axioms edges
end TwoRow
