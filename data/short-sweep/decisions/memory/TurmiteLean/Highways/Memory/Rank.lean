import TurmiteLean.Highways.Memory.Keys

/-!
# Read ranks and the exact memory threshold from positions alone

All times are actual departures. The rank expression uses only the first
period of a positional tail and the full displacement. No periodicity of
the read colours is assumed.
-/

namespace TurmiteLean.Highways.Memory.Keys

variable {w : Word} {s : State} {A p : Nat} {v : Cell}

noncomputable def earlier (z : Fin p → Cell) (v : Cell) (i : Fin p) : List (Fin p) := by
  classical
  exact (List.finRange p).filter (fun j => decide (∃ d, Before z v i j d))

noncomputable def rank (z : Fin p → Cell) (v : Cell) (i : Fin p) : Nat :=
  (earlier z v i).length

theorem mem_earlier {z : Fin p → Cell} {i j : Fin p} :
    j ∈ earlier z v i ↔ ∃ d, Before z v i j d := by
  classical
  simp [earlier]

private def contacts (w : Word) (s : State) (A t : Nat) (z : Cell) : List Nat :=
  (List.range t).filter (fun u => decide (pos w s (A+u) = z))

private theorem mem_contacts {u t : Nat} {z : Cell} :
    u ∈ contacts w s A t z ↔ u < t ∧ pos w s (A+u) = z := by
  simp [contacts]

/-- The initial symbol at the start of a time interval can be folded into
its visit count. We only need the zero case and no validity hypothesis. -/
private theorem count_color (t : Nat) (z : Cell) (hz : ink w s A z = 0) :
    ink w s (A+t) z = (contacts w s A t z).length % w.turns.length := by
  induction t with
  | zero => simp [contacts,hz]
  | succ t ih =>
    rw [← Nat.add_assoc,next_ink]
    have more : contacts w s A (t+1) z = contacts w s A t z ++
        (if z = pos w s (A+t) then [t] else []) := by
      unfold contacts
      rw [List.range_succ,List.filter_append]
      by_cases he : z = pos w s (A+t)
      · simp [he]
      · simp [he, Ne.symm he]
    rw [more,List.length_append]
    split <;> rename_i eq
    · have now : old w s (A+t) = ink w s (A+t) z := by
        rw [eq];rfl
      rw [now,ih,Nat.mod_add_mod];rfl
    · simp [ih]

private theorem count_rank (h : Translates w s A p v) (hp : 0 < p) (hv : v ≠ (0,0))
    (t : Nat) (ht : horizon p v ≤ t) :
    (contacts w s A t (pos w s (A+t))).length =
      rank (slots w s A p) v (phase hp t) := by
  classical
  let past := contacts w s A t (pos w s (A+t))
  let history := past.map (phase hp)
  let keys := earlier (slots w s A p) v (phase hp t)
  have nodup : history.Nodup := by
    have nd : past.Nodup := List.Pairwise.filter _ List.nodup_range
    apply List.Pairwise.map (phase hp) (fun _ _ h => h)
    apply List.Pairwise.imp_of_mem _ nd
    intro a b ha hb ne eq
    have same := (mem_contacts.mp ha).2.trans (mem_contacts.mp hb).2.symm
    exact ne (phase_injective_at_site h hp hv same eq)
  have uniq : keys.Nodup := List.Pairwise.filter _ (List.nodup_finRange _)
  have left : history ⊆ keys := by
    intro j hj
    obtain ⟨u,hu,rfl⟩ := List.mem_map.mp hj
    obtain ⟨hlt,he⟩ := mem_contacts.mp hu
    exact mem_earlier.mpr ⟨_,before_of_visit h hp hlt he⟩
  have right : keys ⊆ history := by
    intro j hj
    obtain ⟨d,hd⟩ := mem_earlier.mp hj
    obtain ⟨u,hu,_,hph,he⟩ := visit_of_before h hp hd (Nat.le_trans (key_bound h hp hv hd) ht)
    exact List.mem_map.mpr ⟨u,mem_contacts.mpr ⟨hu,he⟩,hph⟩
  have he := Nat.le_antisymm (nodup.length_le_of_subset left) (uniq.length_le_of_subset right)
  change past.length = keys.length
  simpa only [history,List.length_map] using he

