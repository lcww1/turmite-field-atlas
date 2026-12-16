import Terminal

/-! Two independent reductions for the LLRR discovery-gap problem. -/
namespace Boundary

section History
variable {α : Type} (path : Nat → α)

/-- This history counts the restarting position, irrespective of paint. -/
def fresh (r t : Nat) := ∀ j, r ≤ j → j < t → path j ≠ path t

/-- A stamp is zero for a virgin site or one plus its last departure time. -/
def stamp (last : Nat → Nat) :=
  ∀ i,
    (∀ j, j < i → path j = path i → j < last i) ∧
    (last i ≠ 0 → last i - 1 < i ∧ path (last i - 1) = path i)

theorem recent {last : Nat → Nat} (valid : stamp path last) (r i : Nat) :
    fresh path r i ↔ last i ≤ r := by
  constructor
  · intro h
    by_cases z : last i = 0
    · omega
    obtain ⟨a,b⟩ := (valid i).2 z
    refine Classical.byContradiction (fun bad => ?_)
    exact h (last i - 1) (by omega) a b
  · intro h j u v eq
    have := (valid i).1 j v eq
    omega

def consecutive (r i j : Nat) :=
  r ≤ i ∧ i < j ∧ fresh path r i ∧ fresh path r j ∧
  ∀ k, i < k → k < j → ¬fresh path r k

theorem gap_iff {last : Nat → Nat} (valid : stamp path last) (r i j : Nat) :
    consecutive path r i j ↔
      r ≤ i ∧ i < j ∧ max (last i) (last j) ≤ r ∧
      ∀ k, i < k → k < j → r < last k := by
  simp only [consecutive, recent path valid, Nat.not_le, Nat.max_le]
  simp [and_assoc]

end History

section Ring

abbrev Cell := Int × Int

/-- Coordinates may be exchanged to use either projection. -/
def nbr (p q : Cell) : Prop :=
  (p.1 = q.1 ∧ (p.2 = q.2 + 1 ∨ p.2 + 1 = q.2)) ∨
  (p.2 = q.2 ∧ (p.1 = q.1 + 1 ∨ p.1 + 1 = q.1))

/-- K is closed under side adjacency to a heavy site. The ring list
contains every light neighbour of K, with or without extra entries. -/
def closed (K : Cell → Prop) (N : Cell → Nat) :=
  ∀ p q, K p → nbr p q → 32 < N q → K q

def covers (K : Cell → Prop) (N : Cell → Nat) (ring : List Cell) :=
  ∀ p q, K p → nbr p q → 0 < N q → N q ≤ 32 → q ∈ ring

private theorem pairs (xs : List Int) (f : Int → Int) (nd : xs.Nodup) :
    (xs.map (fun x => (x,f x))).Nodup := by
  induction xs with
  | nil => simp
  | cons x l ih =>
    simp only [List.nodup_cons] at nd
    simp only [List.map_cons, List.nodup_cons]
    refine ⟨?_,ih nd.2⟩
    intro h
    obtain ⟨y,h,e⟩ := List.mem_map.mp h
    have eq : y = x := congrArg Prod.fst e
    exact nd.1 (eq ▸ h)

/-- Each witnessed column contributes two different light sites.
A column may have arbitrary internal gaps. Only the two outer
neighbours must be touched. No assertion that this always happens. -/
theorem projection (K : Cell → Prop) (N : Cell → Nat) (ring : List Cell)
    (edge : closed K N) (touch : covers K N ring)
    (cols : List Int) (lo hi : Int → Int) (nd : cols.Nodup)
    (extremes : ∀ x ∈ cols,
      K (x,lo x) ∧ K (x,hi x) ∧ (∀ y, K (x,y) → lo x ≤ y ∧ y ≤ hi x) ∧
      0 < N (x,lo x - 1) ∧ 0 < N (x,hi x + 1)) :
    2 * cols.length ≤ ring.length := by
  let lower := cols.map fun x => (x,lo x - 1)
  let upper := cols.map fun x => (x,hi x + 1)
  have separate : (lower ++ upper).Nodup := by
    apply List.nodup_append.mpr
    refine ⟨pairs cols (fun x => lo x - 1) nd,pairs cols (fun x => hi x + 1) nd,?_⟩
    intro a ha b hb
    obtain ⟨x,m,rfl⟩ := List.mem_map.mp ha
    obtain ⟨y,n,rfl⟩ := List.mem_map.mp hb
    intro eq
    have hy : x = y := congrArg Prod.fst eq
    subst y
    have lm := extremes x m
    have le := (lm.2.2.1 _ lm.1).2
    have bad : lo x - 1 = hi x + 1 := congrArg Prod.snd eq
    omega
  have sub : lower ++ upper ⊆ ring := by
    intro p hp
    rcases List.mem_append.mp hp with left | right
    · obtain ⟨x,m,rfl⟩ := List.mem_map.mp left
      obtain ⟨l,_,h,f,_⟩ := extremes x m
      have adj : nbr (x,lo x) (x,lo x - 1) := Or.inl ⟨rfl, Or.inl (by simp)⟩
      apply touch _ _ l adj f
      refine Classical.byContradiction (fun bad => ?_)
      have t := (h _ (edge _ _ l adj (by omega))).1
      omega
    · obtain ⟨x,m,rfl⟩ := List.mem_map.mp right
      obtain ⟨_,u,h,_,f⟩ := extremes x m
      have adj : nbr (x,hi x) (x,hi x + 1) := Or.inl ⟨rfl, Or.inr rfl⟩
      apply touch _ _ u adj f
      refine Classical.byContradiction (fun bad => ?_)
      have t := (h _ (edge _ _ u adj (by omega))).2
      omega
  have out := separate.length_le_of_subset sub
  simp only [lower,upper,List.length_append,List.length_map] at out
  omega

end Ring

/-- The existing direct demand follows from a bound on the prefix
and the last piece, even if the final tolerance suppresses old terms. -/
theorem sufficient (v v0 e s s0 new promoted : Nat)
    (growth : v ≤ v0 + e)
    (area : s + promoted = s0 + new)
    (budget : 5 * ((v0 + e) * (v0 + e)) + 11 * promoted ≤ 11 * (s0 + new)) :
    5 * (v*v) ≤ 11*s := by
  have := Nat.mul_self_le_mul_self growth
  omega

#print axioms gap_iff
#print axioms projection
#print axioms sufficient
end Boundary
