import Reflections37

/- The hypotheses here concern indexed departures, not a known blank
   origin. A prior turn must be attached to the correct visit ordinal. -/
namespace Back38
open West Paint Flow Itinerary36 Histories37

/-- The complete successor field and pose determine a unique
    predecessor among legal states with valid digits. -/
theorem backward {a b : Board} {p q : Pose} (hp : legal p) (hq : legal q)
    (pa : val a p < 10) (qb : val b q < 10)
    (s : F a p = F b q) (f : update a p = update b q) :
    a = b ∧ p = q := by
  have m : same p q := source s
  have equal : val a p = val b q := by
    have k : (val a p + 1) % 10 = (val b q + 1) % 10 := by
      rw [← change a p, ← change b q, f]
      exact atCell m
    omega
  have ab : a = b := by
    funext x y
    have k := congrArg (fun d : Board => d x y) f
    by_cases z : x = p.1 ∧ y = p.2.1
    · rw [z.1,z.2]
      exact equal.trans (atCell (b := b) (p := q) (q := p) ⟨m.1.symm,m.2.symm⟩)
    · have w : ¬(x = q.1 ∧ y = q.2.1) := by rw [← m.1,← m.2];exact z
      simpa [update,put,z,w] using k
  subst b
  exact ⟨rfl,Paint.inject a hp hq s⟩

def past (c n : Nat) := (c+10-n)%10
def rightAt (n c : Nat) := !(turns (past c n))
def after (n : Nat) := (digits 9 2).filter (rightAt n)

/-- In the five-element domain a single indexed right turn four
    visits back fixes the gate. At smaller depths all the nearer
    right turns together still admit starting digit eight. -/
theorem priorTable :
    after 1 = [6,7,8,9] ∧ after 2 = [7,8,9] ∧
    after 3 = [8,9] ∧ after 4 = [9] ∧
    ((digits 9 2).filter fun c => rightAt 1 c && rightAt 2 c && rightAt 3 c) = [8,9] ∧
    ((digits 9 2).filter fun c => rightAt 4 c) =
      ((digits 9 2).filter fun c => turns (later c 2)) := by decide +kernel

theorem indexed {c : Nat} (d : c ∈ digits 9 2) (r : rightAt 4 c = true) : c=9 := by
  have h : c ∈ after 4 := List.mem_filter.mpr ⟨d,r⟩
  rw [priorTable.2.2.2.1] at h
  simpa using h

theorem previousOrNext {c : Nat} (d : c ∈ digits 9 2) :
    rightAt 4 c = true ↔ turns (later c 2) = true := by
  have h := congrArg (fun z : List Nat => c ∈ z) priorTable.2.2.2.2.2
  simpa [List.mem_filter,d] using h

/-- The single earlier observation also fixes the opposite gate
    if the initial home is reachable. The two timing groups must
    already be active to use the displayed output. -/
theorem oneGate {a : Board} (r : Reach a H) (d : a 45 1 ∈ digits 9 2)
    (v : rightAt 4 (a 45 1) = true) :
    output ⟨true,true,turns (later (a 45 1) 2),turns (later (a 45 (-2)) 2)⟩ =
      ((false,true),(false,true)) := by
  rw [(Reflections37.reflectedGate r).1,indexed d v]
  decide

theorem positions :
    nextPose (45,1,2) 1 = (46,1,1) ∧ nextPose (45,1,2) 9 = (44,1,3) ∧
    nextPose (45,-2,3) 1 = (45,-3,2) ∧ nextPose (45,-2,3) 9 = (45,-1,0) := by
  decide +kernel

#print axioms backward
#print axioms previousOrNext
#print axioms oneGate
end Back38
