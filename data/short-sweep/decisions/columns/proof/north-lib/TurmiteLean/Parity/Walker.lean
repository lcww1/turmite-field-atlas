import TurmiteLean.Parity.Lap

/-!
# The actual L²R² walker

The genuine one-step rule of THEOREM.md Step 1: read the symbol at the current cell, turn left or right
according to its rotor, increment that symbol modulo 4, and move one cell in the new heading. A state carries
the symbol field, the head (cell and heading), the visited set and the abstract physical-edge counters;
`step` is the rule and `run` its finite iteration. Nothing here refers to `lapSymbols`, `visitCount`, the
frozen itinerary or any lap witness.

Headings are the four `Side`s read as directions of motion (`north` = +x₂). The walker that moves with
heading `h` leaves its cell through the side `h` and enters the next cell through `h.opposite`, so the head
`(c, h)` is represented by the incoming half-edge `⟨c, h.opposite⟩` (`incoming`); the initial head `(0, N)`
of THEOREM.md is the incoming half-edge `axisEdge = ⟨(0, 0), south⟩`. On the arrival class (the incoming side
is an entry side of its cell's checkerboard colour) the turn rule is the existing tile pairing: `turn_eq_mate`.
`incoming_step` then shows one actual step is the existing frozen step `Q = cross ∘ internal` of the current
symbols' tiling, and `arrival_step` that the arrival class is preserved.

Visitedness: the cell at which a step is taken becomes visited. Counters: the move of a step crosses the
physical edge between the current cell and the next; both half-edge representatives of that edge are
incremented (`step_crossConsistent` preserves cross-consistency). The initial incoming axis edge is never
counted as a crossing at time zero.
-/

namespace TurmiteLean.Parity

/-- Turning left: north → west → south → east → north. -/
def turnLeft : Side → Side
  | .north => .west | .west => .south | .south => .east | .east => .north

/-- Turning right: north → east → south → west → north. -/
def turnRight : Side → Side
  | .north => .east | .east => .south | .south => .west | .west => .north

/-- The turn of a rotor. -/
def turn : Rotor → Side → Side
  | .left, h => turnLeft h
  | .right, h => turnRight h

/-- The walker's state: symbols, head (cell and heading), visited set, physical-edge counters. -/
structure WalkerState where
  symbols : SymbolField
  cell : Cell
  heading : Side
  visited : Cell → Bool
  counters : Counters

/-- The exit side of the next step: the current symbol's rotor turns the current heading. -/
def exitSide (w : WalkerState) : Side := turn (rotorOf (w.symbols w.cell)) w.heading

/-- The genuine step: read, turn, increment modulo 4, move; the current cell becomes visited; the physical
edge crossed by the move is counted on both of its half-edge representatives. -/
def step (w : WalkerState) : WalkerState where
  symbols := fun c => if c = w.cell then w.symbols c + 1 else w.symbols c
  cell := neighbour w.cell (exitSide w)
  heading := exitSide w
  visited := fun c => w.visited c || decide (c = w.cell)
  counters := fun p => w.counters p +
    if p = ⟨w.cell, exitSide w⟩ ∨ p = cross ⟨w.cell, exitSide w⟩ then 1 else 0

/-- Finite execution. -/
def run : Nat → WalkerState → WalkerState
  | 0, w => w
  | n + 1, w => step (run n w)

@[simp] theorem run_zero (w : WalkerState) : run 0 w = w := rfl
@[simp] theorem run_succ (n : Nat) (w : WalkerState) : run (n + 1) w = step (run n w) := rfl

/-- The initial state: symbols `σ`, head (0, N), visited set `V`, counters `t`. -/
def initial (σ : SymbolField) (V : Cell → Bool) (t : Counters) : WalkerState :=
  ⟨σ, (0, 0), .north, V, t⟩

/-- The head as an incoming half-edge: the side through which the walker entered its cell. -/
def incoming (w : WalkerState) : LatticeHalfEdge := ⟨w.cell, w.heading.opposite⟩

theorem incoming_initial (σ : SymbolField) (V : Cell → Bool) (t : Counters) :
    incoming (initial σ V t) = axisEdge := rfl

/-- The head is at the origin heading north. -/
def AtOrigin (w : WalkerState) : Prop := w.cell = (0, 0) ∧ w.heading = .north

theorem atOrigin_iff (w : WalkerState) : AtOrigin w ↔ incoming w = axisEdge := by
  constructor
  · rintro ⟨hc, hh⟩
    unfold incoming axisEdge
    rw [hc, hh]
    rfl
  · intro h
    have hc : w.cell = (0, 0) := congrArg HalfEdge.cell h
    have hs : w.heading.opposite = Side.south := congrArg HalfEdge.side h
    refine ⟨hc, ?_⟩
    have := congrArg Side.opposite hs
    rw [Side.opposite_involutive] at this
    exact this

/-- On the arrival class the turn rule is the existing tile pairing (THEOREM.md Step 2's table). -/
theorem turn_eq_mate (odd : Bool) (r : Rotor) (h : Side) (hin : entryB odd h.opposite = true) :
    turn r h = (Tile.ofRotor odd r).mate h.opposite := by
  cases odd <;> cases r <;> cases h <;> revert hin <;> decide

/-- The arrival class: the incoming side is an entry side of the cell's checkerboard colour. -/
def Arrival (w : WalkerState) : Prop := entryB (oddColour w.cell) w.heading.opposite = true

theorem arrival_iff_isEntry (w : WalkerState) :
    Arrival w ↔ TruchetOrientation.isEntry (incoming w) = true := by
  unfold Arrival incoming
  rw [isEntry_eq]

theorem arrival_initial (σ : SymbolField) (V : Cell → Bool) (t : Counters) :
    Arrival (initial σ V t) := by
  show entryB (oddColour (0, 0)) Side.north.opposite = true
  decide

/-- The exit half-edge of a step is the tile mate of the incoming half-edge in the current tiling. -/
theorem exit_eq_internal (w : WalkerState) (hw : Arrival w) :
    (⟨w.cell, exitSide w⟩ : LatticeHalfEdge) = (tiling w.symbols).internal (incoming w) := by
  show (⟨w.cell, turn (rotorOf (w.symbols w.cell)) w.heading⟩ : LatticeHalfEdge) =
    ⟨w.cell, (tiling w.symbols w.cell).mate w.heading.opposite⟩
  rw [tiling_apply, turn_eq_mate (oddColour w.cell) (rotorOf (w.symbols w.cell)) w.heading hw]

/-- One actual step is the frozen step `Q = cross ∘ internal` of the current symbols' tiling. -/
theorem incoming_step (w : WalkerState) (hw : Arrival w) :
    incoming (step w) = (tiling w.symbols).curveGraph.Q (incoming w) := by
  show cross ⟨w.cell, exitSide w⟩ = cross ((tiling w.symbols).internal (incoming w))
  rw [exit_eq_internal w hw]

theorem arrival_step (w : WalkerState) (hw : Arrival w) : Arrival (step w) := by
  have hw' := hw
  rw [arrival_iff_isEntry] at hw' ⊢
  rw [incoming_step w hw]
  show TruchetOrientation.isEntry (cross ((tiling w.symbols).internal (incoming w))) = true
  rw [TruchetOrientation.cross_entry, TruchetOrientation.internal_entry, hw']
  rfl

theorem arrival_run (n : Nat) (w : WalkerState) (hw : Arrival w) : Arrival (run n w) := by
  induction n with
  | zero => exact hw
  | succ n ih => exact arrival_step _ ih

/-- Cross-consistency of counters: both representatives of a physical edge carry the same count. -/
def CrossConsistent (t : Counters) : Prop := ∀ p, t (cross p) = t p

theorem cross_injective {p q : LatticeHalfEdge} (h : cross p = cross q) : p = q := by
  have := congrArg cross h
  simpa using this

theorem step_crossConsistent (w : WalkerState) (h : CrossConsistent w.counters) :
    CrossConsistent (step w).counters := by
  intro p
  show w.counters (cross p) + (if cross p = ⟨w.cell, exitSide w⟩ ∨ cross p = cross ⟨w.cell, exitSide w⟩
      then 1 else 0) =
    w.counters p + (if p = ⟨w.cell, exitSide w⟩ ∨ p = cross ⟨w.cell, exitSide w⟩ then 1 else 0)
  rw [h p]
  have key : (cross p = ⟨w.cell, exitSide w⟩ ∨ cross p = cross ⟨w.cell, exitSide w⟩) ↔
      (p = ⟨w.cell, exitSide w⟩ ∨ p = cross ⟨w.cell, exitSide w⟩) := by
    constructor
    · rintro (h1 | h1)
      · exact Or.inr (by rw [← h1, cross_involutive])
      · exact Or.inl (cross_injective h1)
    · rintro (h1 | h1)
      · exact Or.inr (by rw [h1])
      · exact Or.inl (by rw [h1, cross_involutive])
  simp only [key]

theorem run_crossConsistent (n : Nat) (w : WalkerState) (h : CrossConsistent w.counters) :
    CrossConsistent (run n w).counters := by
  induction n with
  | zero => exact h
  | succ n ih => exact step_crossConsistent _ ih

end TurmiteLean.Parity
