import GateBridge

/-! A local contract in the upper pocket. Coordinates are relative to (x,0).
Only the entries into the eight-cell rectangle are supplied. Segment lengths,
the inside walks, exits, and six inherited colours are computed. -/
namespace Gate.Ports
open StripGeometry StripMotion

inductive Phase where
  | even | evenAfter | odd | oddAfter
  deriving DecidableEq, Repr
open Phase

def Box (z : Cell) : Prop := -7 ≤ z.1 ∧ z.1 ≤ -4 ∧ -3 ≤ z.2 ∧ z.2 ≤ -2
instance (z : Cell) : Decidable (Box z) := by unfold Box; infer_instance
def inside (v y : Cell) : Prop := ∃ z, Box z ∧ y = add z v

/-- Upper row first, increasing horizontal coordinate within a row. -/
def seed (p : Phase) (z : Cell) : Nat :=
  if z.2 == -2 then
    if z.1 == -7 then (match p with | evenAfter => 11 | oddAfter => 13 | _ => 10)
    else if z.1 == -6 then (match p with | odd => 8 | oddAfter => 10 | _ => 6)
    else if z.1 == -5 then (if p == oddAfter then 4 else 5)
    else 4
  else
    if z.1 == -7 then (match p with | odd | oddAfter => 12 | _ => 10)
    else if z.1 == -6 then 8 else if z.1 == -5 then 5 else 4

structure Trip where
  start : Pose
  exits : Pose
  length : Nat

def down (x : Int) : Pose := ⟨(x,-2),(0,-1)⟩
def fromBelow (x : Int) : Pose := ⟨(x,-3),(0,1)⟩
def bottom (x : Int) : Pose := ⟨(x,-4),(0,-1)⟩
def up (x : Int) : Pose := ⟨(x,-1),(0,1)⟩

def west : Trip := ⟨⟨(-7,-2),(1,0)⟩, up (-7), 1⟩

def evenTrips (k : Nat) (long : Bool) : List Trip :=
  List.replicate k west ++
  [⟨down (-6),bottom (-6),4⟩,⟨fromBelow (-5),up (-5),12⟩] ++
  (if long then
    [⟨down (-6),up (-5),2⟩,⟨down (-6),up (-5),2⟩,⟨down (-6),bottom (-4),4⟩]
   else [⟨down (-4),bottom (-4),4⟩])

def oddTrips (after : Bool) : List Trip :=
 (if after then [⟨down (-5),bottom (-5),4⟩]
  else [⟨down (-7),up (-6),2⟩,⟨down (-7),bottom (-5),4⟩]) ++
  [⟨fromBelow (-6),bottom (-5),6⟩]

inductive Protocol : Phase → List Trip → Phase → Prop where
 | ordinary (k : Nat) (small : k ≤ 9) (r : Bool) :
    Protocol even (evenTrips k r) (if r then oddAfter else odd)
 | late (k : Nat) (small : k ≤ 8) (r : Bool) :
    Protocol evenAfter (evenTrips k r) (if r then oddAfter else odd)
 | pair : Protocol odd (oddTrips false) even
 | singleEntry : Protocol oddAfter (oddTrips true) evenAfter

/-- A true first exit. Each step before the reported exit is in the box. -/
def scan (o : Pose) : Nat → State Nat → Bool
  | 0,s => decide (s.head=o) && !decide (Box s.head.loc)
  | n+1,s => decide (Box s.head.loc) && scan o n (step rule s)

def localRun (a : Trip) (b : Board Nat) := run rule ⟨a.start,b⟩ a.length

def cells : List Cell := [(-7,-2),(-6,-2),(-5,-2),(-4,-2),
                           (-7,-3),(-6,-3),(-5,-3),(-4,-3)]

def replenish (b : Board Nat) (z : Cell) := if z.1 = -4 then 4 else b (add z (1,0))
def check (p : Phase) : List Trip → Board Nat → Bool
 | [], b => cells.all fun z => (replenish b z == seed p z)
 | a::as, b => scan a.exits a.length ⟨a.start,b⟩ &&
               check p as (localRun a b).tape

set_option maxHeartbeats 16000000 in
set_option maxRecDepth 10000 in
theorem checked {p as p'} (e : Protocol p as p') : check p' as (seed p) = true := by
  cases e with
  | ordinary k h r =>
    have hk : k=0 ∨ k=1 ∨ k=2 ∨ k=3 ∨ k=4 ∨ k=5 ∨ k=6 ∨ k=7 ∨ k=8 ∨ k=9 := by omega
    rcases hk with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;> cases r <;> decide +kernel
  | late k h r =>
    have hk : k=0 ∨ k=1 ∨ k=2 ∨ k=3 ∨ k=4 ∨ k=5 ∨ k=6 ∨ k=7 ∨ k=8 := by omega
    rcases hk with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;> cases r <;> decide +kernel
  | pair => decide +kernel
  | singleEntry => decide +kernel

def target (r : Bool) := if r then oddAfter else odd

/- These are the exact cutoffs for the two fixed script shapes.
Ten and eleven west arrivals make the prescribed ascent return too soon at a
different column. At twelve, a west arrival itself no longer exits north.
The shifted state reaches the same obstructions one arrival earlier. -/
set_option maxHeartbeats 12000000 in
set_option maxRecDepth 12000 in
theorem sharpEven (k : Nat) (r : Bool) :
    check (target r) (evenTrips k r) (seed even) = true ↔ k ≤ 9 := by
  refine ⟨?_,fun small => checked (Protocol.ordinary k small r)⟩
  intro pass
  apply Classical.byContradiction; intro bad
  have casesK : k=10 ∨ k=11 ∨ k=(k-12)+12 := by omega
  have fail : check (target r) (evenTrips k r) (seed even) = false := by
    rcases casesK with rfl|rfl|hk
    · cases r <;> decide +kernel
    · cases r <;> decide +kernel
    · rw [hk]; rfl
  simp [fail] at pass

set_option maxHeartbeats 12000000 in
set_option maxRecDepth 12000 in
theorem sharpAfter (k : Nat) (r : Bool) :
    check (target r) (evenTrips k r) (seed evenAfter) = true ↔ k ≤ 8 := by
  refine ⟨?_,fun small => checked (Protocol.late k small r)⟩
  intro pass
  apply Classical.byContradiction; intro bad
  have casesK : k=9 ∨ k=10 ∨ k=(k-11)+11 := by omega
  have fail : check (target r) (evenTrips k r) (seed evenAfter) = false := by
    rcases casesK with rfl|rfl|hk
    · cases r <;> decide +kernel
    · cases r <;> decide +kernel
    · rw [hk]; rfl
  simp [fail] at pass

#print axioms sharpEven
#print axioms sharpAfter
end Gate.Ports
