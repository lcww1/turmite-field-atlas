import Incidence38
/- The measured prefix supplies one AR, two BL and one BL at
   three sites. The five capacity patterns are empirical inputs. -/
namespace Prefix39
structure Counts where
  al : Nat
  ar : Nat
  bl : Nat
  br : Nat

def fits (c : Counts) (i o l n : Nat) :=
  i = c.al+c.ar ∧ o = c.ar+c.bl ∧ l = c.al+c.bl ∧ n = c.al+c.ar+c.bl+c.br

def pattern (w s e : Nat) :=
  (w,s,e) = (6,4,6) ∨ (w,s,e) = (6,6,6) ∨ (w,s,e) = (6,2,6) ∨
  (w,s,e) = (4,4,8) ∨ (w,s,e) = (4,2,6)

theorem excluded (a b c : Counts) (w s e : Nat) (row : pattern w s e)
    (p : fits a 1 (9-w) 4 9) (q : fits b 4 s 4 10) (r : fits c e 4 4 10)
    (first : 1 ≤ a.ar) (second : 2 ≤ b.bl) (third : 1 ≤ c.bl) : False := by
  unfold fits at p q r
  unfold pattern at row
  simp only [Prod.mk.injEq] at row
  omega

/-- If the three designated edits cannot be excluded in pairs by one
    transition bound, even an adaptive successful transcript requires three. -/
theorem lower {α : Type} (kills : α → Nat → Prop)
    (separate : ∀ x i j, i ∈ [1,10,11] → j ∈ [1,10,11] → kills x i → kills x j → i=j)
    (ps : List α) (hit : ∀ i ∈ [1,10,11], ∃ x ∈ ps, kills x i) : 3 ≤ ps.length := by
  obtain ⟨a,ha,ka⟩ := hit 1 (by simp)
  obtain ⟨b,hb,kb⟩ := hit 10 (by simp)
  obtain ⟨c,hc,kc⟩ := hit 11 (by simp)
  have ab : a ≠ b := by
    rintro rfl
    have := separate a 1 10 (by simp) (by simp) ka kb
    omega
  have ac : a ≠ c := by
    rintro rfl
    have := separate a 1 11 (by simp) (by simp) ka kc
    omega
  have bc : b ≠ c := by
    rintro rfl
    have := separate b 10 11 (by simp) (by simp) kb kc
    omega
  have nd : [a,b,c].Nodup := by simp [ab,ac,bc]
  have sub : [a,b,c] ⊆ ps := by
    intro v hv
    simp only [List.mem_cons,List.not_mem_nil,or_false] at hv
    rcases hv with rfl|rfl|rfl <;> assumption
  exact nd.length_le_of_subset sub
#print axioms excluded
#print axioms lower
end Prefix39
