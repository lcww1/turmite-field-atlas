import Radius25

/- Liam Welsh. Compare frozen circuits at two home clocks. A new
   excursion may replace an old edge while keeping its endpoint. -/
namespace Detour26
open West Flow Paint Memory

def opposite (p : Pose) : Pose := (p.1, p.2.1, (p.2.2 + 2) % 4)

theorem regain (a b : Board) (p : Pose)
    (changed : ¬ (left (val b p) ↔ left (val a p))) :
    F b (opposite p) = F a p := by
  rcases p with ⟨x,y,h⟩
  have eq : ((h+2)%4 + if 1 ≤ b x y ∧ b x y ≤ 4 then 3 else 1)%4 =
      (h + if 1 ≤ a x y ∧ a x y ≤ 4 then 3 else 1)%4 := by
    change ¬(left (b x y) ↔ left (a x y)) at changed
    unfold left at changed
    split <;> split <;> omega
  simp only [F, val, opposite, nextPose]
  exact congrArg (fun d : Nat => match d with
    | 0 => (x, y+1, 0)
    | 1 => (x+1, y, 1)
    | 2 => (x, y-1, 2)
    | _ => (x-1, y, 3) : Nat → Pose) eq

theorem append (b : Board) (z : Pose) (j k : Nat) :
    follow b z (j+k) = follow b (follow b z j) k := by
  induction k with
  | zero => rfl
  | succ k ih => exact congrArg (F b) ih

/-- Only switched sites on the original prefix need a local return.
    No requirement is made on the later part of either circuit.
    The extra distance is exactly the sum of the local delays for this traversal. -/
theorem recover (a b : Board) (z : Pose) (n : Nat) (delay : Nat → Nat)
    (check : ∀ i, i < n →
      let p := follow a z i
      ((left (val b p) ↔ left (val a p)) ∧ delay i = 0) ∨
      (¬ (left (val b p) ↔ left (val a p)) ∧ follow b p (delay i) = opposite p)) :
    follow b z (n + ((List.range n).map delay).sum) = follow a z n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    have e := ih (fun i hi => check i (by omega))
    have step : follow b (follow a z n) (delay n+1) = F a (follow a z n) := by
      rcases check n (by omega) with ⟨same,hd⟩|⟨diff,ret⟩
      · rw [hd]
        exact Paint.keep _ same
      · rw [follow,ret]
        exact regain a b _ diff
    rw [List.range_succ,List.map_append,List.sum_append]
    simp only [List.map_cons,List.map_nil,List.sum_cons,List.sum_nil,Nat.add_zero]
    rw [show n + 1 + (((List.range n).map delay).sum + delay n) =
         n + ((List.range n).map delay).sum + (delay n+1) by omega,
         append,e]
    exact step

#print axioms regain
#print axioms recover
end Detour26
