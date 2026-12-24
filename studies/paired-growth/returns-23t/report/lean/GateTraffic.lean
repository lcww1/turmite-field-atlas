import Std
/- Two inner digits a (towards the outer head) and b, plus the common
   outer digit k. Input A comes from the right, B comes from below.
   Output true goes left into the preceding square. Only contained
   segments with no repeated pose are included. -/
namespace GateTraffic
structure Tile where
  a : Nat
  b : Nat
  k : Nat

def right (d : Nat) : Bool := d == 0 || 5 ≤ d
def inc (d : Nat) := (d+1)%10
def ready (q : Tile) := q.k=5 ∧ (right q.a=true ∨ right q.b=true)

/-- After a step from A towards the outer row. A left-left pair
    returns to B from above. Re-entry into a previously used A.E
    or a previously used outer head would repeat an incoming pose. -/
def around (q : Tile) (fromA : Bool) : Option (Tile × Nat) :=
  if q.k ≥ 5 then none
  else if right q.b then some (⟨q.a,inc q.b,q.k+1⟩,1)
  else if fromA && right q.a then some (⟨inc q.a,inc q.b,q.k+1⟩,0)
  else none

def segment (q : Tile) (fromA : Bool) : Option (Tile × Nat) :=
  if fromA then
    if right q.a then around ⟨inc q.a,q.b,q.k⟩ true
    else some (⟨inc q.a,q.b,q.k⟩,0)
  else if right q.b then
    if right q.a then some (⟨inc q.a,inc q.b,q.k⟩,0)
    else around ⟨inc q.a,inc q.b,q.k⟩ false
  else some (⟨q.a,inc q.b,q.k⟩,1)

def dx (fromA : Bool) : Nat := if fromA then 1 else 0
inductive History : Tile → Tile → Nat → Nat → Prop where
  | begin0 (q : Tile) : History q q 0 0
  | step {s q u : Tile} {x y d : Nat} {i : Bool} :
      History s q x y → segment q i = some (u,d) →
      History s u (x+dx i) (y+d)

