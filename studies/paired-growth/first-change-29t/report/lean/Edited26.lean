import Column26
namespace Edited
open West Flow Paint Axis UpperColumn
/- The two complete upper columns of the original combined edit, in
   ascending y order from zero. Every other digit in either half of
   the board may be chosen freely. -/
def digits28 : List Nat := [6,9,5,7,7,3,7,3,3,5,0,2,3,8,5,0,3,1,8,8,3,9,3,8,5,8,6,6,6,3,3,3,7,1,8,8,5,1,8,8,8,8,8,8,8,8,8,8,5,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,1]
def digits50 : List Nat := [2,2,2,2,2,2,2,2,4,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,3,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,1]

def template (ds : List Nat) : Board := fun _ y => ds.getD y.toNat 0
def matchesColumn (a : Board) (x : Int) (ds : List Nat) :=
  (∀ y : Nat, y < 76 → a x y = ds.getD y 0) ∧ (∀ y : Nat, 76 ≤ y → a x y = 0)

theorem test {a : Board} {x : Int} {ds : List Nat} (ev : x%2=0) (nz : x≠0)
    (bad : total (template ds) x 76 % 10 ≠ 0) (sameColumn : matchesColumn a x ds) :
    ¬ Reach a H := by
  intro r
  have eq (k : Nat) (bound : k≤76) : total a x k = total (template ds) x k := by
    induction k with
    | zero => rfl
    | succ n ih =>
      have d : a x n = template ds x n := sameColumn.1 n bound
      rw [total,total,ih (by omega),d]
  have ok := necessary r ev nz 76 sameColumn.2
  rw [eq 76 (by decide)] at ok
  exact bad ok

set_option maxRecDepth 5000
set_option maxHeartbeats 3000000
theorem residues : total (template digits28) 28 76 % 10 = 4 ∧
    total (template digits50) 50 76 % 10 = 2 := by decide +kernel

theorem impossible {a : Board} (col : matchesColumn a 28 digits28 ∨ matchesColumn a 50 digits50) :
    ¬ Reach a H := by
  rcases col with u|v
  · exact test (by decide) (by decide) (by rw [residues.1];decide) u
  · exact test (by decide) (by decide) (by rw [residues.2];decide) v

#print axioms impossible
end Edited
