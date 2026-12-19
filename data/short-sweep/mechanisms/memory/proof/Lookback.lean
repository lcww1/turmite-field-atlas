import Square

namespace TurmiteLean.Highways.Memory.Square
variable {w : Word} {s : State}

/-- The previous departure exists and the later read is nonzero.
Unmatched initial pigment is excluded from the numerical age. -/
structure Gap (w : Word) (s : State) (i t : Nat) : Prop where
  earlier : i < t
  same : pos w s i = pos w s t
  next : ∀ r, i < r → r < t → pos w s r ≠ pos w s t
  nonzero : old w s t ≠ 0

theorem Gap.criterion {i t : Nat} (g : Gap w s i t) (d : Nat) :
    LongRead w s d t ↔ d < t-i := by
  have := g.earlier
  constructor
  · intro h
    apply Classical.byContradiction
    intro hh
    exact h.2 i g.earlier (by omega) g.same
  · exact fun h => ⟨g.nonzero, fun r hr bound => g.next r (by omega) hr⟩

theorem increment {i t : Nat} {z : Cell}
    (hi : pos w s i = z) (ht : pos w s t = z)
    (order : i < t) (away : ∀ k, i < k → k < t → pos w s k ≠ z) :
    old w s t = (old w s i + 1) % w.turns.length := by
  change ink w s t (pos w s t) = _
  rw [ht, untouched order (fun k hk hu => away k hk hu), next_ink, hi, ite_eq_left rfl]

variable (a : Shape)

theorem colours (fit : Fits a w s) (n : Nat) :
    old w s (clock a n) = 0 ∧ old w s (clock a n+4) = 1 ∧
    old w s (clock a n+ret a n) = 2 := by
  have h₀ : pos w s (clock a n) = corner a n := marker a fit n 0 (by omega)
  have h₄ := marker a fit n 4 (by omega)
  have h₂ := marker a fit n (ret a n) (by omega)
  have low := ret_lt a n
  have letters := fit.alphabet
  have e₀ : old w s (clock a n) = 0 := by
    change ink w s (clock a n) (pos w s (clock a n)) = _
    rw [h₀, untouched (Nat.zero_le _) (fun k _ hk => fresh a fit n k hk)]
    exact fit.ray n
  have e₄ : old w s (clock a n+4) = 1 := by
    have e := increment h₀ h₄ (by omega) (by
      intro k kl kr
      obtain ⟨j,rfl⟩ := Nat.exists_eq_add_of_le (Nat.le_of_lt kl)
      exact avoid a fit n j (by omega) (by omega) (by omega))
    rw [e,e₀,Nat.mod_eq_of_lt (by omega)]
  have e₂ : old w s (clock a n+ret a n) = 2 := by
    have e := increment h₄ h₂ (by omega) (by
      intro k kl kr
      obtain ⟨j,rfl⟩ := Nat.exists_eq_add_of_le (show clock a n ≤ k by omega)
      exact avoid a fit n j (by omega) (by omega) (by omega))
    rw [e,e₄,Nat.mod_eq_of_lt (by omega)]
  exact ⟨e₀,e₄,e₂⟩

theorem witness (fit : Fits a w s) (n : Nat) :
    Gap w s (clock a n+4) (clock a n + ret a n) := by
  have := ret_lt a n
  have hh := marker a fit n (ret a n) (by omega)
  refine ⟨by omega,(marker a fit n 4 (by omega)).trans hh.symm,?_,?_⟩
  · intro k kl kr
    obtain ⟨j,rfl⟩ := Nat.exists_eq_add_of_le (show clock a n ≤ k by omega)
    rw [hh]
    exact avoid a fit n j (by omega) (by omega) (by omega)
  · rw [(colours a fit n).2.2]; decide

theorem long_iff (fit : Fits a w s) (n d : Nat) :
    LongRead w s d (clock a n + ret a n) ↔ d < a.C-4+a.A*n := by
  rw [(witness a fit n).criterion]
  have := a.hC
  unfold ret
  omega

theorem unbounded (fit : Fits a w s) (ha : 0 < a.A) : ¬ BoundedMemory w s := by
  rintro ⟨d,t,short⟩
  let n := d+t+1
  have e := Nat.mul_le_mul_right n ha
  change 1*n ≤ _ at e
  rw [Nat.one_mul] at e
  have hl : d < a.C-4+a.A*n := by dsimp [n] at *; omega
  have hu : t ≤ clock a n+ret a n := by
    unfold ret
    dsimp [n] at *
    omega
  exact short _ hu ((long_iff a fit n d).mpr hl)

theorem no_highway (fit : Fits a w s) (ha : 0 < a.A) (paint : Painted s) :
    ¬ Highway w s := fun h => unbounded a fit ha (h.memory paint)

def Attained (w : Word) (s : State) (T d : Nat) : Prop :=
  d = 0 ∨ ∃ i t, Gap w s i t ∧ t < T ∧ d = t-i

theorem best_exists (w : Word) (s : State) (T : Nat) :
    ∃ m, Attained w s T m ∧ ∀ d, Attained w s T d → d ≤ m := by
  have best_upto : ∀ n, ∃ m, Attained w s T m ∧ ∀ d, d ≤ n → Attained w s T d → d ≤ m := by
    intro n
    induction n with
    | zero => exact ⟨0,Or.inl rfl,fun _ h _ => h⟩
    | succ n ih =>
      by_cases e : Attained w s T (n+1)
      · exact ⟨n+1,e,fun _ hd _ => hd⟩
      obtain ⟨m,hm,h⟩ := ih
      refine ⟨m,hm,fun d hd a => h d ?_ a⟩
      have ne : d ≠ n+1 := fun he => e (he ▸ a)
      omega
  obtain ⟨m,hm,h⟩ := best_upto T
  refine ⟨m, hm, fun d a => h d ?_ a⟩
  rcases a with rfl|⟨i,t,_,ht,rfl⟩ <;> omega

noncomputable def peak (w : Word) (s : State) (T : Nat) :=
  Classical.choose (best_exists w s T)

theorem peak_spec (w : Word) (s : State) (T : Nat) :
    Attained w s T (peak w s T) ∧ ∀ d, Attained w s T d → d ≤ peak w s T :=
  Classical.choose_spec (best_exists w s T)

end TurmiteLean.Highways.Memory.Square
