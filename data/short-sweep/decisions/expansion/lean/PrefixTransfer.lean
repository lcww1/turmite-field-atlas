import TurmiteLean.Highways.Memory.Common

/-!
# Exact prefix tests for literal trajectories and prepared starts

The counter starts at the cell's actual initial colour. Thereafter it counts
every departure at that cell, retaining all traversals of the palette.
Only a read reduces it modulo the word length.
-/

namespace TurmiteLean.Highways.Transfer
open Memory

def tally (w : Word) (s : State) (z : Cell) : Nat → Nat
  | 0 => s.symbols z
  | t+1 => tally w s z t + if pos w s t = z then 1 else 0

def select (w : Word) (k : Nat) : Rotor := letter w (k % w.turns.length)

def Agrees (w u : Word) (K : Nat) : Prop := ∀ k, k < K → select w k = select u k

def Bounded (w : Word) (s : State) (K : Nat) : Prop :=
  ∀ t, tally w s (pos w s t) t < K

def Attained (w : Word) (s : State) (K : Nat) : Prop :=
  ∃ z t, K ≤ tally w s z t

/-- Arbitrarily far sites with K departures. Requested regions can include
the whole seed, so a site with K fresh visits is guaranteed. -/
def Far (w : Word) (s : State) (K : Nat) : Prop :=
  ∀ cs : List Cell, ∃ z t, z ∉ cs ∧ K ≤ tally w s z t

def Same (w : Word) (s : State) (u : Word) (r : State) : Prop :=
  s.heading = r.heading ∧ ∀ t, pos w s t = pos u r t

def Project (u : Word) (s : State) : State :=
  {s with symbols := fun z => s.symbols z % u.turns.length}

def Realized (w : Word) (s : State) (u : Word) : Prop :=
  ∃ r : State, Valid u r ∧ Painted r ∧ Same w s u r

variable {w u : Word} {s r : State} {K : Nat}

theorem project_valid (u : Word) (s : State) : Valid u (Project u s) :=
  fun _ => Nat.mod_lt _ (List.length_pos_iff.mpr u.nonempty)

theorem project_painted (u : Word) (paint : Painted s) : Painted (Project u s) := by
  obtain ⟨l,hl⟩ := paint
  refine ⟨l, fun z h => ?_⟩
  simp only [Project,hl _ h,Nat.zero_mod]

theorem material (hv : Valid w s) (z : Cell) (t : Nat) :
    ink w s t z = tally w s z t % w.turns.length := by
  induction t with
  | zero =>
    change s.symbols z = s.symbols z % _
    exact (Nat.mod_eq_of_lt (hv z)).symm
  | succ t ih =>
    rw [next_ink,tally]
    by_cases he : pos w s t = z
    · subst z
      rw [ite_eq_left rfl,ite_eq_left rfl]
      change (ink w s t (pos w s t) + 1) % _ = _
      rw [ih,Nat.mod_add_mod]
    · rw [ite_eq_right (Ne.symm he),ite_eq_right he,Nat.add_zero,ih]

theorem select_old (hv : Valid w s) (t : Nat) :
    letter w (old w s t) = select w (tally w s (pos w s t) t) :=
  congrArg (letter w) (material hv _ _)

private theorem project_until (hv : Valid w s) (u : Word) (T : Nat)
    (agree : ∀ t, t < T → select w (tally w s (pos w s t) t) =
      select u (tally w s (pos w s t) t)) :
    pos w s T = pos u (Project u s) T ∧ dir w s T = dir u (Project u s) T ∧
    ∀ z, ink u (Project u s) T z = tally w s z T % u.turns.length := by
  induction T with
  | zero => exact ⟨rfl,rfl,fun _ => rfl⟩
  | succ t ih =>
    obtain ⟨hp,hd,hi⟩ := ih (fun i h => agree i (by omega))
    have read : old u (Project u s) t = tally w s (pos w s t) t % u.turns.length := by
      have := hi (pos w s t)
      rw [hp] at this
      rw [hp]
      exact this
    have hh : dir w s (t+1) = dir u (Project u s) (t+1) := by
      rw [next_dir,next_dir u,select_old hv,agree t (by omega),read,hd];rfl
    refine ⟨?_,hh,fun z => ?_⟩
    · rw [next_pos,next_pos u,hp,hh]
    · rw [next_ink,tally,←hp,read]
      by_cases hc : pos w s t = z
      · subst z
        rw [ite_eq_left rfl,ite_eq_left rfl,Nat.mod_add_mod]
      · rw [ite_eq_right (Ne.symm hc),ite_eq_right hc,Nat.add_zero,hi]

