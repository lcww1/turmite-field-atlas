import TurmiteLean.TruchetOrientation

/-!
# Parity certificates — symbols, parities, rotors and entry sides

Representation choices (recorded for the correspondence report):

* a symbol is `Fin 4` (the L²R² alphabet ℤ/4 of THEOREM.md Step 1) and a symbol field is `Cell → Fin 4`;
* a parity is `Fin 2`, with `parity a = a.val % 2`;
* the rotor of a symbol is `left` for the symbols 0, 1 and `right` for 2, 3 (THEOREM.md: rotor L iff σ mod 4 < 2);
* the frozen tiling of a symbol field is the existing `rotorConfiguration` through `Tile.ofRotor`, THEOREM.md
  Step 2's checkerboard-twisted table: the tile at a cell is a function of its rotor and its checkerboard
  colour `oddColour`, never of the symbol's parity;
* entry sides follow the existing `TruchetOrientation.isEntry`: the horizontal sides (north/south) at an
  even cell and the vertical sides (east/west) at an odd cell; `entryB` restates it by colour and
  `isEntry_eq` proves the correspondence.

No new graph is introduced: curves are the existing `Configuration.curveGraph` components of the tiling.
-/

namespace TurmiteLean.Parity

/-- A symbol modulo 4. -/
abbrev Symbol := Fin 4
/-- A symbol field on the whole lattice. -/
abbrev SymbolField := Cell → Symbol
/-- A parity modulo 2. -/
abbrev Parity := Fin 2

/-- The parity of a symbol. -/
def parity (a : Symbol) : Parity := ⟨a.val % 2, Nat.mod_lt _ (by decide)⟩

/-- The rotor of a symbol: `left` on the block {0, 1}, `right` on the block {2, 3}. -/
def rotorOf (a : Symbol) : Rotor := if a.val < 2 then .left else .right

/-- The frozen tiling of a symbol field (THEOREM.md Step 2, through the existing rotor table). -/
def tiling (σ : SymbolField) : Configuration := rotorConfiguration (fun c => rotorOf (σ c))

theorem tiling_apply (σ : SymbolField) (c : Cell) :
    tiling σ c = Tile.ofRotor (oddColour c) (rotorOf (σ c)) := rfl

/-- A visit count reduced to a symbol increment modulo 4. -/
def increment (n : Nat) : Symbol := ⟨n % 4, Nat.mod_lt _ (by decide)⟩

theorem parity_add (a b : Symbol) : parity (a + b) = parity a + parity b := by
  revert a b; decide

theorem add_increment_zero (a : Symbol) : a + increment 0 = a := by
  revert a; decide

theorem parity_increment_one : parity (increment 1) = 1 := by decide
theorem parity_increment_two : parity (increment 2) = 0 := by decide

theorem rotorOf_add_two (a : Symbol) :
    rotorOf (a + increment 2) = Tile.switchRotor (rotorOf a) := by
  revert a; decide

theorem rotorOf_add_one (a : Symbol) :
    rotorOf (a + increment 1) =
      if parity a = 1 then Tile.switchRotor (rotorOf a) else rotorOf a := by
  revert a; decide

theorem switchRotor_ne (r : Rotor) : Tile.switchRotor r ≠ r := by cases r <;> decide

theorem rotor_ne_iff_switch (r r' : Rotor) : r' ≠ r ↔ r' = Tile.switchRotor r := by
  cases r <;> cases r' <;> decide

theorem parity_add_comm (a b : Parity) : a + b = b + a := by
  revert a b; decide

theorem parity_cases (a : Parity) : a = 0 ∨ a = 1 := by
  revert a; decide

/-- Entry test by checkerboard colour, restating `TruchetOrientation.isEntry`. -/
def entryB (odd : Bool) : Side → Bool
  | .north | .south => !odd
  | .east | .west => odd

theorem isEntry_eq (x : Cell) (s : Side) :
    TruchetOrientation.isEntry ⟨x, s⟩ = entryB (oddColour x) s := by
  cases s <;> rfl

/-- The two entry sides of a cell of the given checkerboard colour. -/
def entryPair (odd : Bool) : Side × Side := if odd then (.east, .west) else (.north, .south)

/-- The entry side lying on the same tile arc as `s`. -/
def arcEntry (odd : Bool) (t : Tile) (s : Side) : Side := if entryB odd s then s else t.mate s

theorem entryPair_fst_entry (odd : Bool) : entryB odd (entryPair odd).1 = true := by
  cases odd <;> decide
theorem entryPair_snd_entry (odd : Bool) : entryB odd (entryPair odd).2 = true := by
  cases odd <;> decide
theorem entryPair_ne (odd : Bool) : (entryPair odd).1 ≠ (entryPair odd).2 := by
  cases odd <;> decide

theorem entry_iff_pair (odd : Bool) (s : Side) :
    entryB odd s = true ↔ s = (entryPair odd).1 ∨ s = (entryPair odd).2 := by
  cases odd <;> cases s <;> decide

theorem arcEntry_entry (odd : Bool) (t : Tile) (s : Side) : entryB odd (arcEntry odd t s) = true := by
  cases odd <;> cases t <;> cases s <;> decide

theorem arcEntry_mem (odd : Bool) (t : Tile) (s : Side) :
    arcEntry odd t s = s ∨ arcEntry odd t s = t.mate s := by
  cases odd <;> cases t <;> cases s <;> decide

/-- Each tile arc carries exactly one entry side: the arc of an entry side is its own. -/
theorem arcEntry_of_entry (odd : Bool) (t : Tile) (s : Side) (h : entryB odd s = true) :
    arcEntry odd t s = s := by
  cases odd <;> cases t <;> cases s <;> revert h <;> decide

/-- The two entry sides lie on different arcs. -/
theorem entryPair_different_arcs (odd : Bool) (t : Tile) :
    t.mate (entryPair odd).1 ≠ (entryPair odd).2 := by
  cases odd <;> cases t <;> decide

/-- Two sides on different arcs have entry representatives forming the entry pair, in one of the
two orders. -/
theorem arcEntry_pair (odd : Bool) (t : Tile) (s u : Side) (hu : u ≠ s) (hm : u ≠ t.mate s) :
    (arcEntry odd t s = (entryPair odd).1 ∧ arcEntry odd t u = (entryPair odd).2) ∨
    (arcEntry odd t s = (entryPair odd).2 ∧ arcEntry odd t u = (entryPair odd).1) := by
  cases odd <;> cases t <;> cases s <;> cases u <;> revert hu hm <;> decide

end TurmiteLean.Parity
