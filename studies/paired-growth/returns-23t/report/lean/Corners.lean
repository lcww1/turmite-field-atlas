import TurnCounts
/- Two adjacent edges bound one type of turn. A deduction is valid even
   when only the final digit is known and any number of cycles is allowed. -/
namespace Corners
open TurnCounts
def letter (d : Nat) : Nat := if 1 ≤ d%10 ∧ d%10 ≤ 4 then 1 else 0
def ls (d : Nat) : Nat → Nat
  | 0 => 0
  | i+1 => ls d i + letter (d+i)
theorem limited (d n : Nat) : ls d n ≤ n := by
  induction n with
  | zero => simp [ls]
  | succ i h => rw [ls]; unfold letter; split <;> omega

theorem cycle (d n : Nat) (h : d < 10) : ls d (n+10) = ls d n + 4 := by
  induction n with
  | zero =>
    have t : ∀ i : Fin 10, ls i.val 10 = 4 := by decide
    exact t ⟨d,h⟩
  | succ n ih =>
    rw [Nat.succ_add,ls,ih,ls]
    have e : (d+(n+10))%10 = (d+n)%10 := by omega
    unfold letter
    rw [e]
    omega

theorem repeated (d m k : Nat) (h : d < 10) : ls d (m+10*k) = ls d m + 4*k := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [show m+10*(k+1)=m+10*k+10 by omega,cycle d _ h,ih]
    omega

def pair (A B C D U V : Nat) (countL : Bool) :=
  if countL then (U=A ∧ V=C) ∨ (U=B ∧ V=D)
  else (U=A ∧ V=D) ∨ (U=B ∧ V=C)

def cost (d n : Nat) (l : Bool) := if l then ls d n else n - ls d n

theorem bound {A B C D U V n d r s : Nat} {l : Bool}
    (h : fits A B C D (n-ls d n) r s) (e : n=A+B) (q : pair A B C D U V l) :
    U≤n ∧ V≤n ∧ cost d n l ≤ U+V := by
  have low := limited d n
  unfold fits at h
  cases l <;> simp [pair,cost] at q ⊢ <;> omega

theorem rigid {A B C D U V n d m r s : Nat} {l : Bool}
    (h : fits A B C D (n-ls d n) r s) (e : n=A+B) (q : pair A B C D U V l)
    (hd : d<10) (modulo : n%10=m)
    (small : U+V < cost d m l + (if l then 4 else 6)) :
    n=m ∧ U≤m ∧ V≤m ∧ cost d m l ≤ U+V := by
  obtain ⟨b,c,f⟩ := bound h e q
  have lo := limited d m
  have y := repeated d m (n/10) hd
  rw [show m+10*(n/10)=n by omega] at y
  cases l <;> simp [cost] at small f ⊢ <;> omega

/-- Top case at (20,74). The two known incident loads are four and zero. -/
theorem top {A B C D n r s : Nat} (h : fits A B C D (n-ls 2 n) r s)
    (e : n=A+B) (q : pair A B C D 4 0 true) (modulo : n%10=2) : False := by
  have t := rigid h e q (by decide) modulo (by decide)
  omega
#print axioms rigid
#print axioms top
end Corners

namespace Corners
open TurnCounts
theorem four {n d : Nat} (hd : 2≤d ∧ d≤4) (h : ls d n=4) : n=10 := by
  have a := repeated d (n%10) (n/10) (by omega)
  rw [show n%10+10*(n/10)=n by omega] at a
  have small : ∀ i : Fin 5, ∀ j : Fin 10, 2 ≤ i.val →
      ls i.val j.val < 4 ∧ (ls i.val j.val = 0 → j.val = 0) := by decide
  have b := small ⟨d,by omega⟩ ⟨n%10,by omega⟩ hd.1
  change ls d (n%10) < 4 ∧ (ls d (n%10) = 0 → n%10 = 0) at b
  omega

/-- Four trips across the outer connection and no flow along the other
    flank force the inner digit back to its starting value. -/
theorem noFlank {A B C D U V n d r s : Nat}
    (h : fits A B C D (n-ls d n) r s) (e : n=A+B)
    (q : pair A B C D U V true) (side : (U=0 ∧ V=4) ∨ (U=4 ∧ V=0))
    (hd : 2≤d ∧ d≤4) : n=10 ∧ (d+n)%10=d := by
  have cost0 := limited d n
  unfold fits at h
  simp [pair] at q
  have y := four (n:=n) hd (by omega)
  omega
#print axioms noFlank
end Corners
