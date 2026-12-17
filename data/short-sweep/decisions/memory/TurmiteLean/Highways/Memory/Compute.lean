import TurmiteLean.Highways.Memory.Rank

/-!
# An executable exact least-window calculator

Input consists of a single positional period, its nonzero drift and the
number of colours. Checking that the period is a true tail is a separate
obligation. In particular, the calculator assumes no special direction.
-/

namespace TurmiteLean.Highways.Memory.Keys

variable {p n : Nat} {v : Cell} {z : Fin p → Cell}

/-- Positive differences of chronological keys, with zero for an
ineligible pair. Test both coordinates after the integer division. -/
def lag (z : Fin p → Cell) (v : Cell) (i j : Fin p) : Nat :=
  let k := if v.1 = 0 then ((z j).2-(z i).2)/v.2 else ((z j).1-(z i).1)/v.1
  if (z j).1 = (z i).1 + k*v.1 ∧ (z j).2 = (z i).2 + k*v.2
    then ((i.val : Int) + k*p - j.val).toNat else 0

def gaps (z : Fin p → Cell) (v : Cell) (i : Fin p) : List Nat :=
  ((List.finRange p).filter (fun j => decide (0 < lag z v i j))).map (lag z v i)

/-- Zero for every read at rank zero modulo the palette length, even if
the preceding key exists. Otherwise the nearest preceding gap is required. -/
def required (z : Fin p → Cell) (v : Cell) (n : Nat) (i : Fin p) : Nat :=
  let g := gaps z v i
  if g.length % n = 0 then 0 else g.min?.getD 0

def threshold (z : Fin p → Cell) (v : Cell) (n : Nat) : Nat :=
  (0 :: (List.finRange p).map (required z v n)).max (by simp)

theorem lag_iff (hv : v ≠ (0,0)) (i j : Fin p) (d : Nat) :
    Before z v i j d ↔ 0 < d ∧ lag z v i j = d := by
  unfold lag
  let k := if v.1 = 0 then ((z j).2-(z i).2)/v.2 else ((z j).1-(z i).1)/v.1
  constructor
  · rintro ⟨hd,q,he1,he2,he⟩
    have hk : k = q := by
      unfold k
      split <;> rename_i h
      · have hy : v.2 ≠ 0 := fun hz => hv (Prod.ext h hz)
        rw [show (z j).2-(z i).2=q*v.2 by omega,Int.mul_ediv_cancel _ hy]
      · rw [show (z j).1-(z i).1=q*v.1 by omega,Int.mul_ediv_cancel _ h]
    refine ⟨hd,?_⟩
    change (if (z j).1 = (z i).1 + k*v.1 ∧ (z j).2 = (z i).2 + k*v.2
      then ((i.val:Int) + k*p - j.val).toNat else 0) = d
    rw [hk,ite_eq_left ⟨he1,he2⟩]
    omega
  · rintro ⟨hd,he⟩
    refine ⟨hd,k,?_⟩
    change (if (z j).1 = (z i).1 + k*v.1 ∧ (z j).2 = (z i).2 + k*v.2
      then ((i.val:Int) + k*p - j.val).toNat else 0) = d at he
    split at he <;> rename_i h
    · exact ⟨h.1,h.2,by omega⟩
    · omega

theorem mem_gaps (hv : v ≠ (0,0)) (i : Fin p) (d : Nat) :
    d ∈ gaps z v i ↔ ∃ j, Before z v i j d := by
  constructor
  · intro hd
    obtain ⟨j,hj,rfl⟩ := List.mem_map.mp hd
    have hpos := of_decide_eq_true (List.mem_filter.mp hj).2
    exact ⟨j,(lag_iff hv i j _).mpr ⟨hpos,rfl⟩⟩
  · rintro ⟨j,h⟩
    obtain ⟨hd,he⟩ := (lag_iff hv _ _ _).mp h
    refine List.mem_map.mpr ⟨j,List.mem_filter.mpr ⟨List.mem_finRange _,?_⟩,he⟩
    exact decide_eq_true (by rw [he]; exact hd)

theorem gaps_length (hv : v ≠ (0,0)) (i : Fin p) :
    (gaps z v i).length = rank z v i := by
  classical
  unfold gaps rank earlier
  rw [List.length_map]
  apply congrArg List.length
  apply List.filter_congr
  intro j _
  have hi : (∃ d, Before z v i j d) ↔ 0 < lag z v i j := by
    constructor
    · rintro ⟨d,hd⟩
      obtain ⟨hle,he⟩ := (lag_iff hv _ _ _).mp hd
      rw [he];exact hle
    · intro ht
      exact ⟨_,(lag_iff hv _ _ _).mpr ⟨ht,rfl⟩⟩
  simp only [hi]

private theorem required_iff (hv : v ≠ (0,0)) (i : Fin p) (D : Nat) :
    required z v n i ≤ D ↔
    (rank z v i % n ≠ 0 → ∃ j d, Before z v i j d ∧ d ≤ D) := by
  unfold required
  simp only [gaps_length hv]
  split <;> rename_i h
  · simp [h]
  · cases e : (gaps z v i).min? with
    | none =>
      have emp := List.min?_eq_none_iff.mp e
      apply False.elim
      apply h
      rw [← gaps_length hv,emp]; simp
    | some d =>
      obtain ⟨hm,hle⟩ := List.min?_eq_some_iff.mp e
      change d ≤ D ↔ _
      constructor
      · intro hd _
        obtain ⟨j,key⟩ := (mem_gaps hv i d).mp hm
        exact ⟨j,d,key,hd⟩
      · intro hex
        obtain ⟨j,d',key,he⟩ := hex h
        exact Nat.le_trans (hle _ ((mem_gaps hv _ _).mpr ⟨j,key⟩)) he

theorem threshold_iff (hv : v ≠ (0,0)) (D : Nat) :
    threshold z v n ≤ D ↔ Covered z v n D := by
  unfold threshold
  rw [List.max_le_iff]
  constructor
  · intro h i
    exact (required_iff hv _ _).mp (h _ (List.mem_cons.mpr
      (Or.inr (List.mem_map.mpr ⟨i,List.mem_finRange _,rfl⟩))))
  · intro h b hb
    rcases List.mem_cons.mp hb with rfl|hmem
    · omega
    · obtain ⟨i,_,rfl⟩ := List.mem_map.mp hmem
      exact (required_iff hv i D).mpr (h i)

/-- The executable result is the least D for which all sufficiently
late nonzero readings can be recovered from the preceding D departures. -/
theorem threshold_correct {w : Word} {s : State} {A : Nat}
    (paint : Painted s) (h : Translates w s A p v)
    (hp : 0 < p) (hv : v ≠ (0,0)) (D : Nat) :
    (∃ N, ShortAfter w s D N) ↔ threshold (slots w s A p) v w.turns.length ≤ D :=
  (covered_iff paint h hp hv D).trans (threshold_iff hv D).symm

end TurmiteLean.Highways.Memory.Keys
