import Lookback

/-!
Count the live sites at each cut. A site is live when it is nonzero and
will be read in the future. At cut u, the read at time u still lies ahead.
The observable is defined by hindsight. No dynamics beyond the literal
update law are required.
-/
namespace TurmiteLean.Highways.Memory.Square

variable {w : Word} {s : State}

def total (N : Nat) (f : Nat → Nat) : Nat :=
  match N with
  | 0 => 0
  | n+1 => total n f + f n

theorem total_ext {f g : Nat → Nat} {N : Nat}
    (e : ∀ i, i < N → f i = g i) : total N f = total N g := by
  induction N with
  | zero => rfl
  | succ N ih =>
    rw [total,total, e N (by omega), ih (fun i hi => e i (by omega))]

theorem total_add (N : Nat) (f g : Nat → Nat) :
    total N (fun i => f i + g i) = total N f + total N g := by
  induction N with
  | zero => rfl
  | succ N ih => rw [total,total,total,ih]; omega

theorem total_succ (N : Nat) (f : Nat → Nat) :
    total (N+1) f = total N f + f N := rfl

theorem transpose (N M : Nat) (f : Nat → Nat → Nat) :
    total N (fun i => total M (f i)) =
      total M (fun j => total N (fun i => f i j)) := by
  induction N with
  | zero =>
    induction M with
    | zero => rfl
    | succ M ih =>
      change 0 = total M _ + 0
      exact ih
  | succ N ih =>
    rw [total_succ,ih]
    exact (total_add M (fun j => total N (fun i => f i j)) (f N)).symm

theorem total_split {T R : Nat} (h : T ≤ R) (f : Nat → Nat) :
    total R f = total T f + total (R-T) (fun k => f (T+k)) := by
  obtain ⟨j,rfl⟩ := Nat.exists_eq_add_of_le h
  rw [Nat.add_sub_cancel_left]
  induction j with
  | zero => simp [total]
  | succ j ih =>
    rw [← Nat.add_assoc, total_succ, total_succ j, ih (by omega), Nat.add_assoc]

/-- A visit time uniquely identifies a live site by its NEXT departure. -/
def Live (w : Word) (s : State) (u t : Nat) : Prop :=
  u ≤ t ∧ ink w s u (pos w s t) ≠ 0 ∧
  ∀ i, u ≤ i → i < t → pos w s i ≠ pos w s t

theorem first {u j : Nat} (h : u ≤ j) (z : Cell) (hit : pos w s j = z) :
    ∃ t, u ≤ t ∧ pos w s t = z ∧ ∀ i, u ≤ i → i < t → pos w s i ≠ z := by
  induction j using Nat.strongRecOn with
  | ind j ih =>
    by_cases k : ∃ i, u ≤ i ∧ i < j ∧ pos w s i = z
    · obtain ⟨i,i₁,i₂,e⟩ := k
      exact ih i i₂ i₁ e
    · exact ⟨j,h,hit,fun i h₁ h₂ e => k ⟨i,h₁,h₂,e⟩⟩

theorem live_iff (w : Word) (s : State) (u : Nat) (z : Cell) :
    (∃ t, Live w s u t ∧ pos w s t = z) ↔
    ink w s u z ≠ 0 ∧ ∃ j, u ≤ j ∧ pos w s j = z := by
  constructor
  · rintro ⟨t,⟨e,h,_⟩,rfl⟩
    exact ⟨h,t,e,rfl⟩
  · rintro ⟨pigment,j,e,g⟩
    obtain ⟨t,tu,tz,one⟩ := first (w:=w) (s:=s) e z g
    clear g
    subst z
    exact ⟨t,⟨tu,pigment,one⟩,rfl⟩

theorem unique_live {u i j : Nat} (x : Live w s u i) (y : Live w s u j)
    (same : pos w s i = pos w s j) : i = j := by
  have l : ¬ i < j := fun h => y.2.2 i x.1 h same
  have r : ¬ j < i := fun h => x.2.2 j y.1 h same.symm
  omega

/-- Previous visit index, taking 0 also for no previous visit. -/
def prior (w : Word) (s : State) (z : Cell) : Nat → Nat
  | 0 => 0
  | t+1 => if pos w s t = z then t else prior w s z t

