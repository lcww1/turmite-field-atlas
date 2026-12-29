import Constraints
/- One failed boundary site excludes a length. A gain past either
   stripe requires the indicated interior digit to change to 2. -/
namespace Launch
open Diagonal

theorem side {g : Tape} (v : valid g) {i n : Nat} (h : i ≤ n)
    (r : Runs g n) : right (shift g i (0,0)) = true ∧
      right (shift g i (-3,5)) = true := by
  obtain ⟨_,middle,final⟩ := (exact_test v n).mp r
  by_cases e : i=n
  · subst i
    exact ⟨final (0,0) (by decide), by simpa [last] using final (-3,5) (by decide)⟩
  have a := middle i (by omega)
  exact ⟨a (0,0) (by decide),by simpa [continuing] using a (-3,5) (by decide)⟩

theorem damaged {g : Tape} (v : valid g) {i n : Nat} (h : i ≤ n)
    (bad : shift g i (0,0) = 4 ∨ shift g i (-3,5) = 4) : ¬Runs g n := by
  intro r
  obtain ⟨a,b⟩ := side v h r
  rcases bad with k|k
  · rw [k] at a;contradiction
  · rw [k] at b;contradiction

theorem oneMore {g : Tape} (v : valid g) (n : Nat) (r : Runs g (n+1)) :
    shift g (n+1) (0,2) = 2 ∧ shift g n (0,5) = 2 := by
  obtain ⟨_,middle,final⟩ := (exact_test v (n+1)).mp r
  have a := final (0,2) (by decide)
  have b := middle n (by omega) (0,5) (by decide)
  change (shift g (n+1) (0,2) == 2) = true at a
  change (shift g n (0,5) == 2) = true at b
  exact ⟨beq_iff_eq.mp a,beq_iff_eq.mp b⟩

#print axioms damaged
#print axioms oneMore
end Launch