abbrev Costs := List (Nat × Nat)
-- Pareto lower bounds. These data are untrusted. The kernel checks
-- the starting state and every edge in both directions of entry.
def tab00 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,3)] else [(4,4)]) else (if ((k-1)-2) < 1 then [(5,5)] else (if (((k-1)-2)-1) < 1 then [(6,6),(10,0),(0,10)] else [(7,7),(11,1),(1,11)])))
def tab01 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab02 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab03 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab04 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab05 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab06 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(2,8)]) else (if ((k-1)-2) < 1 then [(5,1),(3,9)] else (if (((k-1)-2)-1) < 1 then [(6,2),(2,8)] else [(3,9),(9,5)])))
def tab07 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab08 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(4,2)]) else (if ((k-1)-2) < 1 then [(5,3),(1,9)] else (if (((k-1)-2)-1) < 1 then [(6,4),(2,10)] else [(7,5),(1,9),(15,3)])))
def tab09 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def row0 (b k : Nat) : Costs := (if b < 5 then (if b < 2 then (if b < 1 then (tab00 k) else (tab01 k)) else (if (b-2) < 1 then (tab02 k) else (if ((b-2)-1) < 1 then (tab03 k) else (tab04 k)))) else (if (b-5) < 2 then (if (b-5) < 1 then (tab05 k) else (tab06 k)) else (if ((b-5)-2) < 1 then (tab07 k) else (if (((b-5)-2)-1) < 1 then (tab08 k) else (tab09 k)))))
def tab10 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab11 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,3)] else [(4,4)]) else (if ((k-1)-2) < 1 then [(5,5)] else (if (((k-1)-2)-1) < 1 then [(6,6),(10,0),(0,10)] else [(7,7),(11,1),(1,11)])))
def tab12 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,4)] else [(4,5)]) else (if ((k-1)-2) < 1 then [(3,4)] else (if (((k-1)-2)-1) < 1 then [(4,5),(10,1),(0,11)] else [(5,6),(11,2),(1,12)])))
def tab13 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,5)] else [(4,6)]) else (if ((k-1)-2) < 1 then [(3,5)] else (if (((k-1)-2)-1) < 1 then [(4,6),(10,2),(0,12)] else [(3,5),(11,3),(1,13)])))
def tab14 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,6)] else [(4,7)]) else (if ((k-1)-2) < 1 then [(3,6)] else (if (((k-1)-2)-1) < 1 then [(4,7),(10,3),(0,13)] else [(3,6),(11,4),(1,14)])))
def tab15 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,7)] else [(4,8)]) else (if ((k-1)-2) < 1 then [(3,7)] else (if (((k-1)-2)-1) < 1 then [(6,0),(4,8),(0,14)] else [(3,7),(11,5),(1,15)])))
def tab16 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab17 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(2,8)]) else (if ((k-1)-2) < 1 then [(5,1),(3,9)] else (if (((k-1)-2)-1) < 1 then [(6,2),(2,8)] else [(7,3),(3,9)])))
def tab18 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab19 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(4,2)]) else (if ((k-1)-2) < 1 then [(5,3),(1,9)] else (if (((k-1)-2)-1) < 1 then [(6,4),(2,10)] else [(7,5),(1,9),(15,3)])))
def row1 (b k : Nat) : Costs := (if b < 5 then (if b < 2 then (if b < 1 then (tab10 k) else (tab11 k)) else (if (b-2) < 1 then (tab12 k) else (if ((b-2)-1) < 1 then (tab13 k) else (tab14 k)))) else (if (b-5) < 2 then (if (b-5) < 1 then (tab15 k) else (tab16 k)) else (if ((b-5)-2) < 1 then (tab17 k) else (if (((b-5)-2)-1) < 1 then (tab18 k) else (tab19 k)))))
def tab20 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab21 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(4,3)] else [(5,4)]) else (if ((k-1)-2) < 1 then [(4,3)] else (if (((k-1)-2)-1) < 1 then [(5,4),(11,0),(1,10)] else [(6,5),(12,1),(2,11)])))
def tab22 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(0,0)] else [(5,5)]) else (if ((k-1)-2) < 1 then [(4,4)] else (if (((k-1)-2)-1) < 1 then [(5,5),(11,1),(1,11)] else [(6,6),(12,2),(2,12)])))
def tab23 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(0,1)] else [(5,6)]) else (if ((k-1)-2) < 1 then [(4,5)] else (if (((k-1)-2)-1) < 1 then [(5,6),(11,2),(1,12)] else [(4,5),(12,3),(2,13)])))
def tab24 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(0,2)] else [(5,7)]) else (if ((k-1)-2) < 1 then [(4,6)] else (if (((k-1)-2)-1) < 1 then [(5,7),(11,3),(1,13)] else [(4,6),(12,4),(2,14)])))
def tab25 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(0,3)] else [(5,8)]) else (if ((k-1)-2) < 1 then [(4,7)] else (if (((k-1)-2)-1) < 1 then [(7,0),(5,8),(1,14)] else [(4,7),(12,5),(2,15)])))
def tab26 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab27 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(3,8)]) else (if ((k-1)-2) < 1 then [(6,1),(4,9)] else (if (((k-1)-2)-1) < 1 then [(7,2),(3,8)] else [(6,1),(4,9),(0,15)])))
def tab28 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab29 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(5,2)]) else (if ((k-1)-2) < 1 then [(6,3),(2,9)] else (if (((k-1)-2)-1) < 1 then [(5,2),(3,10)] else [(6,3),(2,9)])))
def row2 (b k : Nat) : Costs := (if b < 5 then (if b < 2 then (if b < 1 then (tab20 k) else (tab21 k)) else (if (b-2) < 1 then (tab22 k) else (if ((b-2)-1) < 1 then (tab23 k) else (tab24 k)))) else (if (b-5) < 2 then (if (b-5) < 1 then (tab25 k) else (tab26 k)) else (if ((b-5)-2) < 1 then (tab27 k) else (if (((b-5)-2)-1) < 1 then (tab28 k) else (tab29 k)))))
def tab30 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab31 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(5,3)] else [(6,4)]) else (if ((k-1)-2) < 1 then [(5,3)] else (if (((k-1)-2)-1) < 1 then [(6,4),(12,0),(2,10)] else [(5,3),(13,1),(3,11)])))
def tab32 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(1,0)] else [(6,5)]) else (if ((k-1)-2) < 1 then [(5,4)] else (if (((k-1)-2)-1) < 1 then [(6,5),(12,1),(2,11)] else [(5,4),(13,2),(3,12)])))
def tab33 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(1,1)] else [(6,6)]) else (if ((k-1)-2) < 1 then [(5,5)] else (if (((k-1)-2)-1) < 1 then [(6,6),(12,2),(2,12)] else [(5,5),(13,3),(3,13)])))
def tab34 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(1,2)] else [(6,7)]) else (if ((k-1)-2) < 1 then [(5,6)] else (if (((k-1)-2)-1) < 1 then [(6,7),(12,3),(2,13)] else [(5,6),(13,4),(3,14)])))
def tab35 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(1,3)] else [(6,8)]) else (if ((k-1)-2) < 1 then [(5,7)] else (if (((k-1)-2)-1) < 1 then [(8,0),(6,8),(2,14)] else [(5,7),(13,5),(3,15)])))
def tab36 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab37 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(0,4)]) else (if ((k-1)-2) < 1 then [(7,1),(5,9)] else (if (((k-1)-2)-1) < 1 then [(8,2),(4,8)] else [(7,1),(5,9),(1,15)])))
def tab38 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab39 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(6,2)]) else (if ((k-1)-2) < 1 then [(7,3),(3,9)] else (if (((k-1)-2)-1) < 1 then [(6,2),(4,10)] else [(7,3),(3,9)])))
def row3 (b k : Nat) : Costs := (if b < 5 then (if b < 2 then (if b < 1 then (tab30 k) else (tab31 k)) else (if (b-2) < 1 then (tab32 k) else (if ((b-2)-1) < 1 then (tab33 k) else (tab34 k)))) else (if (b-5) < 2 then (if (b-5) < 1 then (tab35 k) else (tab36 k)) else (if ((b-5)-2) < 1 then (tab37 k) else (if (((b-5)-2)-1) < 1 then (tab38 k) else (tab39 k)))))
def tab40 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab41 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(6,3)] else [(7,4)]) else (if ((k-1)-2) < 1 then [(6,3)] else (if (((k-1)-2)-1) < 1 then [(7,4),(13,0),(3,10)] else [(6,3),(14,1),(4,11)])))
def tab42 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(2,0)] else [(7,5)]) else (if ((k-1)-2) < 1 then [(6,4)] else (if (((k-1)-2)-1) < 1 then [(7,5),(13,1),(3,11)] else [(6,4),(14,2),(4,12)])))
def tab43 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(2,1)] else [(7,6)]) else (if ((k-1)-2) < 1 then [(6,5)] else (if (((k-1)-2)-1) < 1 then [(7,6),(13,2),(3,12)] else [(6,5),(14,3),(4,13)])))
def tab44 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(2,2)] else [(7,7)]) else (if ((k-1)-2) < 1 then [(6,6)] else (if (((k-1)-2)-1) < 1 then [(7,7),(13,3),(3,13)] else [(6,6),(14,4),(4,14)])))
def tab45 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(2,3)] else [(7,8)]) else (if ((k-1)-2) < 1 then [(6,7)] else (if (((k-1)-2)-1) < 1 then [(9,0),(7,8),(3,14)] else [(6,7),(14,5),(4,15)])))
def tab46 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab47 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(1,4)]) else (if ((k-1)-2) < 1 then [(8,1),(6,9)] else (if (((k-1)-2)-1) < 1 then [(9,2),(5,8)] else [(8,1),(6,9),(2,15)])))
def tab48 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab49 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(7,2)]) else (if ((k-1)-2) < 1 then [(0,5),(8,3)] else (if (((k-1)-2)-1) < 1 then [(7,2),(5,10)] else [(8,3),(4,9)])))
def row4 (b k : Nat) : Costs := (if b < 5 then (if b < 2 then (if b < 1 then (tab40 k) else (tab41 k)) else (if (b-2) < 1 then (tab42 k) else (if ((b-2)-1) < 1 then (tab43 k) else (tab44 k)))) else (if (b-5) < 2 then (if (b-5) < 1 then (tab45 k) else (tab46 k)) else (if ((b-5)-2) < 1 then (tab47 k) else (if (((b-5)-2)-1) < 1 then (tab48 k) else (tab49 k)))))
def tab50 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab51 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(7,3)] else [(8,4)]) else (if ((k-1)-2) < 1 then [(7,3)] else (if (((k-1)-2)-1) < 1 then [(0,6),(8,4),(14,0)] else [(7,3),(15,1),(5,11)])))
def tab52 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,0)] else [(8,5)]) else (if ((k-1)-2) < 1 then [(7,4)] else (if (((k-1)-2)-1) < 1 then [(0,7),(8,5),(14,1)] else [(7,4),(15,2),(5,12)])))
def tab53 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,1)] else [(8,6)]) else (if ((k-1)-2) < 1 then [(7,5)] else (if (((k-1)-2)-1) < 1 then [(0,8),(8,6),(14,2)] else [(7,5),(15,3),(5,13)])))
def tab54 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,2)] else [(8,7)]) else (if ((k-1)-2) < 1 then [(7,6)] else (if (((k-1)-2)-1) < 1 then [(0,9),(8,7),(14,3)] else [(7,6),(15,4),(5,14)])))
def tab55 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,3)] else [(8,8)]) else (if ((k-1)-2) < 1 then [(7,7)] else (if (((k-1)-2)-1) < 1 then [(10,0),(0,10),(8,8)] else [(7,7),(15,5),(5,15)])))
def tab56 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab57 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(2,4)]) else (if ((k-1)-2) < 1 then [(9,1),(7,9)] else (if (((k-1)-2)-1) < 1 then [(10,2),(6,8)] else [(9,1),(7,9),(3,15)])))
def tab58 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab59 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(8,2)]) else (if ((k-1)-2) < 1 then [(1,5),(9,3)] else (if (((k-1)-2)-1) < 1 then [(8,2),(6,10)] else [(9,3),(5,9)])))
def row5 (b k : Nat) : Costs := (if b < 5 then (if b < 2 then (if b < 1 then (tab50 k) else (tab51 k)) else (if (b-2) < 1 then (tab52 k) else (if ((b-2)-1) < 1 then (tab53 k) else (tab54 k)))) else (if (b-5) < 2 then (if (b-5) < 1 then (tab55 k) else (tab56 k)) else (if ((b-5)-2) < 1 then (tab57 k) else (if (((b-5)-2)-1) < 1 then (tab58 k) else (tab59 k)))))
def tab60 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(8,2)]) else (if ((k-1)-2) < 1 then [(1,5),(9,3)] else (if (((k-1)-2)-1) < 1 then [(2,6),(8,2)] else [(9,3),(5,9)])))
def tab61 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab62 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab63 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab64 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab65 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab66 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,3)] else [(4,4)]) else (if ((k-1)-2) < 1 then [(7,7)] else (if (((k-1)-2)-1) < 1 then [(10,0),(0,10),(8,8)] else [(11,1),(1,11),(7,7)])))
def tab67 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab68 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(2,4)]) else (if ((k-1)-2) < 1 then [(3,5),(9,1)] else (if (((k-1)-2)-1) < 1 then [(10,2),(6,8)] else [(9,1),(7,9),(3,15)])))
def tab69 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def row6 (b k : Nat) : Costs := (if b < 5 then (if b < 2 then (if b < 1 then (tab60 k) else (tab61 k)) else (if (b-2) < 1 then (tab62 k) else (if ((b-2)-1) < 1 then (tab63 k) else (tab64 k)))) else (if (b-5) < 2 then (if (b-5) < 1 then (tab65 k) else (tab66 k)) else (if ((b-5)-2) < 1 then (tab67 k) else (if (((b-5)-2)-1) < 1 then (tab68 k) else (tab69 k)))))
def tab70 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab71 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(8,2)]) else (if ((k-1)-2) < 1 then [(1,5),(9,3)] else (if (((k-1)-2)-1) < 1 then [(2,6),(8,2)] else [(3,7),(9,3)])))
def tab72 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(8,3)]) else (if ((k-1)-2) < 1 then [(1,6),(9,4)] else (if (((k-1)-2)-1) < 1 then [(2,7),(8,3)] else [(1,6),(9,4),(15,0)])))
def tab73 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(4,0)]) else (if ((k-1)-2) < 1 then [(1,7),(9,5)] else (if (((k-1)-2)-1) < 1 then [(2,8),(8,4)] else [(1,7),(9,5),(15,1)])))
def tab74 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(4,1)]) else (if ((k-1)-2) < 1 then [(1,8),(9,6)] else (if (((k-1)-2)-1) < 1 then [(2,9),(8,5)] else [(1,8),(9,6),(15,2)])))
def tab75 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(4,2)]) else (if ((k-1)-2) < 1 then [(1,9),(9,7)] else (if (((k-1)-2)-1) < 1 then [(2,10),(8,6)] else [(1,9),(9,7),(15,3)])))
def tab76 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab77 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,3)] else [(4,4)]) else (if ((k-1)-2) < 1 then [(5,5)] else (if (((k-1)-2)-1) < 1 then [(10,0),(0,10),(8,8)] else [(11,1),(1,11),(7,7)])))
def tab78 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab79 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(2,4)]) else (if ((k-1)-2) < 1 then [(3,5),(9,1)] else (if (((k-1)-2)-1) < 1 then [(4,6),(10,2)] else [(9,1),(7,9),(3,15)])))
def row7 (b k : Nat) : Costs := (if b < 5 then (if b < 2 then (if b < 1 then (tab70 k) else (tab71 k)) else (if (b-2) < 1 then (tab72 k) else (if ((b-2)-1) < 1 then (tab73 k) else (tab74 k)))) else (if (b-5) < 2 then (if (b-5) < 1 then (tab75 k) else (tab76 k)) else (if ((b-5)-2) < 1 then (tab77 k) else (if (((b-5)-2)-1) < 1 then (tab78 k) else (tab79 k)))))
def tab80 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(2,4)]) else (if ((k-1)-2) < 1 then [(3,5),(9,1)] else (if (((k-1)-2)-1) < 1 then [(4,6),(10,2)] else [(5,7),(9,1),(3,15)])))
def tab81 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab82 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab83 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab84 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab85 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab86 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(4,2)]) else (if ((k-1)-2) < 1 then [(5,3),(1,9)] else (if (((k-1)-2)-1) < 1 then [(2,10),(8,6)] else [(1,9),(9,7),(15,3)])))
def tab87 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab88 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,3)] else [(4,4)]) else (if ((k-1)-2) < 1 then [(5,5)] else (if (((k-1)-2)-1) < 1 then [(6,6),(10,0),(0,10)] else [(11,1),(1,11),(7,7)])))
def tab89 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def row8 (b k : Nat) : Costs := (if b < 5 then (if b < 2 then (if b < 1 then (tab80 k) else (tab81 k)) else (if (b-2) < 1 then (tab82 k) else (if ((b-2)-1) < 1 then (tab83 k) else (tab84 k)))) else (if (b-5) < 2 then (if (b-5) < 1 then (tab85 k) else (tab86 k)) else (if ((b-5)-2) < 1 then (tab87 k) else (if (((b-5)-2)-1) < 1 then (tab88 k) else (tab89 k)))))
def tab90 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab91 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(2,4)]) else (if ((k-1)-2) < 1 then [(3,5),(9,1)] else (if (((k-1)-2)-1) < 1 then [(4,6),(10,2)] else [(5,7),(9,1),(3,15)])))
def tab92 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(2,5)]) else (if ((k-1)-2) < 1 then [(3,6),(9,2)] else (if (((k-1)-2)-1) < 1 then [(2,5),(10,3)] else [(3,6),(9,2)])))
def tab93 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(2,6)]) else (if ((k-1)-2) < 1 then [(3,7),(9,3)] else (if (((k-1)-2)-1) < 1 then [(2,6),(10,4)] else [(3,7),(9,3)])))
def tab94 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(2,7)]) else (if ((k-1)-2) < 1 then [(5,0),(3,8)] else (if (((k-1)-2)-1) < 1 then [(2,7),(10,5)] else [(3,8),(9,4)])))
def tab95 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(2,8)]) else (if ((k-1)-2) < 1 then [(5,1),(3,9)] else (if (((k-1)-2)-1) < 1 then [(2,8),(10,6)] else [(3,9),(9,5)])))
def tab96 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab97 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else [(4,2)]) else (if ((k-1)-2) < 1 then [(5,3),(1,9)] else (if (((k-1)-2)-1) < 1 then [(6,4),(2,10)] else [(1,9),(9,7),(15,3)])))
def tab98 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [] else []) else (if ((k-1)-2) < 1 then [] else (if (((k-1)-2)-1) < 1 then [] else [])))
def tab99 (k : Nat) : Costs := (if (k-1) < 2 then (if (k-1) < 1 then [(3,3)] else [(4,4)]) else (if ((k-1)-2) < 1 then [(5,5)] else (if (((k-1)-2)-1) < 1 then [(6,6),(10,0),(0,10)] else [(7,7),(11,1),(1,11)])))
def row9 (b k : Nat) : Costs := (if b < 5 then (if b < 2 then (if b < 1 then (tab90 k) else (tab91 k)) else (if (b-2) < 1 then (tab92 k) else (if ((b-2)-1) < 1 then (tab93 k) else (tab94 k)))) else (if (b-5) < 2 then (if (b-5) < 1 then (tab95 k) else (tab96 k)) else (if ((b-5)-2) < 1 then (tab97 k) else (if (((b-5)-2)-1) < 1 then (tab98 k) else (tab99 k)))))
def cert (q : Tile) : Costs := (if q.a < 5 then (if q.a < 2 then (if q.a < 1 then (row0 q.b q.k) else (row1 q.b q.k)) else (if (q.a-2) < 1 then (row2 q.b q.k) else (if ((q.a-2)-1) < 1 then (row3 q.b q.k) else (row4 q.b q.k)))) else (if (q.a-5) < 2 then (if (q.a-5) < 1 then (row5 q.b q.k) else (row6 q.b q.k)) else (if ((q.a-5)-2) < 1 then (row7 q.b q.k) else (if (((q.a-5)-2)-1) < 1 then (row8 q.b q.k) else (row9 q.b q.k)))))