theorem projected_same (hv : Valid w s) (bound : Bounded w s K) (agree : Agrees w u K) :
    Same w s u (Project u s) :=
  ⟨rfl,fun T => (project_until hv u T (fun t _ => agree _ (bound t))).1⟩

private theorem read_each {z : Cell} {T : Nat} (hz : s.symbols z = 0) {j : Nat}
    (hj : j < tally w s z T) : ∃ t, t < T ∧ pos w s t = z ∧ tally w s z t = j := by
  induction T with
  | zero => rw [tally,hz] at hj;omega
  | succ t ih =>
    by_cases h : j < tally w s z t
    · obtain ⟨i,lt,he,hi⟩ := ih h
      exact ⟨i,by omega,he,hi⟩
    · rw [tally] at hj
      split at hj <;> rename_i eq
      · exact ⟨t,by omega,eq,by omega⟩
      · omega

private theorem same_tally (same : Same w s u r) {z : Cell} (eq : s.symbols z = r.symbols z)
    (t : Nat) : tally w s z t = tally u r z t := by
  induction t with
  | zero => exact eq
  | succ t ih => simp only [tally,ih,same.2 t]

private theorem same_direction (same : Same w s u r) (t : Nat) :
    dir w s t = dir u r t := by
  cases t with
  | zero => exact same.1
  | succ t =>
    have eq := same.2 (t+1)
    rw [next_pos,next_pos u,same.2 t] at eq
    cases he : dir w s (t+1) <;> cases hf : dir u r (t+1) <;>
      rw [he,hf] at eq <;> simp only [neighbour,Prod.mk.injEq] at eq <;> first | rfl | omega

private theorem same_turn (hw : Valid w s) (hu : Valid u r) (same : Same w s u r) (t : Nat) :
    select w (tally w s (pos w s t) t) = select u (tally u r (pos u r t) t) := by
  have eq := same_direction same (t+1)
  rw [next_dir,next_dir u,select_old hw,select_old hu,same_direction same t] at eq
  generalize select w (tally w s (pos w s t) t) = a at *
  generalize select u (tally u r (pos u r t) t) = b at *
  generalize dir u r t = d at eq
  cases d <;> cases a <;> cases b <;> first | rfl | contradiction

theorem forced (hw : Valid w s) (hu : Valid u r) (same : Same w s u r)
    {z : Cell} {T : Nat} (hs : s.symbols z = 0) (hr : r.symbols z = 0)
    (full : K ≤ tally w s z T) : Agrees w u K := by
  intro j hj
  obtain ⟨t,_,hz,eq⟩ := read_each hs (Nat.lt_of_lt_of_le hj full)
  have h := same_turn hw hu same t
  rw [←same.2 t,hz,← same_tally same (hs.trans hr.symm) t,eq] at h
  exact h

/-- Exact transfer from blank, including the whole prelude. -/
theorem blank_iff (bound : Bounded w blank K) (hit : Attained w blank K) (u : Word) :
    (∀ t, (orbit w t).cell = (orbit u t).cell) ↔ Agrees w u K := by
  have ident : Project u blank = blank := by simp [Project,blank]
  constructor
  · intro hs
    have he : Same w blank u blank := ⟨rfl,by simpa only [pos,walk_blank] using hs⟩
    obtain ⟨z,T,full⟩ := hit
    exact forced (valid_blank w) (valid_blank u) he (z:=z) (T:=T) rfl rfl full
  · intro ha t
    have he := (projected_same (valid_blank w) bound ha).2 t
    simpa only [ident,pos,walk_blank] using he

