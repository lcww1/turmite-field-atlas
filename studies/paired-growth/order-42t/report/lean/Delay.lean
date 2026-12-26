import Std
namespace Delay
/-- No path starting south of the symmetry line can finish on the north
    side without a northward crossing. -/
theorem crossing {north : Nat → Prop} {n : Nat}
    (start : ¬ north 0) (last : north n) :
    ∃ i < n, ¬ north i ∧ north (i+1) := by
  induction n with
  | zero => exact False.elim (start last)
  | succ n ih =>
    by_cases here : north n
    · obtain ⟨i,h,u,v⟩ := ih here
      exact ⟨i,by omega,u,v⟩
    · exact ⟨n,by omega,here,last⟩

/-- From an incoming horizontal pose, moves at offsets 1,3,... are vertical.
    The other moves have unit horizontal displacement. -/
def Alternating (x : Nat → Int) (n : Nat) :=
  ∀ i < n, if i % 2 = 0 then x (i+1) = x i
           else x (i+1) = x i + 1 ∨ x (i+1) = x i - 1

theorem horizontal {x : Nat → Int} {n : Nat} (turns : Alternating x n)
    {i j : Nat} (le : i ≤ j) (bound : j ≤ n) :
    x i - x j ≤ (↑(j/2) : Int) - ↑(i/2) ∧
    x j - x i ≤ (↑(j/2) : Int) - ↑(i/2) := by
  induction j with
  | zero => have : i=0 := by omega
            subst i
            omega
  | succ j ih =>
    by_cases e : i = j+1
    · subst i
      omega
    have prev := ih (by omega) (by omega)
    have step := turns j bound
    split at step <;> omega

/-- From (47, −6, E) to (48, 10, N), a walk whose northward crossings
    all occur at home takes at least 191 moves. No particular route or
    number of intervening home returns is assumed. -/
theorem lowerToMarker {x : Nat → Int} {n : Nat} {north : Nat → Prop}
    (start : ¬ north 0) (last : north n)
    (home : ∀ i < n, ¬ north i → north (i+1) → x (i+1) = 0)
    (fromGate : x 0 = 47) (toMarker : x n = 48)
    (turns : Alternating x n) (finalVertical : n%2 = 1) :
    191 ≤ n := by
  obtain ⟨i,lt,s,t⟩ := crossing start last
  have mid := home i lt s t
  have first := horizontal turns (Nat.zero_le (i+1)) lt
  have second := horizontal turns (by omega : i+1 ≤ n) (Nat.le_refl _)
  omega
#print axioms lowerToMarker
end Delay
