import Collapse31
/- Connect the path theorem to the actual pre-write digit. -/
namespace FirstRead31
open West Paint Read30 Budget27 Chains31
variable {a b : Board} {p q : Pose} {l : List Pose} {S : Pose → Prop}

theorem hit {v n : Nat} (legalDigit : v < 10) (bound : n < due v) :
    ((v+n)%10=0 ∨ (v+n)%10=4) ↔ n+1 = due v := by
  unfold due at *
  split <;> (try split) <;> split at bound <;> (try split at bound) <;> omega

theorem actualFirst (w : Prefix S a p b q l) (port : S q)
    (initial : val a q < 10) (turn : val b q = 0 ∨ val b q = 4) :
    (∀ z, S z → Chain S a p z q → due (val a q) < due (val a z)) ∧
    (∀ z, S z → Chain S a p q z → due (val a q) ≤ due (val a z)) := by
  rw [written w.walk initial] at turn
  exact earliestMinimum w ((hit initial (w.safe q port)).mp turn)

theorem onlyRoot (w : Prefix S a p b q l)
    (fresh : ∀ z, S z → visits z l = 0) :
    ∀ u, S u → ¬Chain S a p u q := by
  intro u hu path
  have h := upstream w path
  simp [fresh _ hu,visits] at h

#print axioms actualFirst
#print axioms onlyRoot
end FirstRead31
