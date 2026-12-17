import TurmiteLean.Highways.Memory.NoTrap

/-!
# How finite read memory forces exact periodic translation

A state of the finite predictor is just an initial heading and D actual
read colours. Position differences follow from these data. No coordinates
or turn labels need to be stored. Two copies of the same record force
the same subsequent readings once long returns have stopped.
-/

namespace TurmiteLean.Highways.Memory

variable {w : Word} {s : State} {D N a b k : Nat} {v : Cell}

/-- Where the current head is, and what it sees, recur under one translation. -/
def Repeats (w : Word) (s : State) (A p : Nat) (v : Cell) : Prop :=
  ∀ t, A ≤ t → pos w s (t+p) = shift v (pos w s t)
    ∧ dir w s (t+p) = dir w s t ∧ old w s (t+p) = old w s t

theorem Repeats.translates {p : Nat} (h : Repeats w s a p v) :
    Translates w s a p v := fun t ht => (h t ht).1

def Aligned (w : Word) (s : State) (a b k : Nat) (v : Cell) : Prop :=
  pos w s (b+k) = shift v (pos w s (a+k)) ∧ dir w s (b+k) = dir w s (a+k) ∧
  ∀ i, i < k → pos w s (b+i) = shift v (pos w s (a+i)) ∧
    ink w s (b+k) (pos w s (b+i)) = ink w s (a+k) (pos w s (a+i))

theorem advance (ha : Aligned w s a b k v)
    (hr : old w s (b+k) = old w s (a+k)) : Aligned w s a b (k+1) v := by
  obtain ⟨hpos,hdir,hs⟩ := ha
  unfold Aligned
  rw [← Nat.add_assoc,← Nat.add_assoc]
  have hd : dir w s (b+k+1) = dir w s (a+k+1) := by
    rw [next_dir,next_dir w s (a+k),hr,hdir]
  refine ⟨?_,hd,?_⟩
  · rw [next_pos,next_pos w s (a+k),hd,hpos,shift_neighbour]
  · intro i hi
    by_cases hh : i = k
    · subst i
      refine ⟨hpos,?_⟩
      rw [next_ink,next_ink w s (a+k),ite_eq_left rfl,ite_eq_left rfl,hr]
    obtain ⟨hp,he⟩ := hs i (by omega)
    refine ⟨hp,?_⟩
    rw [next_ink,next_ink w s (a+k),hr,he,hp,hpos]
    have iff : shift v (pos w s (a+i)) = shift v (pos w s (a+k)) ↔
        pos w s (a+i) = pos w s (a+k) := ⟨shift_injective v,congrArg (shift v)⟩
    simp only [iff]

private theorem witness (h : ¬ LongRead w s D (a+k)) (hk : D ≤ k)
    (hr : old w s (a+k) ≠ 0) : ∃ i, i < k ∧ pos w s (a+i) = pos w s (a+k) := by
  apply Classical.byContradiction
  intro hn
  apply h
  refine ⟨hr, fun t ht htd he => ?_⟩
  refine hn ⟨t-a,by omega,?_⟩
  rw [show a+(t-a) = t by omega,he]

