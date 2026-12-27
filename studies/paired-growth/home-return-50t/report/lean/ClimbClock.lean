import Bypass
/- The time cost of every southward detour is exact, even if a trip
   revisits the interior or takes much longer than the four-move bypass. -/
namespace ClimbClock
open West Flow Paint Axis Bands Shield Rim Passage WestGate FirstSegment Bypass

def south (s : State) : Nat → Nat
  | 0 => 0
  | i+1 => south s i + if (walk s (i+1)).2.2.2 = 2 then 1 else 0

theorem localTime (p : Pose) (h : legal p) (c : Nat) :
    let q := nextPose p c
    (1:Int) + ↑(p.2.2%2) = 2*(q.2.1-p.2.1)
      + 4*(if q.2.2=2 then 1 else 0) + ↑(q.2.2%2) := by
  rcases p with ⟨x,y,d⟩
  simp only [legal] at h
  have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  rcases hd with rfl|rfl|rfl|rfl <;>
    by_cases t : 1 ≤ c ∧ c ≤ 4 <;> simp [nextPose,t] <;> omega

theorem clock {s : State} (ok : legal s.2) (n : Nat) :
    legal (walk s n).2 ∧
    (n:Int) + ↑(s.2.2.2%2) = 2*((walk s n).2.2.1-s.2.2.1)
      + 4*↑(south s n) + ↑((walk s n).2.2.2%2) := by
  induction n with
  | zero => simp [walk,south,ok]
  | succ n ih =>
    have relation := localTime _ ih.1 (val (walk s n).1 (walk s n).2)
    change (1:Int) + ↑((walk s n).2.2.2%2) = 2*((walk s (n+1)).2.2.1-(walk s n).2.2.1)
      + 4*(if (walk s (n+1)).2.2.2=2 then 1 else 0) + ↑((walk s (n+1)).2.2.2%2) at relation
    refine ⟨valid _ _ ih.1,?_⟩
    rw [south]
    split <;> split at relation <;> omega

theorem fromGate {s : State} {k n : Nat} (h : k<38) (start : s.2=west k)
    (finish : (walk s n).2=(-56,76,0)) :
    n=151-4*k+4*south s n ∧ (n=151-4*k ↔ south s n=0) := by
  have yes : legal s.2 := by rw [start];simp [legal,west];omega
  have e := (clock yes n).2
  rw [start,finish] at e
  simp [west] at e
  omega
#print axioms fromGate
end ClimbClock