/-- Exact transfer of a prepared trajectory, allowing arbitrary finite paint
at the new palette length. Position and initial heading are fixed. -/
theorem prepared_iff (hv : Valid w s) (paint : Painted s) (bound : Bounded w s K)
    (far : Far w s K) (u : Word) : Realized w s u ↔ Agrees w u K := by
  constructor
  · rintro ⟨r,hr,pr,same⟩
    obtain ⟨cs,hcs⟩ := paint
    obtain ⟨xs,hxs⟩ := pr
    obtain ⟨z,t,hz,full⟩ := far (cs++xs)
    simp only [List.mem_append,not_or] at hz
    exact forced hv hr same (hcs z hz.1) (hxs z hz.2) full
  · intro agree
    exact ⟨Project u s,project_valid _ _,project_painted u paint,projected_same hv bound agree⟩

private theorem projected_blank (u : Word) : Project u blank = blank := by
  simp [Project,blank]

/-- The finite word of actual decisions needed before the free suffix. -/
def unwind (w : Word) (K : Nat) : List Rotor :=
  (List.range K).map (select w)

def appendAny (w : Word) (K : Nat) (hk : 0 < K) (suffix : List Rotor) : Word where
  turns := unwind w K ++ suffix
  nonempty := by
    apply List.length_pos_iff.mp
    simp only [List.length_append,unwind,List.length_map,List.length_range]
    omega

theorem fixes (w : Word) (hk : 0 < K) (suffix : List Rotor) :
    Agrees w (appendAny w K hk suffix) K := by
  intro i hi
  have he : (unwind w K).length = K := by simp [unwind]
  have lt : i < (appendAny w K hk suffix).turns.length := by
    simp only [appendAny,List.length_append,he]
    omega
  unfold select letter
  rw [Nat.mod_eq_of_lt lt,List.getElem?_eq_getElem lt]
  simp only [appendAny,List.getElem_append_left (show i < (unwind w K).length by omega)]
  simp only [unwind,List.getElem_map,List.getElem_range]
  rfl

/-- Arbitrary finite extensions of the unrolled prefix preserve the
position at every physical clock, including the original transient. -/
theorem all_suffixes (bound : Bounded w blank K) (hk : 0 < K) (suffix : List Rotor) (t : Nat) :
    (orbit w t).cell = (orbit (appendAny w K hk suffix) t).cell := by
  have h := (projected_same (valid_blank w) bound (fixes w hk suffix)).2 t
  simpa only [projected_blank,pos,walk_blank] using h

private theorem distinct_step (c : Cell) (d : Side) {l r : Rotor} (ne : l ≠ r) :
    neighbour c (Parity.turn l d) ≠ neighbour c (Parity.turn r d) := by
  intro eq
  cases l <;> cases r <;> cases d <;> first | contradiction |
    (simp only [Parity.turn,Parity.turnLeft,Parity.turnRight,neighbour,Prod.mk.injEq] at eq
     omega)

/-- As soon as a fresh rank is used, flipping its decision changes the
next position. K here is the zero-based rank, one less than prefix length. -/
theorem first_failure {T : Nat} (ha : Agrees w u K) (hne : select w K ≠ select u K)
    (prior : ∀ t, t < T → tally w blank (pos w blank t) t < K)
    (hits : tally w blank (pos w blank T) T = K) :
    (∀ t, t ≤ T → pos w blank t = pos u blank t) ∧
      pos w blank (T+1) ≠ pos u blank (T+1) := by
  have agrees : ∀ t, t ≤ T → pos w blank t = pos u blank t ∧
      dir w blank t = dir u blank t ∧
      ∀ z, ink u blank t z = tally w blank z t % u.turns.length := by
    intro t ht
    have h := project_until (valid_blank w) u t (fun j hj => ha _ (prior j (by omega)))
    rw [projected_blank] at h
    exact h
  obtain ⟨hp,hd,hi⟩ := agrees T (Nat.le_refl _)
  have hr : letter u (old u blank T) = select u K := by
    unfold select
    change letter u (ink u blank T (pos u blank T)) = _
    rw [hi,←hp,hits]
  refine ⟨fun t ht => (agrees t ht).1,?_⟩
  rw [next_pos,next_pos u,next_dir,next_dir u,hp,hd,hr,select_old (valid_blank w),hits]
  exact distinct_step _ _ hne

end TurmiteLean.Highways.Transfer