theorem prior_lt (w : Word) (s : State) (z : Cell) {u : Nat} (hu : 0 < u) (t : Nat) :
    prior w s z t < u ↔ ∀ i, u ≤ i → i < t → pos w s i ≠ z := by
  induction t with
  | zero => simp [prior,hu]
  | succ t ih =>
    rw [prior]
    split
    · rename_i he
      constructor
      · intro h i hl hr; omega
      · intro g
        apply Classical.byContradiction
        intro h
        exact g t (by omega) (by omega) he
    · rename_i he
      rw [ih]
      constructor
      · intro h i hl hr
        by_cases e : i=t
        · exact e.symm ▸ he
        exact h i hl (by omega)
      · exact fun h i hi hj => h i hi (by omega)

theorem prior_zero (w : Word) (s : State) (z : Cell) (t : Nat)
    (fresh : ∀ j, j < t → pos w s j ≠ z) : prior w s z t = 0 := by
  have := (prior_lt w s z (u:=1) (by decide) t).mpr (fun i _ hi => fresh i hi)
  omega

theorem prior_gap {i t : Nat} (gap : Gap w s i t) :
    prior w s (pos w s t) t = i := by
  have upper := (prior_lt w s (pos w s t) (u:=i+1) (by omega) t).mpr gap.next
  by_cases h : i=0
  · omega
  have lower : ¬ prior w s (pos w s t) t < i := by
    intro l
    exact (prior_lt _ _ _ (by omega : 0<i) _).mp l i (by omega) gap.earlier gap.same
  omega

def Seen (w : Word) (s : State) (t : Nat) : Prop :=
  ∃ i, i < t ∧ pos w s i = pos w s t

open Classical in
noncomputable def age (w : Word) (s : State) (t : Nat) : Nat :=
  if old w s t ≠ 0 ∧ Seen w s t then t - prior w s (pos w s t) t else 0

open Classical in
noncomputable def initial (w : Word) (s : State) (t : Nat) : Nat :=
  if old w s t ≠ 0 ∧ ¬ Seen w s t then t else 0

theorem gap_age {i t : Nat} (gap : Gap w s i t) : age w s t = t-i := by
  have g : old w s t ≠ 0 ∧ Seen w s t := ⟨gap.nonzero,i,gap.earlier,gap.same⟩
  rw [age,ite_eq_left g,prior_gap gap]

def weight (w : Word) (s : State) (T t : Nat) : Nat :=
  if old w s t ≠ 0 then min T t - prior w s (pos w s t) t else 0

theorem closed {T t : Nat} (h : t < T) :
    weight w s T t = age w s t + initial w s t := by
  unfold weight age initial
  rw [Nat.min_eq_right (by omega)]
  by_cases e : Seen w s t
  · simp [e]
  · have g := prior_zero w s (pos w s t) t (fun i hi eq => e ⟨i,hi,eq⟩)
    simp [e,g]

open Classical in
noncomputable def entry (w : Word) (s : State) (u t : Nat) : Nat :=
  if Live w s u t then 1 else 0

theorem live_characterisation {u t : Nat} (hu : 0 < u) :
    Live w s u t ↔ u ≤ t ∧ old w s t ≠ 0 ∧ prior w s (pos w s t) t < u := by
  rw [prior_lt _ _ _ hu]
  constructor
  · rintro ⟨e,p,k⟩
    refine ⟨e,?_,k⟩
    change ink w s t (pos w s t) ≠ 0
    rw [untouched e k]
    exact p
  · rintro ⟨e,p,k⟩
    exact ⟨e,by rw [← untouched e k]; exact p,k⟩

theorem lifetime (w : Word) (s : State) (T t : Nat) :
    total T (fun i => entry w s (i+1) t) = weight w s T t := by
  induction T with
  | zero => simp [total, weight]
  | succ T ih =>
    rw [total_succ,ih,entry]
    simp only [weight,live_characterisation (by omega : 0 < T+1)]
    split <;> split <;> omega

/-- Counts all live sites between cut u and the exclusive right endpoint R. -/
noncomputable def liveTo (w : Word) (s : State) (R u : Nat) :=
  total R (entry w s u)

theorem finite_identity (w : Word) (s : State) {T R : Nat} (h : T ≤ R) :
    total T (fun i => liveTo w s R (i+1)) =
      total T (age w s) + total T (initial w s) +
      total (R-T) (fun k => weight w s T (T+k)) := by
  unfold liveTo
  rw [transpose T R (fun i => entry w s (i+1))]
  have e : total R (fun t => total T (fun i => entry w s (i+1) t)) =
      total R (weight w s T) := total_ext (fun t _ => lifetime w s T t)
  rw [e,total_split h,← total_add]
  congr 1
  exact total_ext (fun i hi => closed hi)

