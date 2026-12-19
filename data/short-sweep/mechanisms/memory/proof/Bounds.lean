import Lookback

namespace TurmiteLean.Highways.Memory.Square
variable (a : Shape) {w : Word} {s : State}

theorem paid (n : Nat) :
    a.D * clock a (n+2) ≤ (a.C-4+a.A*n)^2 := by
  have eq : clock a (n+2) =
      a.H*n*n + (a.F + 3*a.H)*n + (2*a.F+2*a.H) := by
    have hf := Nat.add_sub_of_le a.hF
    unfold clock
    grind
  rw [eq, Nat.mul_add, Nat.mul_add, ← Nat.mul_assoc, ← Nat.mul_assoc,
      ← Nat.mul_assoc]
  have lead := Nat.mul_le_mul_right n (Nat.mul_le_mul_right n a.leading)
  have mid := Nat.mul_le_mul_right n a.linear
  exact Nat.le_trans (Nat.add_le_add (Nat.add_le_add lead mid) a.constant)
    (Nat.le_of_eq (by grind))

theorem lower (fit : Fits a w s) (T : Nat) (hT : a.F ≤ T) :
    a.D*T ≤ peak w s T ^ 2 := by
  obtain ⟨m,j,e,hj⟩ := locate a T
  cases m with
  | zero =>
    simp [clock] at e
    simp [length] at hj
    omega
  | succ n =>
    have h := ret_lt a n
    have tl : clock a n + ret a n < T := by rw [clock_next] at e; omega
    have tu : T ≤ clock a (n+2) := by rw [clock_next]; omega
    have hl : a.C-4+a.A*n ≤ peak w s T := by
      apply (peak_spec w s T).2
      refine Or.inr ⟨_,_,witness a fit n,tl,?_⟩
      unfold ret
      have := a.hC
      omega
    have l := Nat.le_trans (Nat.mul_le_mul_left a.D tu) (paid a n)
    rw [Nat.pow_two] at l ⊢
    exact Nat.le_trans l (Nat.mul_le_mul hl hl)

theorem clock_distance (m k : Nat) :
    clock a (m+k+1) ≤ clock a m + (k+1)*length a (m+k) := by
  induction k with
  | zero => rw [clock_next]; simp
  | succ k ih =>
    have hl : length a (m+k) ≤ length a (m+(k+1)) :=
      Nat.add_le_add_left (Nat.mul_le_mul_left _ (by omega)) _
    have le := Nat.mul_le_mul_left (k+1) hl
    rw [clock_next, Nat.succ_mul]
    rw [Nat.add_assoc m k 1] at ih
    omega

theorem gap_le (fit : Fits a w s) {i n j : Nat}
    (hj : j < length a n) (g : Gap w s i (clock a n+j)) :
    clock a n+j-i ≤ (a.K+1)*length a n := by
  obtain ⟨m,u,rfl,hu⟩ := locate a i
  have hmn := reaches a hj (Nat.le_of_lt g.earlier)
  have hnm := radial a (fit.track m u hu) (g.same.symm ▸ fit.track n j hj)
  obtain ⟨k,rfl⟩ := Nat.exists_eq_add_of_le hmn
  have le := Nat.mul_le_mul_right (length a (m+k)) (show k+1 ≤ a.K+1 by omega)
  have h := clock_distance a m k
  rw [clock_next] at h
  omega

theorem absolute_gap (fit : Fits a w s) {i t : Nat} (g : Gap w s i t) :
    (t-i-(a.K+1)*a.F)^2 ≤ (a.K+1)^2 * (4*a.H) * t := by
  obtain ⟨n,j,rfl,hj⟩ := locate a t
  have gl := gap_le a fit hj g
  unfold length at gl
  rw [Nat.mul_add] at gl
  have r : clock a n+j-i-(a.K+1)*a.F ≤ (a.K+1)*(2*a.H*n) := by omega
  have hl : a.H*n*n ≤ clock a n+j := by unfold clock; omega
  rw [Nat.pow_two]
  apply Nat.le_trans (Nat.mul_le_mul r r)
  apply Nat.le_trans _ (Nat.mul_le_mul_left ((a.K+1)^2 * (4*a.H)) hl)
  exact Nat.le_of_eq (by grind)

def scale := ((a.K+1)*(a.F+2*a.H))^2

theorem upper (fit : Fits a w s) (T : Nat) :
    peak w s T ^ 2 ≤ scale a * T := by
  rcases (peak_spec w s T).1 with e|⟨i,t,g,ht,e⟩
  · simp [e]
  rw [e]
  obtain ⟨n,j,rfl,hj⟩ := locate a t
  have gl := gap_le a fit hj g
  let m := max n 1
  have hm : m*m ≤ T := by
    have hn : n*n ≤ clock a n := by
      have r := Nat.mul_le_mul_right n (Nat.mul_le_mul_right n a.hH)
      change 1*n*n ≤ _ at r
      rw [Nat.one_mul] at r
      unfold clock
      omega
    by_cases h : 1 ≤ n
    · dsimp [m]; rw [Nat.max_eq_left h]; omega
    · dsimp [m]; rw [Nat.max_eq_right (by omega)]; omega
  have hl : length a n ≤ (a.F+2*a.H)*m := by
    unfold length
    rw [Nat.add_mul]
    apply Nat.add_le_add
    · have z := Nat.mul_le_mul_left a.F (show 1 ≤ m from Nat.le_max_right _ _)
      rwa [Nat.mul_one] at z
    · exact Nat.mul_le_mul_left _ (Nat.le_max_left _ _)
  have l := Nat.le_trans gl (Nat.mul_le_mul_left _ hl)
  rw [Nat.pow_two]
  apply Nat.le_trans (Nat.mul_le_mul l l)
  apply Nat.le_trans _ (Nat.mul_le_mul_left (scale a) hm)
  unfold scale
  exact Nat.le_of_eq (by grind)

theorem theta (fit : Fits a w s) (T : Nat) (hT : a.F ≤ T) :
    a.D*T ≤ peak w s T ^ 2 ∧ peak w s T ^ 2 ≤ scale a * T :=
  ⟨lower a fit T hT,upper a fit T⟩

theorem six (fit : Fits s16 w s) (T : Nat) (hT : 34944 ≤ T) :
    45*T ≤ peak w s T ^ 2 ∧ peak w s T ^ 2 ≤ (95*35808)^2*T :=
  theta s16 fit T hT
theorem twentyFour (fit : Fits s18 w s) (T : Nat) (hT : 841248 ≤ T) :
    61*T ≤ peak w s T ^ 2 ∧ peak w s T ^ 2 ≤ (93*859680)^2*T :=
  theta s18 fit T hT

end TurmiteLean.Highways.Memory.Square
