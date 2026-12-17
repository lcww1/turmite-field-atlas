import TurmiteLean.Parity.Walker

/-!
# Physical walker for a literal turn word

Colours are stored modulo the length of the nonempty word. The old colour selects the
turn before the increment and move. Geometry and turns are those of the parity walker.
-/

namespace TurmiteLean.Highways

structure Word where
  turns : List Rotor
  nonempty : turns ≠ []

structure State where
  cell : Cell
  heading : Side
  symbols : Cell → Nat

def State.read (s : State) : Nat := s.symbols s.cell

/-- What the head sees immediately before a physical step. -/
structure Reading where
  cell : Cell
  heading : Side
  symbol : Nat
  deriving DecidableEq, Repr

def State.observe (s : State) : Reading := ⟨s.cell, s.heading, s.read⟩

def step (w : Word) (s : State) : State :=
  let old := s.read
  let h := Parity.turn (w.turns[old]?.getD .left) s.heading
  { cell := neighbour s.cell h, heading := h,
    symbols := fun c => if c = s.cell then (old+1) % w.turns.length else s.symbols c }

def blank : State := ⟨(0,0), .north, fun _ => 0⟩

def orbit (w : Word) : Nat → State
  | 0 => blank
  | t+1 => step w (orbit w t)

/-- Every stored symbol on a blank orbit is a valid index into the literal word. -/
theorem orbit_symbol_lt (w : Word) (t : Nat) (c : Cell) :
    (orbit w t).symbols c < w.turns.length := by
  have pos : 0 < w.turns.length := List.length_pos_iff.mpr w.nonempty
  induction t with
  | zero => exact pos
  | succ t ih =>
    simp only [orbit, step]
    split
    · exact Nat.mod_lt _ pos
    · exact ih

/-- The four-colour specialization represented by the existing parity walker. -/
def llrr : Word := ⟨[.left, .left, .right, .right], by decide⟩

def ofParity (s : Parity.WalkerState) : State :=
  ⟨s.cell, s.heading, fun c => (s.symbols c).val⟩

/-- One step commutes with forgetting the parity walker's bookkeeping. -/
theorem ofParity_step (s : Parity.WalkerState) :
    ofParity (Parity.step s) = step llrr (ofParity s) := by
  have turns : ∀ a : Fin 4, llrr.turns[a.val]?.getD .left = Parity.rotorOf a := by decide
  have writes : ∀ a : Fin 4, (a+1).val = (a.val+1) % llrr.turns.length := by decide
  simp only [ofParity, Parity.step, Parity.exitSide, step, State.read, turns]
  congr 1
  funext c
  split <;> simp_all

end TurmiteLean.Highways