def covers (q : Tile) (x y : Nat) : Prop :=
  ∃ r ∈ cert q, r.1 ≤ x ∧ r.2 ≤ y
instance (q : Tile) (x y : Nat) : Decidable (covers q x y) := by
  unfold covers; infer_instance
instance (q : Tile) : Decidable (ready q) := by unfold ready; infer_instance
def valid (q : Tile) := q.a < 10 ∧ q.b < 10 ∧ 1 ≤ q.k ∧ q.k ≤ 5
instance (q : Tile) : Decidable (valid q) := by unfold valid; infer_instance

def checkEdge (q : Tile) (r : Nat × Nat) (i : Bool) : Prop :=
  match segment q i with
  | none => True
  | some (u,d) => valid u ∧ covers u (r.1+dx i) (r.2+d)
instance (q : Tile) (r : Nat × Nat) (i : Bool) : Decidable (checkEdge q r i) := by
  unfold checkEdge; split <;> infer_instance

def checkTile (q : Tile) := ∀ r ∈ cert q,
  (ready q → 7 ≤ r.1+r.2 ∧ (6 ≤ r.1 ∨ 6 ≤ r.2)) ∧
  checkEdge q r true ∧ checkEdge q r false
instance (q : Tile) : Decidable (checkTile q) := by unfold checkTile; infer_instance
set_option maxHeartbeats 3000000
set_option maxRecDepth 6000
def digits := List.range 10
def outer := [1,2,3,4,5]
theorem range0 : ∀ b∈digits, ∀ k∈outer, checkTile ⟨0,b,k⟩ := by decide +kernel
theorem range1 : ∀ b∈digits, ∀ k∈outer, checkTile ⟨1,b,k⟩ := by decide +kernel
theorem range2 : ∀ b∈digits, ∀ k∈outer, checkTile ⟨2,b,k⟩ := by decide +kernel
theorem range3 : ∀ b∈digits, ∀ k∈outer, checkTile ⟨3,b,k⟩ := by decide +kernel
theorem range4 : ∀ b∈digits, ∀ k∈outer, checkTile ⟨4,b,k⟩ := by decide +kernel
theorem range5 : ∀ b∈digits, ∀ k∈outer, checkTile ⟨5,b,k⟩ := by decide +kernel
theorem range6 : ∀ b∈digits, ∀ k∈outer, checkTile ⟨6,b,k⟩ := by decide +kernel
theorem range7 : ∀ b∈digits, ∀ k∈outer, checkTile ⟨7,b,k⟩ := by decide +kernel
theorem range8 : ∀ b∈digits, ∀ k∈outer, checkTile ⟨8,b,k⟩ := by decide +kernel
theorem range9 : ∀ b∈digits, ∀ k∈outer, checkTile ⟨9,b,k⟩ := by decide +kernel

