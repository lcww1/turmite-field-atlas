import Cuts

/-!
One-step accounting for the number of live sites. The current old colour
removes one live site if nonzero. A write adds one only if nonzero and
eventually read. No apparent change of head position is used as a proxy.
-/
namespace TurmiteLean.Highways.Memory.Square

variable {w : Word} {s : State}

open Classical in
noncomputable def flag (A : Prop) : Nat := if A then 1 else 0

def Returns (w : Word) (s : State) (u : Nat) :=
  ink w s (u+1) (pos w s u) ≠ 0 ∧ ∃ t, u < t ∧ pos w s t = pos w s u

noncomputable def takeOut (w : Word) (s : State) (u t : Nat) :=
  flag (t = u ∧ old w s u ≠ 0)

noncomputable def putIn (w : Word) (s : State) (u t : Nat) :=
  flag (Live w s (u+1) t ∧ pos w s t = pos w s u)

theorem step_entry (w : Word) (s : State) (u t : Nat) :
    entry w s u t + putIn w s u t =
    entry w s (u+1) t + takeOut w s u t := by
  have split : Live w s u t ↔ (t = u ∧ old w s u ≠ 0) ∨
      (Live w s (u+1) t ∧ pos w s t ≠ pos w s u) := by
    constructor
    · rintro ⟨e,p,miss⟩
      by_cases eq : t = u
      · subst t; exact Or.inl ⟨rfl,p⟩
      have ne := Ne.symm (miss u (by omega) (by omega))
      refine Or.inr ⟨⟨by omega,?_,fun k hl hh => miss k (by omega) hh⟩,ne⟩
      rw [next_ink,ite_eq_right ne]
      exact p
    · rintro (⟨rfl,p⟩|⟨⟨e,p,miss⟩,ne⟩)
      · exact ⟨by omega,p,fun i hl hr => by omega⟩
      rw [next_ink,ite_eq_right ne] at p
      refine ⟨by omega,p,fun i hl hh => ?_⟩
      by_cases he : i = u
      · subst i; exact Ne.symm ne
      exact miss i (by omega) hh
  unfold entry putIn takeOut flag
  by_cases l : Live w s (u+1) t
  · have ne : t ≠ u := by have := l.1; omega
    by_cases eq : pos w s t = pos w s u
    · have h : ¬ Live w s u t := by rw [split];simp [eq,ne]
      simp [h,eq,l,ne]
    · have h := split.mpr (Or.inr ⟨l,eq⟩)
      simp [h,l,ne,eq]
  · have h : Live w s u t ↔ t = u ∧ old w s u ≠ 0 := by rw [split];simp [l]
    simp [l,h]

theorem flags (f : Nat → Prop) (R : Nat)
    (unique : ∀ i j, f i → f j → i=j) :
    total R (fun i => flag (f i)) = flag (∃ i, i < R ∧ f i) := by
  induction R with
  | zero => simp [flag,total]
  | succ R ih =>
    rw [total_succ,ih]
    by_cases h : f R
    · have a : ¬ ∃ i, i < R ∧ f i := by
        rintro ⟨i,hi,fi⟩
        have := unique i R fi h
        omega
      have b : ∃ i, i < R+1 ∧ f i := ⟨R,by omega,h⟩
      simp [flag,h,a,b]
    · have a : (∃ i, i < R+1 ∧ f i) ↔ ∃ i, i < R ∧ f i := by
        constructor
        · rintro ⟨i,hi,fi⟩
          exact ⟨i,by have ne : i ≠ R := fun e => h (e ▸ fi); omega, fi⟩
        · rintro ⟨i,hi,fi⟩
          exact ⟨i,by omega,fi⟩
      rw [a]
      simp [flag,h]

theorem pulse (w : Word) (s : State) (paint : Painted s) (u : Nat) :
    liveCount w s paint u + flag (Returns w s u) =
      liveCount w s paint (u+1) + flag (old w s u ≠ 0) := by
  obtain ⟨R,big,complete⟩ := cover_cuts w s paint (u+1)
  obtain ⟨Q,zero⟩ := complete_exists w s paint 0
  let M := R+Q
  have tail : u < M := by dsimp [M]; omega
  have first : Complete w s u M := by
    cases u with
    | zero => exact fun t h => Nat.lt_of_lt_of_le (zero t h) (by dsimp [M]; omega)
    | succ u => exact fun t h =>
        Nat.lt_of_lt_of_le (complete u (by omega) t h) (by dsimp [M]; omega)
  have second : Complete w s (u+1) M := fun t h =>
    Nat.lt_of_lt_of_le (complete u (by omega) t h) (by dsimp [M]; omega)
  have put : total M (putIn w s u) = flag (Returns w s u) := by
    unfold putIn
    rw [flags _ _ (fun i j x y => unique_live x.1 y.1 (x.2.trans y.2.symm))]
    congr 1
    apply propext
    rw [show Returns w s u ↔ ∃ t, Live w s (u+1) t ∧ pos w s t = pos w s u
      from (live_iff w s (u+1) (pos w s u)).symm]
    constructor
    · rintro ⟨i,_,f⟩; exact ⟨i,f⟩
    · rintro ⟨i,f⟩; exact ⟨i,second i f.1,f⟩
  have take : total M (takeOut w s u) = flag (old w s u ≠ 0) := by
    unfold takeOut
    rw [flags _ _ (fun i j x y => x.1.trans y.1.symm)]
    congr 1
    apply propext
    constructor
    · rintro ⟨i,_,_,h⟩; exact h
    · intro h; exact ⟨u,tail,rfl,h⟩
  rw [count_eq paint first,count_eq paint second,← put,← take]
  unfold liveTo
  rw [← total_add,← total_add]
  exact total_ext (fun i _ => step_entry w s u i)

end TurmiteLean.Highways.Memory.Square
