import Bypass37
/- Apply only to hypothetical reachable starts whose subsequent itinerary
   agrees. Symmetry is necessary for reachability and does not imply it. -/
namespace Reflections37
open West Paint Flow Axis Histories37
variable {a b : Board} {p : Pose} {l : List Pose}

theorem reflectedGate (r : Reach a H) :
    a 45 (-2)=a 45 1 ∧ a 43 (-2)=a 43 1 :=
  ⟨atHomeSymmetric r 45 1,atHomeSymmetric r 43 1⟩

/-- A discrepancy between a partial physical trip and the frozen orbit
    suffices to refute reachability of that home field. -/
theorem incompatible (trip : Trip a b p l) (ne : orbit a l.length≠p) :
    ¬ Reach a H := fun k => ne (geometry k trip).1

def symmetric (v : Bits) :=
  (v.north == v.south) && (v.upper == v.lower)

def remaining (r : Bits) :=
  ((states.filter fun v => fits r v && symmetric v).map output).eraseDups

theorem alternatives :
    (remaining ⟨false,false,false,false⟩).length=3 ∧
    (remaining ⟨true,false,false,false⟩).length=2 ∧
    (remaining ⟨true,true,false,false⟩).length=2 ∧
    (remaining ⟨true,true,true,false⟩).length=1 := by decide +kernel

theorem noMixed (r : Reach a H) :
    let u := decide (1≤a 45 1 ∧ a 45 1≤4)
    let v := decide (1≤a 45 (-2) ∧ a 45 (-2)≤4)
    let z : Bits := ⟨true,true,u,v⟩
    output z = ((false,true),(false,true)) ∨
    output z = ((true,false),(true,false)) := by
  have h := (reflectedGate r).1
  simp only [h]
  cases decide (1≤a 45 1 ∧ a 45 1≤4) <;> decide

#print axioms reflectedGate
#print axioms noMixed
#print axioms incompatible
#print axioms alternatives
end Reflections37