variable {q u : Tile} {x y : Nat}
theorem verified (h : valid q) : checkTile q := by
  rcases q with ⟨a,b,k⟩
  simp only [valid] at h
  have db : b∈digits := by simp [digits]; omega
  have dk : k∈outer := by simp [outer]; omega
  have da : a=0 ∨ a=1 ∨ a=2 ∨ a=3 ∨ a=4 ∨ a=5 ∨ a=6 ∨ a=7 ∨ a=8 ∨ a=9 := by omega
  rcases da with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl
  · exact range0 b db k dk
  · exact range1 b db k dk
  · exact range2 b db k dk
  · exact range3 b db k dk
  · exact range4 b db k dk
  · exact range5 b db k dk
  · exact range6 b db k dk
  · exact range7 b db k dk
  · exact range8 b db k dk
  · exact range9 b db k dk

def base : Tile := ⟨2,2,1⟩
theorem lower (h : History base q x y) : valid q ∧ covers q x y := by
  induction h with
  | begin0 => decide +kernel
  | @step q u x y d i _ eq ih =>
    obtain ⟨v,r,mem,hx,hy⟩ := ih
    have both := (verified v r mem).2
    have e : checkEdge q r i := by cases i;exact both.2;exact both.1
    simp only [checkEdge,eq] at e
    obtain ⟨ok,w,m,a,b⟩ := e
    exact ⟨ok,w,m,by omega,by omega⟩