/-- All live sites at u have their identifying departure strictly before R. -/
def Complete (w : Word) (s : State) (u R : Nat) : Prop :=
  ∀ t, Live w s u t → t < R

theorem complete_list (w : Word) (s : State) (u : Nat) (cs : List Cell) :
    ∃ R, ∀ t, Live w s u t → pos w s t ∈ cs → t < R := by
  induction cs with
  | nil => exact ⟨0,fun t _ h => False.elim (List.not_mem_nil h)⟩
  | cons c cs ih =>
    obtain ⟨R,b⟩ := ih
    by_cases e : ∃ j, Live w s u j ∧ pos w s j = c
    · obtain ⟨j,hj,rfl⟩ := e
      refine ⟨R+j+1,fun t ht hh => ?_⟩
      rcases List.mem_cons.mp hh with h|h
      · have := unique_live ht hj h; omega
      · have := b t ht h; omega
    · refine ⟨R,fun t ht hh => ?_⟩
      rcases List.mem_cons.mp hh with h|h
      · exact False.elim (e ⟨t,ht,h⟩)
      · exact b t ht h

theorem complete_exists (w : Word) (s : State) (paint : Painted s) (u : Nat) :
    ∃ R, Complete w s u R := by
  obtain ⟨cs,zero⟩ := painted_walk w paint u
  obtain ⟨R,h⟩ := complete_list w s u cs
  refine ⟨R,fun t ht => h t ht ?_⟩
  exact Classical.byContradiction (fun f => ht.2.1 (zero _ f))

theorem live_extend {u M N : Nat} (e : Complete w s u M) (le : M ≤ N) :
    liveTo w s N u = liveTo w s M u := by
  obtain ⟨j,rfl⟩ := Nat.exists_eq_add_of_le le
  clear le
  unfold liveTo
  induction j with
  | zero => rfl
  | succ j ih =>
    have a : ¬ Live w s u (M+j) := by intro h; have := e _ h; omega
    rw [← Nat.add_assoc,total_succ,entry,ite_eq_right a,Nat.add_zero,ih]

noncomputable def liveCount (w : Word) (s : State) (paint : Painted s) (u : Nat) :=
  liveTo w s (Classical.choose (complete_exists w s paint u)) u

theorem count_eq (paint : Painted s) {R u : Nat} (done : Complete w s u R) :
    liveCount w s paint u = liveTo w s R u := by
  let M := Classical.choose (complete_exists w s paint u)
  have em : Complete w s u M := Classical.choose_spec (complete_exists w s paint u)
  exact (live_extend em (Nat.le_max_left M R)).symm.trans
    (live_extend done (Nat.le_max_right M R))

theorem cover_cuts (w : Word) (s : State) (paint : Painted s) (T : Nat) :
    ∃ R, T ≤ R ∧ ∀ i, i < T → Complete w s (i+1) R := by
  induction T with
  | zero => exact ⟨0,by omega,fun i h => by omega⟩
  | succ T ih =>
    obtain ⟨R,h,e⟩ := ih
    obtain ⟨P,f⟩ := complete_exists w s paint (T+1)
    refine ⟨R+P+1,by omega,fun i hi j hj => ?_⟩
    by_cases he : i = T
    · subst i
      have := f j hj
      omega
    have := e i (by omega) j hj
    omega

/-- For the full, hindsight-defined live count on cuts 1 through T, take
any sufficiently remote right boundary. The two correction terms account
for initial paint and for sites whose next read is at or beyond T. -/
theorem full_identity (w : Word) (s : State) (paint : Painted s) (T : Nat) :
    ∃ R₀, T ≤ R₀ ∧ ∀ R, R₀ ≤ R →
    total T (fun i => liveCount w s paint (i+1)) =
      total T (age w s) + total T (initial w s) +
      total (R-T) (fun k => weight w s T (T+k)) := by
  obtain ⟨R₀,h,e⟩ := cover_cuts w s paint T
  refine ⟨R₀,h,fun R hr => ?_⟩
  apply Eq.trans _ (finite_identity w s (show T ≤ R by omega))
  apply total_ext
  intro i hi
  exact count_eq paint (fun j hj => Nat.lt_of_lt_of_le (e i hi j hj) hr)

end TurmiteLean.Highways.Memory.Square