/-- On all sufficiently late physical copies, the read is the zero-based
number of earlier departures in its full translation class modulo word length. -/
theorem eventually_rank (paint : Painted s) (h : Translates w s A p v)
    (hp : 0 < p) (hv : v ≠ (0,0)) :
    ∃ B, ∀ t, B ≤ t → old w s (A+t) =
      rank (slots w s A p) v (phase hp t) % w.turns.length := by
  obtain ⟨cs,hcs⟩ := painted_walk w paint A
  obtain ⟨a,_,avoid⟩ := avoids h hp hv cs
  refine ⟨max a (horizon p v),fun t ht => ?_⟩
  have he : ink w s A (pos w s (A+t)) = 0 := hcs _ (avoid (A+t) (by omega))
  change ink w s (A+t) _ = _
  rw [count_color t _ he,count_rank h hp hv t (by omega)]

/-- The current phase i needs one predecessor within D moves if its
rank is nonzero modulo the palette length. -/
def Covered (z : Fin p → Cell) (v : Cell) (n D : Nat) : Prop :=
  ∀ i, rank z v i % n ≠ 0 → ∃ j d, Before z v i j d ∧ d ≤ D

theorem covered_iff (paint : Painted s) (h : Translates w s A p v)
    (hp : 0 < p) (hv : v ≠ (0,0)) (D : Nat) :
    (∃ N, ShortAfter w s D N) ↔ Covered (slots w s A p) v w.turns.length D := by
  obtain ⟨b,hb⟩ := eventually_rank paint h hp hv
  constructor
  · rintro ⟨N,hn⟩ i ne
    let m := b + N + D
    let t := i.val + m*p
    have mt : m ≤ m*p := by simpa only [Nat.mul_one] using Nat.mul_le_mul_left m hp
    have tl : b+N+D ≤ t := by unfold t;unfold m at *;omega
    have ph : phase hp t = i := phase_of hp i m
    have nz : old w s (A+t) ≠ 0 := by rw [hb t (by omega),ph]; exact ne
    apply Classical.byContradiction
    intro missing
    apply hn (A+t) (by omega)
    refine ⟨nz,fun a ha le he => ?_⟩
    have atime : A+(a-A) = a := by omega
    have same : pos w s (A+(a-A)) = pos w s (A+t) := by rw [atime,he]
    have key := before_of_visit h hp (by omega : a-A < t) same
    rw [ph] at key
    exact missing ⟨_,_,key,by omega⟩
  · intro cover
    refine ⟨A+b+D,fun a ha hl => ?_⟩
    obtain ⟨t,rfl⟩ := Nat.exists_eq_add_of_le (show A ≤ a by omega)
    have nz := hl.1
    rw [hb t (by omega)] at nz
    obtain ⟨j,d,key,hd⟩ := cover _ nz
    obtain ⟨u,hu,eq,_,he⟩ := visit_of_before h hp key (by omega)
    exact hl.2 (A+u) (by omega) (by omega) he

/-- Consecutive keys in the same translation class, with the later
departure reading a nonzero colour in the fully populated class. -/
def Needed (z : Fin p → Cell) (v : Cell) (n d : Nat) : Prop :=
  ∃ i j, rank z v i % n ≠ 0 ∧ Before z v i j d ∧
    ∀ k e, Before z v i k e → d ≤ e

/-- Exact class-key formula. Any threshold works precisely when it bounds
all required adjacent key differences. The empty set has least bound zero. -/
theorem exact_lag (paint : Painted s) (h : Translates w s A p v)
    (hp : 0 < p) (hv : v ≠ (0,0)) (D : Nat) :
    (∃ N, ShortAfter w s D N) ↔
      ∀ d, Needed (slots w s A p) v w.turns.length d → d ≤ D := by
  rw [covered_iff paint h hp hv D]
  constructor
  · rintro cover d ⟨i,_,nz,_,hle⟩
    obtain ⟨k,e,key,le⟩ := cover i nz
    exact Nat.le_trans (hle k e key) le
  · intro bound i nz
    have posRank : 0 < (earlier (slots w s A p) v i).length := by
      apply Nat.pos_of_ne_zero
      intro hzero
      apply nz
      simp [rank,hzero]
    obtain ⟨j,hj⟩ := List.exists_mem_of_length_pos posRank
    obtain ⟨d,hd⟩ := mem_earlier.mp hj
    obtain ⟨e,⟨k,key⟩,min⟩ := exists_least_nat
      (fun d => ∃ k, Before (slots w s A p) v i k d) ⟨d,j,hd⟩
    exact ⟨k,e,key,bound e ⟨i,k,nz,key,fun j' e' he' =>
      Nat.le_of_not_lt fun less => min e' less ⟨j',he'⟩⟩⟩

end TurmiteLean.Highways.Memory.Keys
