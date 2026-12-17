import Signals
import TurmiteLean.Highways.Memory.Remote

/-! An exact 180-degree change of coordinates from the blank Highways orbit.
No memory hypothesis is used to establish the conjugacy. -/
namespace Gate.North
open TurmiteLean TurmiteLean.Highways TurmiteLean.Highways.Memory

def literal : Word :=
  ⟨[.left,.left,.right,.left,.right,.right,.left,.left,.left,.right,
    .left,.left,.left,.left,.left,.left,.left,.left,.left], by decide⟩

theorem mixed : Mixed literal := by
  unfold Mixed
  decide

def rot (z : Cell) : Cell := (-z.1,-z.2)
def vec : Side → Cell
  | .north => (0,-1) | .west => (1,0)
  | .south => (0,1) | .east => (-1,0)

def frame (s : State) : StripMotion.State Nat :=
  ⟨⟨rot s.cell,vec s.heading⟩,fun z=>s.symbols (rot z)⟩

@[simp] theorem twice (z : Cell) : rot (rot z) = z := by simp [rot]
theorem rotEq (z c : Cell) : rot z = c ↔ z = rot c := by
  constructor
  · intro e;rw [←e,twice]
  · intro e;rw [e,twice]

theorem advance (c : Cell) (d : Side) :
    rot (neighbour c d)=StripMotion.add (rot c) (vec d) := by
  cases d <;> apply Prod.ext <;> simp [rot,neighbour,vec,StripMotion.add] <;> omega

theorem turns (a : Nat) (h : a < literal.turns.length) (d : Side) :
    vec (Parity.turn (letter literal a) d) = StripMotion.turn (word.bit a) (vec d) := by
  have finite : ∀ i : Fin 19, ∀ d : Side,
      vec (Parity.turn (letter literal i) d) = StripMotion.turn (word.bit i) (vec d) := by
    have all : ∀ i : Fin 19, ∀ j : Fin 4,
        vec (Parity.turn (letter literal i) (Side.enumeration.invFun j)) =
          StripMotion.turn (word.bit i) (vec (Side.enumeration.invFun j)) := by
      decide +kernel
    intro i u
    cases u
    · exact all i 0
    · exact all i 1
    · exact all i 2
    · exact all i 3
  exact finite ⟨a,h⟩ d

theorem commute (s : State) (valid : Valid literal s) :
    frame (step literal s) = StripMotion.step rule (frame s) := by
  have h := turns s.read (valid s.cell) s.heading
  unfold letter State.read at h
  simp only [frame,step,State.read,StripMotion.step,rule,StripMotion.Word.physical,twice,advance,h]
  congr 1
  funext z
  simp only [StripMotion.write,rotEq]
  rfl

theorem orbitFrame (t : Nat) : actual t = frame (orbit literal t) := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [actual_next,ih,orbit,commute _ (orbit_symbol_lt literal t)]

theorem position (t : Nat) : pos literal blank t = rot (location t) := by
  unfold pos location
  rw [walk_blank,orbitFrame]
  simp [frame]

theorem colour (t : Nat) : Memory.old literal blank t = Gate.old t := by
  unfold Memory.old Gate.old location
  rw [walk_blank,orbitFrame]
  simp [frame,State.read]

theorem longAt (D b : Nat) : LongRead literal blank D b ↔ farRead D b := by
  simp only [LongRead,farRead,colour,position,Ne,rotEq,twice]

theorem finiteRadius (cs : List Cell) : ∃ R : Nat, ∀ z ∈ cs, -z.1 ≤ (R : Int) := by
  induction cs with
  | nil => exact ⟨0,by simp⟩
  | cons c cs ih =>
    obtain ⟨r,h⟩:=ih
    refine ⟨r+c.1.natAbs,?_⟩
    intro z hz
    rcases List.mem_cons.mp hz with eq|inTail
    · subst z; omega
    · have := h z inTail; omega

/-- Explicit witnesses in the north-facing physical Memory model. -/
theorem remote (e : Exterior) (out : ExitAtBottom e) (tag : markers e)
    (D N : Nat) (cs : List Cell) : Remote literal blank D N cs := by
  obtain ⟨R,small⟩:=finiteRadius cs
  obtain ⟨n,t,d,ht,_,both⟩:=far e out tag D N R
  obtain ⟨large,gap,⟨a,b,c,g,f⟩,_⟩:=both 3 (by decide) (by decide)
  refine ⟨t+3,t+d-6+3,by omega,gap,?_⟩
  simp only [position,colour,a,b,c,g,ne_eq,rotEq,twice]
  refine ⟨?_,trivial,by decide,rfl,?_⟩
  · intro hin
    have bound:=small _ hin
    simp only [rot] at bound
    omega
  · intro j hj hk
    exact f j hj hk

theorem conditional (e : Exterior) (out : ExitAtBottom e) (tag : markers e) :
    ¬ Highway literal blank :=
  (nonhighway_iff_remote mixed (valid_blank literal) paint_blank).mpr (remote e out tag)

#print axioms orbitFrame
#print axioms longAt
#print axioms remote
#print axioms conditional
end Gate.North
