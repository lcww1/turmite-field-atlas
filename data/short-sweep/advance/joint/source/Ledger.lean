import Combined

/-! Finite integer claims. These do not assume or prove that the inputs
were correctly extracted from a physical trajectory. -/
namespace Ledger
open Terminal

def direct (v s : Nat) := 5*(v*v) ≤ 11*s

def observed (a v h s w b : Nat) : Prop :=
  h ≤ v ∧ max w b ≤ s ∧
  (a = 7472366 ∨ a = 8063730 ↔ 132*s < price v h) ∧
  (a = 7472366 ↔ ¬direct v s) ∧
  (a = 7472366 ∨ a = 8063730 ↔ 132 * max w b < price v h)

/-- area, total gain, heavy demand, all light sites, whole pieces, ring -/
abbrev Row := Nat × Nat × Nat × Nat × Nat × Nat

def test (r : Row) : Bool :=
  let (a,v,h,s,w,b) := r
  decide (h ≤ v ∧ max w b ≤ s ∧
    (if a = 7472366 then 11*s < 5*(v*v) else 5*(v*v) ≤ 11*s) ∧
    (if a = 7472366 ∨ a = 8063730 then 132*s < price v h
     else price v h ≤ 132*w ∨
        (h=v ∧ h≤10 ∧ 4*((price v h + 131)/132) ≤ b)))

def claim (r : Row) : Prop :=
  let (a,v,h,s,w,b) := r
  observed a v h s w b

theorem interpret {r : Row} (ok : test r = true) : claim r := by
  obtain ⟨a,v,h,s,w,b⟩ := r
  simp only [test,decide_eq_true_eq] at ok
  simp only [claim, observed, direct]
  split at ok <;> split at ok <;> omega

theorem audit (xs : List Row) (ok : xs.all test = true) :
    ∀ x ∈ xs, claim x := by
  intro x hx
  exact interpret (List.all_eq_true.mp ok x hx)

/-- An auditable pair of numerical obstructions, independent of which
subsets of light sites one might use to construct the witnesses. -/
theorem any_pool (pool : Nat) (sub : pool ≤ 2881837) :
    132*pool < price 2807 2260 ∧ 11*pool < 5*(2807*2807) ∧
    pool < 2260*2260 := by
  unfold price
  omega

theorem second (pool : Nat) (sub : pool ≤ 3620777) :
    132*pool < price 2649 2014 ∧ pool < 2014*2014 ∧ direct 2649 3620777 := by
  unfold price direct
  omega

theorem reset_history : 132*184621 < price 628 191 ∧ direct 628 184621 := by
  unfold price direct
  decide +kernel

theorem inner_laps : ¬ direct 688 201506 ∧ 132*201506 < price 688 289 := by
  unfold price direct
  decide +kernel

#print axioms audit
#print axioms any_pool
#print axioms second
#print axioms reset_history
#print axioms inner_laps
end Ledger