theorem ordinary (h : History base q x y) (exit0 : ready q) :
    7 ≤ x+y ∧ (6 ≤ x ∨ 6 ≤ y) := by
  obtain ⟨ok,r,mem,hx,hy⟩ := lower h
  have := (verified ok r mem).1 exit0
  omega

theorem prepend {s : Tile} {i j : Nat}
    (prior : History base s i j) (tr : History s q x y) :
    History base q (i+x) (j+y) := by
  induction tr with
  | begin0 => exact prior
  | step _ eq ih =>
    rw [← Nat.add_assoc,← Nat.add_assoc]
    exact .step ih eq

theorem corner {s : Tile} (start : s=⟨2,3,1⟩ ∨ s=⟨3,2,1⟩)
    (h : History s q x y) (exit0 : ready q) :
    6 ≤ x+y ∧ (5 ≤ x ∨ 5 ≤ y) := by
  rcases start with rfl|rfl
  · have p : History base ⟨2,3,1⟩ 0 1 := .step (u:=⟨2,3,1⟩) (d:=1) (i:=false) (.begin0 base) rfl
    have := ordinary (prepend p h) exit0
    omega
  · have p : History base ⟨3,2,1⟩ 1 0 := .step (u:=⟨3,2,1⟩) (d:=0) (i:=true) (.begin0 base) rfl
    have := ordinary (prepend p h) exit0
    omega
#print axioms ordinary
#print axioms corner
end GateTraffic