theorem aligned_read (hk : D ≤ k) (ha : ¬ LongRead w s D (a+k))
    (hb : ¬ LongRead w s D (b+k)) (hal : Aligned w s a b k v) : old w s (b+k) = old w s (a+k) := by
  obtain ⟨hp,_,hs⟩ := hal
  have matchRead : ∀ i, i < k → pos w s (a+i) = pos w s (a+k) →
      old w s (b+k) = old w s (a+k) := by
    intro i hi he
    obtain ⟨hm,hi'⟩ := hs i hi
    rw [hm,he,← hp] at hi'
    exact hi'
  by_cases hr : old w s (a+k) = 0
  · by_cases hr' : old w s (b+k) = 0
    · rw [hr,hr']
    obtain ⟨i,hi,he⟩ := witness hb hk hr'
    rw [(hs i hi).1,hp] at he
    exact matchRead i hi (shift_injective v he)
  · obtain ⟨i,hi,he⟩ := witness ha hk hr
    exact matchRead i hi he

/-- A repeated heading with the same D old colours suffices. The first
window may straddle the last exceptional time, as long as its end is late. -/
theorem repeat_of_windows (h : ShortAfter w s D N) (ha : N ≤ a+D) (hab : a < b)
    (hd : dir w s b = dir w s a)
    (hr : ∀ i, i < D → old w s (b+i) = old w s (a+i)) :
    ∃ v, Repeats w s a (b-a) v := by
  let v : Cell := ((pos w s b).1-(pos w s a).1,(pos w s b).2-(pos w s a).2)
  have reads : ∀ k, Aligned w s a b k v → old w s (b+k) = old w s (a+k) := by
    intro i hi
    by_cases hlt : i < D
    · exact hr i hlt
    exact aligned_read (Nat.le_of_not_lt hlt) (h _ (by omega)) (h _ (by omega)) hi
  have matchAll : ∀ k, Aligned w s a b k v := by
    intro k
    induction k with
    | zero =>
      refine ⟨?_, hd,fun i hi => False.elim (by omega)⟩
      apply Prod.ext <;> simp only [shift,v,Nat.add_zero] <;> omega
    | succ k ih => exact advance ih (reads k ih)
  refine ⟨v, fun t ht => ?_⟩
  obtain ⟨i,rfl⟩ := Nat.exists_eq_add_of_le ht
  rw [show a+i+(b-a)=b+i by omega]
  exact ⟨(matchAll i).1,(matchAll i).2.1,reads i (matchAll i)⟩

theorem window_codes (hv : Valid w s) (D : Nat) :
    ∃ f : Nat → Fin (4 * w.turns.length ^ D), ∀ a b, f a = f b →
      dir w s a = dir w s b ∧ ∀ i, i < D → old w s (a+i) = old w s (b+i) := by
  induction D with
  | zero =>
    rw [Nat.pow_zero,Nat.mul_one]
    refine ⟨fun t => Side.enumeration.toFun (dir w s t), fun a b h => ⟨?_,fun _ h => False.elim (by omega)⟩⟩
    simpa only [Side.enumeration.left_inv] using congrArg Side.enumeration.invFun h
  | succ D ih =>
    obtain ⟨g,hg⟩ := ih
    rw [Nat.pow_succ, ← Nat.mul_assoc]
    let f := finProduct (4 * w.turns.length ^ D) w.turns.length
    let r (t : Nat) : Fin w.turns.length := ⟨old w s (t+D),read_valid hv (t+D)⟩
    refine ⟨fun t => f.toFun (g t,r t), ?_⟩
    intro a b h
    have he : (g a,r a) = (g b,r b) := by
      simpa only [f.left_inv] using congrArg f.invFun h
    obtain ⟨hd,hr⟩ := hg a b (congrArg Prod.fst he)
    refine ⟨hd, fun i hi => ?_⟩
    by_cases hlt : i < D
    · exact hr i hlt
    have eq : i = D := by omega
    subst i
    exact congrArg (fun j => j.2.val) he

private theorem collision {n : Nat} (f : Nat → Fin n) :
    ∃ i j, i < j ∧ j ≤ n ∧ f i = f j := by
  apply Classical.byContradiction
  intro h
  have nd : ((List.range (n+1)).map f).Nodup := by
    apply List.pairwise_iff_getElem.mpr
    intro i j hi hj hij
    simp only [List.getElem_map,List.getElem_range]
    simp only [List.length_map,List.length_range] at hj
    exact fun he => h ⟨i,j,hij,by omega,he⟩
  have le := nd.length_le_of_subset (l₂ := List.finRange n) (fun _ _ => List.mem_finRange _)
  simp only [List.length_map, List.length_range, List.length_finRange] at le
  omega

/-- Quantitative guarantee. A and p need not be the first onset and least period. -/
theorem short_implies_repeat (hw : Mixed w) (hv : Valid w s) (h : ShortAfter w s D N) :
    ∃ A p v, 0 < p ∧ v ≠ (0,0) ∧ A+p ≤ N-D + 4 * w.turns.length ^ D ∧ Repeats w s A p v := by
  obtain ⟨f,hf⟩ := window_codes hv D
  obtain ⟨i,j,lt,le,eq⟩ := collision (fun k => f (N-D+k))
  obtain ⟨hd,hr⟩ := hf _ _ eq.symm
  obtain ⟨v,rep⟩ := repeat_of_windows h (by omega) (by omega) hd hr
  exact ⟨_,_,v,by omega,nonzero_shift hw hv (by omega) rep.translates,by omega,rep⟩

end TurmiteLean.Highways.Memory
