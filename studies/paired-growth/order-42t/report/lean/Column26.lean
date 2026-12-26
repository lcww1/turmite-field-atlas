import Axis

/- One-sided column conservation for the blank RLLLLRRRRR walk.
   Sum over the *upper* half only, including y=0. The head term
   accounts for a partially traversed vertical edge. -/
namespace UpperColumn
open West Flow Paint Axis
variable {p : Pose} {a : Board} {x : Int}

def vertical (x : Int) (p : Pose) : Int :=
  if 0 ≤ p.2.1 then vc x p else 0
def contribution (x : Int) (p : Pose) : Int :=
  if 0 ≤ p.2.1 then col x p else 0

theorem edge (r : Reach a p) (ev : x%2=0) (nz : x≠0) :
    vertical x p - contribution x p = vertical x (F a p) := by
  obtain ⟨validNext,_,step⟩ := balance p (val a p) x 0 (colours r).1
  change vc x p - col x p = vc x (F a p) at step
  unfold vertical contribution
  by_cases here : 0 ≤ p.2.1
  · rw [ite_eq_left here,ite_eq_left here,step]
    split
    · rfl
    · have y : (F a p).2.1 = -1 := by
        have shift (z : Pose) (c : Nat) : z.2.1-1 ≤ (nextPose z c).2.1 := by
          rcases z with ⟨u,v,d⟩
          simp only [nextPose]
          split <;> simp <;> omega
        have h : p.2.1 - 1 ≤ (F a p).2.1 := shift p _
        omega
      unfold vc
      split
      · change legal (F a p) at validNext
        unfold legal at validNext
        omega
      · rfl
  · rw [ite_eq_right here,ite_eq_right here]
    split
    · next up => rw [onlyHome r (by omega) up]; simp [vc,H,Ne.symm nz]
    · rfl

def total (a : Board) (x : Int) : Nat → Int
  | 0 => 0
  | n+1 => total a x n + if (x+(n:Int))%2 = 0 then (a x n : Int) else -(a x n : Int)

theorem increment (a : Board) (p : Pose) (x : Int) (n : Nat) :
    total (update a p) x n % 10 =
    (total a x n + if p.2.1 < (n:Int) then contribution x p else 0)%10 := by
  induction n with
  | zero =>
    simp only [total,contribution]
    repeat' first | omega | split
  | succ n ih =>
    rw [total,total]
    by_cases e : x = p.1 ∧ (n:Int) = p.2.1
    · have k : update a p x n = (a x n + 1)%10 := by
        unfold update put val
        rw [ite_eq_left e,e.1,e.2]
      rw [k]
      rw [ite_eq_right (show ¬p.2.1 < (n:Int) by omega)] at ih
      unfold contribution col
      rw [ite_eq_left (show 0 ≤ p.2.1 by omega),ite_eq_left e.1.symm]
      repeat' first | omega | split
    · have k : update a p x n = a x n := by simp [update,put,e]
      rw [k]
      by_cases h : p.2.1 = (n:Int)
      · have ne : p.1 ≠ x := by omega
        simp [contribution,col,ne] at ih ⊢
        split <;> omega
      · have eq : p.2.1 < ((n+1:Nat):Int) ↔ p.2.1 < (n:Int) := by omega
        simp only [eq]
        split <;> omega

theorem blank (n : Nat) (x : Int) : total (fun _ _ => 0) x n = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => simp [total,ih]

theorem invariant (r : Reach a p) (ev : x%2=0) (nz : x≠0) :
    ∃ k : Nat, ∀ n : Nat, k ≤ n → (total a x n + vertical x p)%10=0 := by
  induction r with
  | origin => exact ⟨0, fun n _ => by simp [blank,vertical,vc,H,Ne.symm nz]⟩
  | @step b q prev ih =>
    obtain ⟨k,h⟩ := ih
    refine ⟨max k (q.2.1.toNat+1),fun n hn => ?_⟩
    have v := increment b q x n
    rw [ite_eq_left (show q.2.1 < (n:Int) by omega)] at v
    have u := edge prev ev nz
    have prior := h n (by omega)
    omega

/-- The cutoff only has to include the final support in this column.
    The walk can have gone arbitrarily far outside it in the past. -/
theorem necessary (r : Reach a H) (ev : x%2=0) (nz : x≠0)
    (n : Nat) (finite : ∀ i : Nat, n ≤ i → a x i = 0) : total a x n % 10 = 0 := by
  obtain ⟨k,s⟩ := invariant r ev nz
  have v := s (n+k) (by omega)
  have stable (m : Nat) : total a x (n+m) = total a x n := by
    induction m with
    | zero => rfl
    | succ m ih => rw [←Nat.add_assoc,total,ih];rw [finite (n+m) (by omega)];simp
  simp [stable,vertical,vc,H,Ne.symm nz] at v
  exact v
#print axioms edge
#print axioms necessary
end UpperColumn
