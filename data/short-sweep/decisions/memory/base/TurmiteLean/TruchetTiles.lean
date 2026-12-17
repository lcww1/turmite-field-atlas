import TurmiteLean.Lattice

namespace TurmiteLean
inductive Tile where
  | neSw | nwSe
  deriving DecidableEq, Repr
inductive Corner where
  | northEast | southEast | southWest | northWest
  deriving DecidableEq, Repr
inductive Rotor where
  | left | right
  deriving DecidableEq, Repr

namespace Tile
def mate : Tile → Side → Side
  | .neSw, .north => .east | .neSw, .east => .north
  | .neSw, .south => .west | .neSw, .west => .south
  | .nwSe, .north => .west | .nwSe, .west => .north
  | .nwSe, .south => .east | .nwSe, .east => .south
def switch : Tile → Tile | .neSw => .nwSe | .nwSe => .neSw
@[simp] theorem mate_involutive (t : Tile) (s : Side) : t.mate (t.mate s) = s := by cases t <;> cases s <;> rfl
theorem mate_ne (t : Tile) (s : Side) : t.mate s ≠ s := by cases t <;> cases s <;> decide
def matching (t : Tile) : PerfectMatching Side := ⟨t.mate, t.mate_involutive, t.mate_ne⟩
theorem unique_partner (t : Tile) (s : Side) :
    ∃ r, t.mate s = r ∧ ∀ r', t.mate s = r' → r' = r :=
  ⟨t.mate s, rfl, fun _ h => h.symm⟩
@[simp] theorem switch_involutive (t : Tile) : t.switch.switch = t := by cases t <;> rfl
theorem switch_distinct (t : Tile) : t.switch ≠ t := by cases t <;> decide
theorem pairings_distinct (s : Side) : Tile.neSw.mate s ≠ Tile.nwSe.mate s := by cases s <;> decide
theorem switch_partner_distinct (t : Tile) (s : Side) : t.switch.mate s ≠ t.mate s := by cases t <;> cases s <;> decide
theorem noncrossing_partner (t : Tile) (s : Side) : t.mate s ≠ s.opposite := by cases t <;> cases s <;> decide
/-- The corner about which the physical quarter-arc turns. -/
def corner : Tile → Side → Corner
  | .neSw, .north | .neSw, .east => .northEast
  | .neSw, .south | .neSw, .west => .southWest
  | .nwSe, .north | .nwSe, .west => .northWest
  | .nwSe, .south | .nwSe, .east => .southEast
theorem partner_same_corner (t : Tile) (s : Side) : t.corner (t.mate s) = t.corner s := by cases t <;> cases s <;> rfl
/-- Exact checkerboard-twisted rotor table from THEOREM.md Step 2. -/
def ofRotor (oddColour : Bool) : Rotor → Tile
  | .left => if oddColour then .nwSe else .neSw
  | .right => if oddColour then .neSw else .nwSe
def switchRotor : Rotor → Rotor | .left => .right | .right => .left
theorem rotor_switch_table (colour : Bool) (r : Rotor) :
    ofRotor colour (switchRotor r) = (ofRotor colour r).switch := by cases colour <;> cases r <;> rfl
end Tile

def oddColour (c : Cell) : Bool := (c.1+c.2)%2 = 1
def Configuration := Cell → Tile
def rotorConfiguration (r : Cell → Rotor) : Configuration := fun c => Tile.ofRotor (oddColour c) (r c)
end TurmiteLean
