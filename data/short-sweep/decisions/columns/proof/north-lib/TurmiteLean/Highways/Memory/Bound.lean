import TurmiteLean.Highways.Memory.Common

/-!
# Geometric memory bound

Project onto the sign of the translation in each coordinate. Each step
changes this height by one. Each period increases it by the Manhattan
length d of the translation. A return q full periods and r extra steps
after a visit must lie between heights qd and (q+1)d at the neighbouring
period boundaries, with qd ≤ r and (q+1)d ≤ p-r.
-/

namespace TurmiteLean.Highways.Memory

def distance (v : Cell) : Nat := v.1.natAbs + v.2.natAbs

/-- An explicit upper bound for a same-site lag on a translating tail. -/
def horizon (p : Nat) (v : Cell) : Nat :=
  ((p + distance v) / (2 * distance v)) * (p - distance v)

private def orient (u x : Int) : Int := if u < 0 then -x else x
private def level (v z : Cell) : Int := orient v.1 z.1 + orient v.2 z.2

private theorem projected (v z : Cell) :
    level v (shift v z) = level v z + distance v := by
  simp only [level,shift,orient,distance]
  split <;> split <;> omega

private theorem movement (v z : Cell) (h : Side) :
    level v z - 1 ≤ level v (neighbour z h) ∧ level v (neighbour z h) ≤ level v z + 1 := by
  cases h <;> simp only [neighbour,level,orient] <;> split <;> split <;> omega

private theorem speed (w : Word) (s : State) (v : Cell) (a b : Nat) (h : a ≤ b) :
    level v (pos w s a) - (b-a : Int) ≤ level v (pos w s b) ∧
    level v (pos w s b) ≤ level v (pos w s a) + (b-a : Int) := by
  induction b with
  | zero =>
    have : a = 0 := by omega
    subst a;omega
  | succ b ih =>
    by_cases he : a = b+1
    · rw [he]; omega
    have := ih (by omega)
    have hs := movement v (pos w s b) (dir w s (b+1))
    rw [next_pos]
    omega

variable {w : Word} {s : State} {N p : Nat} {v : Cell}

private theorem period_height (h : Translates w s N p v) (a : Nat) (ha : N ≤ a) (q : Nat) :
    level v (pos w s (a+q*p)) = level v (pos w s a) + (↑(q * distance v) : Int) := by
  induction q with
  | zero => simp
  | succ q ih =>
    rw [Nat.succ_mul,← Nat.add_assoc,h _ (by omega),projected,ih,Nat.succ_mul]
    omega

private theorem lag_arithmetic (q r d p : Nat) (hd : 0 < d)
    (lo : q*d ≤ r) (hi : (q+1)*d+r ≤ p) :
    q*p+r ≤ ((p+d)/(2*d))*(p-d) := by
  have hd' : d ≤ p := by rw [Nat.succ_mul] at hi; omega
  have le : q+1 ≤ (p+d)/(2*d) := by
    apply (Nat.le_div_iff_mul_le (by omega)).mpr
    rw [Nat.mul_comm 2, ← Nat.mul_assoc, Nat.succ_mul]
    rw [Nat.succ_mul] at hi
    omega
  have bound : q*p+r ≤ (q+1)*(p-d) := by
    rw [Nat.mul_sub,Nat.succ_mul]
    omega
  exact Nat.le_trans bound (Nat.mul_le_mul_right _ le)

/-- Bound every pair of visits on the tail, not just consecutive reads.
No assumptions on the tape or the two kinds of turns are used. -/
theorem return_lag (h : Translates w s N p v) (hp : 0 < p) (hv : v ≠ (0,0))
    {a b : Nat} (ha : N ≤ a) (hab : a ≤ b) (eq : pos w s b = pos w s a) :
    b ≤ a + horizon p v := by
  let q := (b-a)/p
  let r := (b-a)%p
  have he : q*p + r = b-a := by
    rw [Nat.mul_comm]; exact Nat.div_add_mod _ _
  have hr : r < p := Nat.mod_lt _ hp
  have hd : 0 < distance v := by
    simp only [distance]
    apply Classical.byContradiction
    intro hneg
    exact hv (Prod.ext (by omega) (by omega))
  have lo : q * distance v ≤ r := by
    have h1 := (speed w s v (a+q*p) b (by omega)).1
    rw [period_height h a ha q,eq] at h1
    omega
  have hi : (q+1)*distance v+r ≤ p := by
    have h2 := (speed w s v b (a+(q+1)*p) (by rw [Nat.succ_mul];omega)).2
    rw [period_height h a ha (q+1), eq, Nat.succ_mul q p] at h2
    omega
  have hl : q*p+r ≤ horizon p v := lag_arithmetic q r _ p hd lo hi
  omega

/-- Once a translating tail begins, it eventually misses every finite region. -/
theorem avoids (h : Translates w s N p v) (hp : 0 < p) (hv : v ≠ (0,0)) (cs : List Cell) :
    ∃ A, N ≤ A ∧ ∀ t, A ≤ t → pos w s t ∉ cs := by
  induction cs with
  | nil => exact ⟨N, Nat.le_refl _, fun _ _ => List.not_mem_nil⟩
  | cons c cs ih =>
    obtain ⟨a,ha,exclude⟩ := ih
    by_cases hit : ∃ b, a ≤ b ∧ pos w s b = c
    · obtain ⟨b,hb,rfl⟩ := hit
      refine ⟨b+horizon p v+1,by omega,fun t ht hc => ?_⟩
      rcases List.mem_cons.mp hc with he|he
      · have := return_lag h hp hv (a := b) (b := t) (by omega) (by omega) he
        omega
      · exact exclude t (by omega) he
    · refine ⟨a,ha,fun t ht hc => ?_⟩
      rcases List.mem_cons.mp hc with he|he
      · exact hit ⟨t,ht,he⟩
      · exact exclude t ht he

theorem short_of_translation (paint : Painted s) (h : Translates w s N p v)
    (hp : 0 < p) (hv : v ≠ (0,0)) :
    ∃ A, N ≤ A ∧ ShortAfter w s (horizon p v) A := by
  obtain ⟨cs,hcs⟩ := painted_walk w paint N
  obtain ⟨A,hA,exclude⟩ := avoids h hp hv cs
  refine ⟨A,hA,fun t ht long => ?_⟩
  have fresh : ∀ j, N ≤ j → j < t → pos w s j ≠ pos w s t := by
    intro j hj hlt he
    exact long.2 j hlt (return_lag h hp hv hj (by omega) he.symm) he
  apply long.1
  change ink w s t (pos w s t) = 0
  rw [untouched (by omega : N ≤ t) fresh]
  exact hcs _ (exclude t ht)

end TurmiteLean.Highways.Memory
