import Seam41
import Exchange40

/- The secondary switches need not preserve either length. Require only
   that the same two circuits, taken together, retain their total size.
   y measures the intermediate circuit's directed arc, after preparation. -/
namespace Prepare41
variable {V : Type} {A B a b : V} {S X Y : List V}

theorem criterion (n m : Nat)
    (mass : (Seam41.oldP A B S).length + (Seam41.oldQ a b X Y).length = n + m) :
    ((Seam41.home A b X S).length = m ↔ 1 + (Y.length + 1) = n) ∧
    ((Seam41.home A b X S).length = m ↔ (Seam41.detached B a Y).length = n) ∧
    ((Seam41.home A b X S).length < m ↔ n < 1 + (Y.length + 1)) ∧
    ((Seam41.home A b X S).length > m ↔ n > 1 + (Y.length + 1)) := by
  apply Seam41.balance
  · simp only [Seam41.oldP, Seam41.oldQ, Seam41.home, Seam41.detached, List.length_append,
      List.length_cons, List.length_nil] at *
    omega
  · simp [Seam41.detached, Nat.add_comm]

open Exchange40
-- Keep the four non-middle switches in the 12-move example. This
-- factorisation changes the order in which we evaluate the final map,
-- without changing the order of the physical reads.
def prep (i : Nat) : Nat :=
  (#[4,1,2,12,0,5,6,11,15,9,10,7,3,13,14,8] : Array Nat)[i]?.getD 16
def mid (i : Nat) : Nat :=
  (#[0,1,2,3,4,13,14,7,8,9,10,11,12,5,6,15] : Array Nat)[i]?.getD 16
def intermediate := next ∘ prep
theorem factor : ∀ i : Fin 16, swap i = prep (mid i) ∧ swap i = mid (prep i) := by
  decide +kernel

theorem intermediateOrders :
    walk intermediate 5 0 = [0,5,6,7,0] ∧
    walk intermediate 13 14 = [14,13,12,4,1,2,3,15,9,10,11,8,14] := by
  decide +kernel

theorem intermediateLengths (x y z w : Nat) :
    cost (len x y z w ∘ prep) (walk intermediate 4 0) = 4 ∧
    cost (len x y z w ∘ prep) (walk intermediate 12 14) = x+y+z+w+8 ∧
    len x y z w (prep 14) = y := by
  have h : walk intermediate 4 0 = [0,5,6,7] := by decide +kernel
  have k : walk intermediate 12 14 = [14,13,12,4,1,2,3,15,9,10,11,8] := by decide +kernel
  rw [h,k]
  change 4 = 4 ∧ y+(z+(1+(1+(1+(1+(w+(1+(1+(1+(1+(x+0))))))))))) = _ ∧ y = y
  omega

theorem measured :
    cost (len 6 11 6 845 ∘ prep) (walk intermediate 4 0) = 4 ∧
    cost (len 6 11 6 845 ∘ prep) (walk intermediate 12 14) = 876 ∧
    cost (len 6 11 6 845 ∘ swap) (walk post 14 0) = 868 ∧
    cost (len 6 11 6 845 ∘ swap) (walk post 2 6) = 12 := by decide +kernel
end Prepare41
