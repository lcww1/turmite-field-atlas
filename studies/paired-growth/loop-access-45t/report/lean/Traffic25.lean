import Recovery25

/- The total number of visits to the two central cells gives a lower
   bound on the delay. The lookup table is checked by the Lean kernel.
   Its inequalities are needed only along paths attaining full age. -/
namespace Traffic
open West Flow Paint Axis PairBounds Recovery

def floorCost (h e : Nat) := ([
  0,0,2,4,12,13,0,0,0,0,
  0,0,2,4,13,14,0,0,0,0,
  1,1,3,5,14,15,16,1,1,1,
  2,2,4,6,15,16,17,18,2,2,
  3,3,5,7,16,17,18,19,20,3,
  4,4,6,8,17,18,19,20,21,22,
  0,0,6,8,10,19,0,0,0,0,
  0,0,7,8,10,20,0,0,0,0,
  0,0,2,9,10,12,0,0,0,0,
  0,0,2,10,11,12,0,0,0,0
  ] : List Nat).getD (10*h+e) 0

set_option maxRecDepth 8000
set_option maxHeartbeats 20000000
set_option synthInstance.maxSize 2000
theorem costs : ∀ h ∈ List.range 10, ∀ e ∈ List.range 10,
    (age h e = 0 → floorCost h e = 0) ∧
    (age h e = 12 → 24 ≤ floorCost h e + (11 - max h e)) ∧
    (∀ i ∈ List.range 3, ∀ j ∈ List.range 3, active h e → permits h e i j →
      age ((h+i)%10) ((e+j)%10) = age h e + 1 →
      floorCost ((h+i)%10) ((e+j)%10) ≤ floorCost h e + i + j) := by
  unfold permits active PairBounds.left
  decide +kernel

inductive Counted : Nat → Board → Nat → Prop where
  | start {a : Board} : Reach a H → Counted 0 a 0
  | next {a b : Board} {l : List Pose} {n m : Nat} :
    Counted n a m → Trip a b H l → 4 < l.length →
    Counted (n+1) b (m + visits l H S + visits l E W)

variable {a : Board} {n m : Nat}
def lower (a : Board) := floorCost (val a H) (val a E)

theorem charged (chain : Counted n a m) :
    Run n a ∧ (past a = n → lower a ≤ m) := by
  induction chain with
  | @start a r =>
    refine ⟨.start r,fun eq => ?_⟩
    have t := costs (val a H) (List.mem_range.mpr (smallDigits r _ _))
      (val a E) (List.mem_range.mpr (smallDigits r _ _))
    exact Nat.le_of_eq (t.1 eq)
  | @next a b l n m _ tr long ih =>
    refine ⟨.next ih.1 tr long,fun eq => ?_⟩
    obtain ⟨r,v⟩ := accumulated ih.1
    have ne : l ≠ [] := by intro h; rw [h] at long; contradiction
    have t := longLive r tr long
    have lt := (dec r tr ne t).1
    have lb := ih.2 (by omega)
    have lim (p q : Pose) : visits l p q ∈ List.range 3 := by
      apply List.mem_range.mpr
      unfold visits; split <;> split <;> decide
    have h := counting (p:=H) (q:=S) r tr (by unfold legal H;decide)
      (by unfold legal S;decide) ⟨rfl,rfl⟩ (by decide)
    have e := counting (p:=E) (q:=W) r tr (by unfold legal E;decide)
      (by unfold legal W;decide) ⟨rfl,rfl⟩ (by decide)
    have u := (costs (val a H) (List.mem_range.mpr (smallDigits r _ _))
      (val a E) (List.mem_range.mpr (smallDigits r _ _))).2.2 _ (lim H S) _ (lim E W)
      t (choices r tr ne)
    rw [← h, ← e] at u
    have d : past b = past a + 1 := by omega
    exact Nat.le_trans (u d) (Nat.add_le_add_right (Nat.add_le_add_right lb _) _)

/-- For any twelve consecutive long trips, total visits to H and its
    eastern neighbour, plus the number of forced right squares, is at
    least 24. Equality at 18 visits forces all six squares. -/
theorem price (chain : Counted 12 a m) :
    18 ≤ m ∧ 24 ≤ m + delay a ∧ (m=18 → delay a=6) ∧
    ∃ b, Squares a (delay a) b ∧ Reach b H ∧ live b := by
  obtain ⟨run,ineq⟩ := charged chain
  obtain ⟨r,h⟩ := accumulated run
  have sum := (bounds r).1
  have eq : past a=12 := by omega
  have t := (costs (val a H) (List.mem_range.mpr (smallDigits r _ _))
    (val a E) (List.mem_range.mpr (smallDigits r _ _))).2.1 eq
  have k : 24 ≤ m + delay a := Nat.le_trans t (Nat.add_le_add_right (ineq eq) _)
  obtain ⟨_,hi,_,endBoard⟩ := exactDelay run
  exact ⟨by omega,k,by omega,endBoard⟩

#print axioms costs
#print axioms price
end Traffic
