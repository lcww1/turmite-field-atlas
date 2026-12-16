import TurmiteLean.Highways.SingleRight.LiteralTick

/-!
# Finite comparisons for first positions, headings and old colours

For each observable record equality at every clock from its proposed
onset and inequality at the single preceding clock. The observation
interval must subsequently be extended by a highway theorem.
-/
namespace TurmiteLean.Highways.SingleRight.KernelMachine.Literal

structure Gates where
  position : Nat
  heading : Nat
  symbol : Nat

def Gate (cut t : Nat) (P : Prop) := (cut ≤ t → P) ∧ (cut = t+1 → ¬ P)

def test (cut t : Nat) (b : Bool) :=
  if cut ≤ t then b else if cut = t+1 then !b else true

theorem test_ok {cut t : Nat} {P : Prop} [Decidable P] (h : test cut t (decide P) = true) :
    Gate cut t P := by
  simp only [test] at h
  split at h
  · exact ⟨fun _ => of_decide_eq_true h,fun he => by omega⟩
  split at h
  · exact ⟨fun _ => by omega,fun _ => (by intro hp; simp [hp] at h)⟩
  · exact ⟨fun _ => by omega,fun _ => by omega⟩

structure AtGates (g : Gates) (d : Cell) (t : Nat) (a b : State) : Prop where
  positions : Gate g.position t (b.cell = shift a.cell d)
  headings : Gate g.heading t (b.heading = a.heading)
  reads : Gate g.symbol t (b.read = a.read)

def pairOK (m o : Nat) (g : Gates) (d : Cell) (a b : Grid) : Bool :=
  test g.position a.clock (decide (corner b o b.h = shift (corner a o a.h) d)) &&
  test g.heading a.clock (decide (b.h = a.h)) &&
  test g.symbol a.clock (decide (Compression.colour m (view m b).a =
                                  Compression.colour m (view m a).a))

variable {m o p : Nat} {g : Gates} {d : Cell} {a b : Grid}

theorem pair_sound (ha : Exact m o a) (hb : Exact m o b) (lag : b.clock = a.clock + p)
    (testPassed : pairOK m o g d a b = true) :
    AtGates g d a.clock (orbit (word m) a.clock) (orbit (word m) (a.clock+p)) := by
  rw [← lag,ha.orbit_eq,hb.orbit_eq]
  simp only [pairOK,Bool.and_eq_true] at testPassed
  refine ⟨?_,?_,?_⟩
  · exact test_ok (P := corner b o b.h = shift (corner a o a.h) d) testPassed.1.1
  · exact test_ok (P := b.h = a.h) testPassed.1.2
  · rw [head_read,head_read]
    exact test_ok testPassed.2

def verify (m o : Nat) (g : Gates) (d : Cell) : Nat → Grid → Grid → Bool
  | 0,_,_ => true
  | i+1,x,y =>
    let a' := tick m x
    let b' := tick m y
    a'.ok && b'.ok && pairOK m o g d x y && verify m o g d i a' b'

theorem verify_sound (hm : m+1 < 4096) (ha : Exact m o a) (hb : Exact m o b)
    (lag : b.clock = a.clock+p) (len : Nat) (h : verify m o g d len a b = true) :
    ∀ t, a.clock ≤ t → t < a.clock+len →
      AtGates g d t (orbit (word m) t) (orbit (word m) (t+p)) := by
  induction len generalizing a b with
  | zero => intro t; omega
  | succ i ih =>
    simp only [verify,Bool.and_eq_true] at h
    intro t lo hi
    by_cases e : a.clock = t
    · subst t; exact pair_sound ha hb lag h.1.2
    · apply ih (exact_tick ha hm h.1.1.1) (exact_tick hb hm h.1.1.2)
        (by rw [clock,clock,lag]; omega) h.2
      · rw [clock]; omega
      · rw [clock]; omega

/-- One physical interval starting from a single exact grid. -/
theorem interval (hm : m+1 < 4096) (ha : Exact m o a)
    (len : Nat) (guard : (ticks m p a).ok = true)
    (h : verify m o g d len a (ticks m p a) = true) :
    ∀ t, a.clock ≤ t → t < a.clock+len →
      AtGates g d t (orbit (word m) t) (orbit (word m) (t+p)) :=
  verify_sound hm ha (exact_ticks ha hm p guard) (ticks_clock _ _ _) len h

end TurmiteLean.Highways.SingleRight.KernelMachine.Literal
