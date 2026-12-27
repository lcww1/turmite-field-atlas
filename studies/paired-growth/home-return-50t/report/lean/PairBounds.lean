import Earlier
/- Any completed trip that does not start with two right turns decreases
   budget. Age bounds the number just completed without this shortcut.
   All absent or surplus edges in these tables are harmless, provided
   the two local inequalities below hold on each permitted edge. -/
namespace PairBounds

def age (h e : Nat) : Nat := ([
  0,0,1,2,7,8,0,0,0,0, 0,0,1,2,7,8,0,0,0,0,
  1,1,2,3,8,9,9,1,1,1, 2,2,3,4,9,10,10,10,2,2,
  3,3,4,5,10,11,11,11,11,3, 4,4,5,6,11,12,12,12,12,12,
  0,0,5,6,7,12,0,0,0,0, 0,0,5,6,7,12,0,0,0,0,
  0,0,1,6,7,8,0,0,0,0, 0,0,1,6,7,8,0,0,0,0
  ] : List Nat).getD (10*h+e) 0

def budget (h e : Nat) : Nat := ([
  0,12,7,6,5,0,0,0,0,0, 12,12,11,6,5,4,4,12,12,12,
  11,11,10,5,4,3,3,3,11,11, 10,10,9,4,3,2,2,2,2,10,
  9,9,8,3,2,1,1,1,1,1, 0,8,7,2,1,0,0,0,0,0,
  0,8,7,2,1,0,0,0,0,0, 0,8,7,6,1,0,0,0,0,0,
  0,8,7,6,1,0,0,0,0,0, 0,12,7,6,5,0,0,0,0,0
  ] : List Nat).getD (10*h+e) 0

abbrev left (d : Nat) := 1≤d ∧ d≤4
abbrev active (h e : Nat) := left h ∨ left e
abbrev high (h e : Nat) := (h=5 ∧ 5≤e) ∨ ((h=6 ∨ h=7) ∧ e=5)
abbrev permits (h e i j : Nat) :=
  1≤i ∧ (i=2 → h%2=1) ∧ (j=2 → e%2=1) ∧ (left h → j≤i) ∧ (¬left h → 1≤j)

set_option maxRecDepth 8000
set_option maxHeartbeats 10000000
set_option synthInstance.maxSize 2000
theorem table : ∀ h ∈ List.range 10, ∀ e ∈ List.range 10,
    age h e + budget h e ≤ 12 ∧ (age h e=12 → high h e) ∧
    (budget h e=0 ↔ ¬active h e) ∧
    (∀ i ∈ List.range 3, ∀ j ∈ List.range 3, active h e → permits h e i j →
      age h e < age ((h+i)%10) ((e+j)%10) ∧
      budget ((h+i)%10) ((e+j)%10) < budget h e) := by unfold permits active high left;decide +kernel
#print axioms table
end PairBounds
