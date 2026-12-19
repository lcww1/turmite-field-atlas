import Cuts
import Bounds

/-! Linear bound for the right boundary in the sum of live counts. -/
namespace TurmiteLean.Highways.Memory.Square

variable {w : Word} {s : State}

theorem prior_hit (w : Word) (s : State) (z : Cell) (t : Nat)
    (h : ∃ i, i < t ∧ pos w s i = z) :
    prior w s z t < t ∧ pos w s (prior w s z t) = z := by
  induction t with
  | zero => obtain ⟨i,i₀,_⟩ := h; omega
  | succ t ih =>
    rw [prior]
    split
    · rename_i hit; exact ⟨by omega,hit⟩
    · rename_i miss
      obtain ⟨i,i₀,eq⟩ := h
      have ne : i ≠ t := by intro e; apply miss; exact e ▸ eq
      obtain ⟨lt,old⟩ := ih ⟨i,by omega,eq⟩
      exact ⟨by omega,old⟩

theorem late_gap {T t : Nat} (done : Complete w s 0 T) (ht : T ≤ t)
    (nonzero : old w s t ≠ 0) : Gap w s (prior w s (pos w s t) t) t := by
  have seen : Seen w s t := by
    apply Classical.byContradiction
    intro miss
    have live : Live w s 0 t := by
      have a : ∀ i, 0 ≤ i → i < t → pos w s i ≠ pos w s t :=
        fun i _ hi eq => miss ⟨i,hi,eq⟩
      refine ⟨Nat.zero_le _,?_,a⟩
      rw [← untouched (Nat.zero_le t) a]
      exact nonzero
    have := done t live
    omega
  obtain ⟨lt,hit⟩ := prior_hit w s (pos w s t) t seen
  exact ⟨lt,hit,(prior_lt _ _ _ (by omega : 0 < prior w s (pos w s t) t+1) t).mp
    (Nat.lt_succ_self _),nonzero⟩

theorem crosses {T t : Nat} (ht : T ≤ t) (h : 0 < weight w s T t) :
    old w s t ≠ 0 ∧ prior w s (pos w s t) t < T := by
  unfold weight at h
  rw [Nat.min_eq_left ht] at h
  split at h <;> omega

theorem total_bound (f : Nat → Nat) (m d : Nat)
    (h : ∀ k, 0 < f k → k < d ∧ f k ≤ d) :
    total m f ≤ min m d * d := by
  induction m with
  | zero => simp [total]
  | succ m ih =>
    rw [total]
    by_cases le : m < d
    · rw [Nat.min_eq_left le, Nat.succ_mul]
      rw [Nat.min_eq_left (Nat.le_of_lt le)] at ih
      by_cases p : 0 < f m
      · have := h m p; omega
      omega
    · rw [Nat.min_eq_right (by omega)] at ih
      rw [Nat.min_eq_right (by omega)]
      have p : ¬ 0 < f m := fun l => le (h m l).1
      omega

variable (a : Shape)

/-- At large T, all intervals crossing T end before 2T. Their starts and
ends lie within the same peak window measured at 2T. -/
theorem right_window (fit : Fits a w s) {T : Nat}
    (done : Complete w s 0 T) (big : 4*scale a ≤ T)
    (k : Nat) (positive : 0 < weight w s T (T+k)) :
    k < peak w s (2*T) ∧ weight w s T (T+k) ≤ peak w s (2*T) := by
  obtain ⟨nz,pr⟩ := crosses (by omega : T ≤ T+k) positive
  have g := late_gap done (by omega : T ≤ T+k) nz
  let t := T+k
  let i := prior w s (pos w s t) t
  have il : i < T := pr
  have bound : t < 2*T := by
    apply Classical.byContradiction
    intro hn
    have e : t < 2*(t-i) := by omega
    have hi : t < t+1 := by omega
    have l : t-i ≤ peak w s (t+1) :=
      (peak_spec w s _).2 _ (Or.inr ⟨i,t,g,hi,rfl⟩)
    have s1 := Nat.pow_lt_pow_left e (by decide : 2 ≠ 0)
    have s2 : (2*(t-i))^2 = 4*(t-i)^2 := by grind
    have s3 : (t-i)^2 ≤ scale a * (t+1) :=
      Nat.le_trans (Nat.pow_le_pow_left l 2) (upper a fit (t+1))
    have s4 : scale a*(t+1) ≤ scale a*(2*t) :=
      Nat.mul_le_mul_left _ (by omega)
    have s5 := Nat.mul_le_mul_right t (show 8*scale a ≤ t by omega)
    have s6 : 4*(scale a*(2*t)) = 8*scale a*t := by grind
    rw [Nat.pow_two t] at s1
    omega
  have l : t-i ≤ peak w s (2*T) :=
    (peak_spec w s _).2 _ (Or.inr ⟨i,t,g,bound,rfl⟩)
  unfold weight
  rw [ite_eq_left nz, Nat.min_eq_left (by omega)]
  change k < _ ∧ T-i ≤ _
  dsimp [t] at l
  omega

theorem right_linear (fit : Fits a w s) {T : Nat}
    (done : Complete w s 0 T) (big : 4*scale a ≤ T) (R : Nat) :
    total (R-T) (fun k => weight w s T (T+k)) ≤ 2*scale a*T := by
  apply Nat.le_trans (total_bound _ _ _ (right_window a fit done big))
  let d := peak w s (2*T)
  apply Nat.le_trans (Nat.mul_le_mul_right d (Nat.min_le_right (R-T) d))
  have hi := upper a fit (2*T)
  rw [Nat.pow_two] at hi
  exact Nat.le_trans hi (Nat.le_of_eq (by grind))

theorem freeze_initial {T R : Nat} (done : Complete w s 0 T) (tr : T ≤ R) :
    total R (initial w s) = total T (initial w s) := by
  obtain ⟨n,rfl⟩ := Nat.exists_eq_add_of_le tr
  clear tr
  induction n with
  | zero => rfl
  | succ n ih =>
    have x : initial w s (T+n) = 0 := by
      unfold initial
      split
      · rename_i h
        have g := late_gap done (by omega : T ≤ T+n) h.1
        exact False.elim (h.2 ⟨_,g.earlier,g.same⟩)
      · rfl
    rw [← Nat.add_assoc, total_succ, ih, x, Nat.add_zero]

/-- The difference between accumulated live-site cost and completed ages
is bounded by a fixed initial cost and a linear error. -/
theorem live_linear (fit : Fits a w s) (paint : Painted s) :
    ∃ N I, ∀ T, N ≤ T →
      total T (age w s) + I ≤ total T (fun i => liveCount w s paint (i+1)) ∧
      total T (fun i => liveCount w s paint (i+1)) ≤
        total T (age w s) + I + 2*scale a*T := by
  obtain ⟨M,done⟩ := complete_exists w s paint 0
  refine ⟨M+4*scale a,total M (initial w s),fun T ht => ?_⟩
  obtain ⟨R,_,ident⟩ := full_identity w s paint T
  rw [ident R (Nat.le_refl _), freeze_initial done (by omega : M ≤ T)]
  have thenDone : Complete w s 0 T := fun j h => Nat.lt_of_lt_of_le (done j h) (by omega)
  have h := right_linear a fit thenDone (by omega) R
  omega

end TurmiteLean.Highways.Memory.Square
