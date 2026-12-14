import Main
import Twelve
/-!
Exact two-lap clocks and poses conditional only on the stated finite-band
entrance. Blank ancestry of the numerical examples is separate.
-/
namespace StripMotion
open StripGeometry

def time (d s a b n : Nat) := n*(d+s*(a+b))+s*(n*(n-1))

theorem advance (d s a b n : Nat) :
    time d s a b (n+1) = time d s a b n + (d+s*((a+n)+(b+n))) := by
  cases n with
  | zero => simp [time]
  | succ n =>
    simp only [time,Nat.add_sub_cancel]
    grind

variable {p : Plan} {w : Word}
theorem at_join (f : Certificate p (raw w.cyclic))
    {d s : Nat} (len : ∀ a b, f.duration a b=d+s*(a+b))
    (a b : Nat) {start : State Nat} (h : f.Ready a b start) (n : Nat) :
    (run w.physical (w.project start) (time d s a b n)).head =
    f.entrance.head.shift (f.corner.shift p (a+n) (b+n)) := by
  have eq : time d s a b n=f.clock a b n := by
    induction n with
    | zero => simp [time,Certificate.clock]
    | succ n ih => rw [advance,Certificate.clock,ih,len]
  rw [eq,←Word.run_project]
  exact (f.iterate a b start h n).1.1

theorem east_join (h : East.Compatible w) (a b : Nat) {start : State Nat}
    (e : (East.witness h).Ready a b start) (n : Nat) :
    (run w.physical (w.project start) (time 980 96 a b n)).head =
    (East.witness h).entrance.head.shift (NW.shift East.layout (a+n) (b+n)) :=
  at_join (East.witness h) East.duration a b e n

theorem twelve_join (h : Twelve.Compatible w) (a b : Nat) {start : State Nat}
    (e : (Twelve.witness h).Ready a b start) (n : Nat) :
    (run w.physical (w.project start) (time 2828 64 a b n)).head =
    (Twelve.witness h).entrance.head.shift (NW.shift Twelve.layout (a+n) (b+n)) :=
  at_join (Twelve.witness h) Twelve.duration a b e n

theorem sixteen_join (h : Sixteen.Compatible w) (a b : Nat) {start : State Nat}
    (e : (Sixteen.witness h).Ready a b start) (n : Nat) :
    (run w.physical (w.project start) (time 2012 64 a b n)).head =
    (Sixteen.witness h).entrance.head.shift (NW.shift Sixteen.layout (a+n) (b+n)) :=
  at_join (Sixteen.witness h) Sixteen.duration a b e n

end StripMotion
#print axioms StripMotion.east_join
#print axioms StripMotion.twelve_join
#print axioms StripMotion.sixteen_join
