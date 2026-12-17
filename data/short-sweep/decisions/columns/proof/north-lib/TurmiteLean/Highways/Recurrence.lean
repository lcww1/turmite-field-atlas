import TurmiteLean.Highways.PrefixCertificate

/-! Fixed-cell recurrence excludes even a translated tail of head positions alone. -/

namespace TurmiteLean.Highways
open PrefixCertificate

/-- Position after k copies of a translated period, at each phase j. -/
def TranslatedTail (pos : Nat → Cell) : Prop :=
  ∃ s p : Nat, 0 < p ∧ ∃ d : Cell, d ≠ (0,0) ∧
    ∀ (k j : Nat), j < p →
      pos (s + p*k + j) =
        shift d k (pos (s+j))

/-- Each of finitely many phases has at most one block index hitting the site. -/
private theorem finite_hit_bound (hit : Nat → Nat → Prop) (p : Nat)
    (unique : ∀ j, j < p → ∀ a b, hit j a → hit j b → a = b) :
    ∃ bound, ∀ j, j < p → ∀ k, hit j k → k < bound := by
  classical
  induction p with
  | zero => exact ⟨0, by omega⟩
  | succ p ih =>
    obtain ⟨b, hb⟩ := ih (fun j hj => unique j (by omega))
    by_cases h : ∃ k, hit p k
    · obtain ⟨a, ha⟩ := h
      refine ⟨max b (a+1), ?_⟩
      intro j hj k hk
      by_cases hlast : j = p
      · subst j
        have := unique p (by omega) k a hk ha
        omega
      · have := hb j (by omega) k hk
        omega
    · refine ⟨b, ?_⟩
      intro j hj k hk
      by_cases hlast : j = p
      · subst j
        exact False.elim (h ⟨k,hk⟩)
      · exact hb j (by omega) k hk

/-- A nonzero translated tail eventually avoids each fixed physical cell. -/
theorem eventually_avoids (pos : Nat → Cell) (tail : TranslatedTail pos) (z : Cell) :
    ∃ n, ∀ t, n ≤ t → pos t ≠ z := by
  obtain ⟨s,p,hp,⟨dx,dy⟩,drift,trace⟩ := tail
  let hit := fun (j k : Nat) => pos (s+p*k+j) = z
  have unique : ∀ j, j < p → ∀ a b, hit j a → hit j b → a=b := by
    intro j hj a b ha hb
    have eq := (trace a j hj).symm.trans (ha.trans (hb.symm.trans (trace b j hj)))
    have nz : dx ≠ 0 ∨ dy ≠ 0 := by
      by_cases h : dx = 0
      · exact Or.inr (fun hy => drift (Prod.ext h hy))
      · exact Or.inl h
    rcases nz with h | h
    · have coord := congrArg Prod.fst eq
      dsimp [shift] at coord
      have mult : (a:Int)*dx = (b:Int)*dx := by omega
      have := Int.eq_of_mul_eq_mul_right h mult
      omega
    · have coord := congrArg Prod.snd eq
      dsimp [shift] at coord
      have mult : (a:Int)*dy = (b:Int)*dy := by omega
      have := Int.eq_of_mul_eq_mul_right h mult
      omega
  obtain ⟨b, bound⟩ := finite_hit_bound hit p unique
  refine ⟨s+b*p, ?_⟩
  intro t ht heq
  let k := (t-s)/p
  let j := (t-s)%p
  have hj : j < p := Nat.mod_lt _ hp
  have hk : b ≤ k := (Nat.le_div_iff_mul_le hp).2 (by omega)
  have decomp : s+p*k+j=t := by
    have h := Nat.mod_add_div (t-s) p
    dsimp [k,j]
    omega
  have hhit : hit j k := by simpa [hit,decomp] using heq
  have := bound j hj k hhit
  omega

theorem recurrent_excludes_translated_tail (pos : Nat → Cell) (z : Cell)
    (returns : ∀ b, ∃ t, b ≤ t ∧ pos t = z) : ¬ TranslatedTail pos := by
  intro tail
  obtain ⟨b, hb⟩ := eventually_avoids pos tail z
  obtain ⟨t, ht, here⟩ := returns b
  exact hb t ht here

/-- The usual fixed-lag formulation also gives a translated tail in block coordinates. -/
theorem translatedTail_of_lag (pos : Nat → Cell) (s p : Nat) (d : Cell)
    (hp : 0 < p) (hd : d ≠ (0,0))
    (lag : ∀ t, s ≤ t → pos (t+p) = shift d 1 (pos t)) : TranslatedTail pos := by
  refine ⟨s,p,hp,d,hd,?_⟩
  intro k j hj
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Nat.mul_succ, show s+(p*k+p)+j = (s+p*k+j)+p by omega, lag _ (by omega), ih]
    apply Prod.ext <;> simp [shift, Int.add_mul, Int.add_assoc]

/-- A widening sweep has cofinal crossings of a fixed column and cofinal
excursions arbitrarily far to its east. No periodically translated path does. -/
theorem widening_excludes_translated_tail (pos : Nat → Cell) (column : Int)
    (crossings : ∀ b, ∃ t ≥ b, (pos t).1 = column)
    (excursions : ∀ (b : Nat) (x : Int), ∃ t ≥ b, x < (pos t).1) :
    ¬ TranslatedTail pos := by
  rintro ⟨s,p,hp,d,_,trace⟩
  by_cases hx : d.1 = 0
  · let bound := ((List.range p).map (fun j => (pos (s+j)).1)).foldr max 0
    have bounded (l : List Int) (x : Int) (h : x ∈ l) : x ≤ l.foldr max 0 := by
      induction l with
      | nil => simp at h
      | cons a l ih =>
        simp only [List.foldr_cons, List.mem_cons] at *
        rcases h with rfl | h
        · omega
        · have := ih h; omega
    obtain ⟨t,ht,large⟩ := excursions s bound
    let j := (t-s)%p
    let k := (t-s)/p
    have hj : j < p := Nat.mod_lt _ hp
    have eq : s+p*k+j = t := by
      have := Nat.mod_add_div (t-s) p
      dsimp [j,k]; omega
    have at_t := congrArg Prod.fst (trace k j hj)
    simp [eq,shift,hx] at at_t
    have small : (pos (s+j)).1 ≤ bound :=
      bounded _ _ (List.mem_map.mpr ⟨j,List.mem_range.mpr hj,rfl⟩)
    omega
  · let proj := fun t => ((pos t).1, (0:Int))
    have tail : TranslatedTail proj := by
      refine ⟨s,p,hp,(d.1,0),fun h => hx (congrArg Prod.fst h),?_⟩
      intro k j hj
      simp [proj,trace k j hj,shift]
    apply recurrent_excludes_translated_tail proj (column,0) _ tail
    intro b
    obtain ⟨t,ht,hx'⟩ := crossings b
    exact ⟨t,ht, Prod.ext hx' rfl⟩

end TurmiteLean.Highways
