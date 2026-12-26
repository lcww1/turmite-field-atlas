import Std
/- Finite implications of the planar pairing hypothesis. The geometric
   reduction to these pairings is separate (notes/geometry.md).
   Before reaching vertex 8 only four successors at ports 4..7 are needed.
   A slot of 4 denotes a separate target circuit. -/
namespace Routes35
set_option maxRecDepth 4096
set_option maxHeartbeats 8000000
inductive Pairing where
  | p0123 | p0132 | p0213 | p0312 | p0321 | p1023 | p1032 | p2013 | p2103 | p3012 | p3021 | p3102 | p3120 | p3210
open Pairing

def pairs : Pairing → List Nat
  | p0123 => [0,1,2,3]
  | p0132 => [0,1,3,2]
  | p0213 => [0,2,1,3]
  | p0312 => [0,3,1,2]
  | p0321 => [0,3,2,1]
  | p1023 => [1,0,2,3]
  | p1032 => [1,0,3,2]
  | p2013 => [2,0,1,3]
  | p2103 => [2,1,0,3]
  | p3012 => [3,0,1,2]
  | p3021 => [3,0,2,1]
  | p3102 => [3,1,0,2]
  | p3120 => [3,1,2,0]
  | p3210 => [3,2,1,0]

def dest (g : Pairing) (slot : Nat) (e : Nat) :=
  if e<4 then (e+1)%4 else
  if e-4=slot then 8 else 4+(pairs g)[e-4]?.getD 0

/-- [] for return to home, [9] for exhausted fuel, otherwise
    original arc indices to first contact, in reverse order. -/
def follow (g : Pairing) (slot m : Nat) (p : Nat) (acc : List Nat) : Nat → List Nat
  | 0 => [9]
  | n+1 =>
    let e := if m.testBit (p%4) then (p+4)%8 else p
    let q := dest g slot e
    if q=0 then [] else if q=8 then e::acc else follow g slot m q (e::acc) n

def route (g : Pairing) (s m : Nat) := follow g s m 0 [] 9

def sameIfPresent (a b : List Nat) := a=[] ∨ b=[] ∨ a=b
instance decSame (a b : List Nat) : Decidable (sameIfPresent a b) := by
  unfold sameIfPresent;infer_instance

def interval (a b c d : List Nat) :=
  a≠[9] ∧ b≠[9] ∧ c≠[9] ∧ d≠[9] ∧
  sameIfPresent a b ∧ sameIfPresent a c ∧ sameIfPresent a d ∧
  sameIfPresent b c ∧ sameIfPresent b d ∧ sameIfPresent c d ∧
  (a≠[] → c≠[] ∨ d≠[] → b≠[]) ∧ (a≠[] ∨ b≠[] → d≠[] → c≠[])
instance decInterval (a b c d : List Nat) : Decidable (interval a b c d) := by
  unfold interval;infer_instance

def stable (g : Pairing) (s m : Nat) :=
  interval (route g s (m%2)) (route g s (m%4)) (route g s (m%8)) (route g s m)
instance decStable (g : Pairing) (s m : Nat) : Decidable (stable g s m) := by
  unfold stable;infer_instance

def test (g : Pairing) := (List.range 5).all fun s =>
    (List.range 16).all fun m => decide (stable g s m)
private theorem ok0123 : test p0123 = true := by decide +kernel
private theorem ok0132 : test p0132 = true := by decide +kernel
private theorem ok0213 : test p0213 = true := by decide +kernel
private theorem ok0312 : test p0312 = true := by decide +kernel
private theorem ok0321 : test p0321 = true := by decide +kernel
private theorem ok1023 : test p1023 = true := by decide +kernel
private theorem ok1032 : test p1032 = true := by decide +kernel
private theorem ok2013 : test p2013 = true := by decide +kernel
private theorem ok2103 : test p2103 = true := by decide +kernel
private theorem ok3012 : test p3012 = true := by decide +kernel
private theorem ok3021 : test p3021 = true := by decide +kernel
private theorem ok3102 : test p3102 = true := by decide +kernel
private theorem ok3120 : test p3120 = true := by decide +kernel
private theorem ok3210 : test p3210 = true := by decide +kernel

theorem pathStability (g : Pairing) {s m : Nat} (hs : s<5) (hm : m<16) : stable g s m := by
  have h : test g = true := by
    cases g
    · exact ok0123
    · exact ok0132
    · exact ok0213
    · exact ok0312
    · exact ok0321
    · exact ok1023
    · exact ok1032
    · exact ok2013
    · exact ok2103
    · exact ok3012
    · exact ok3021
    · exact ok3102
    · exact ok3120
    · exact ok3210
  exact of_decide_eq_true (List.all_eq_true.mp
    (List.all_eq_true.mp h s (List.mem_range.mpr hs)) m (List.mem_range.mpr hm))

/-- Upper target. Only arcs starting or ending above the axis can contain it. -/
def upper (g : Pairing) (s : Nat) :=
  s<2 || s==4 || ((pairs g)[s]?.getD 4)<2
def mirrored := [p0123,p0213,p1032,p3012,p3120,p3210]
def masks := [0,6,9,15]
def early (g : Pairing) (s m : Nat) :=
  route g s m=[] ∨ route g s (m%4) = route g s m
instance decEarly (g : Pairing) (s m : Nat) : Decidable (early g s m) := by
  unfold early;infer_instance
theorem byTwo {g : Pairing} (hg : g∈mirrored) {s m : Nat}
    (hs : s<5) (hu : upper g s) (hm : m∈masks) : early g s m := by
  have h : (mirrored.all fun j => (List.range 5).all fun i =>
      !(upper j i) || masks.all fun k => decide (early j i k)) = true := by decide +kernel
  have a := List.all_eq_true.mp (List.all_eq_true.mp h g hg) s (List.mem_range.mpr hs)
  simp only [hu,Bool.not_true,Bool.false_or] at a
  exact of_decide_eq_true (List.all_eq_true.mp a m hm)

#print axioms pathStability
#print axioms byTwo
end Routes35
