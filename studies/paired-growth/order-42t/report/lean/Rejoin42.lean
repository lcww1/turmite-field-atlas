import RejoinData42
/- Shortest restoration on the compressed final successor graph.
   The mapping from the physical board to graph is checked by rejoin42.py.
   Selecting a tag restores all of its edges, on both sides of the seam. -/
namespace Rejoin42

def dest (selected : List Nat) (j y z : Nat) : Nat :=
  if selected.contains j then z else y

inductive Reach (selected : List Nat) : Nat → Prop where
  | home : Reach selected 8191
  | edge {x j y z : Nat} : Reach selected x → (x,j,y,z) ∈ graph →
      Reach selected (dest selected j y z)

def inside (tag x : Nat) := x.testBit (required.idxOf tag)
def cut (tag : Nat) : Bool :=
  inside tag 8191 && !inside tag 8192 && graph.all fun (x,j,y,z) =>
    (inside tag x == inside tag y) && ((j == tag) || (inside tag x == inside tag z))

set_option maxRecDepth 10000 in
set_option maxHeartbeats 4000000 in
theorem cuts : required.all cut = true := by decide +kernel

theorem forced (selected : List Nat) (h : Reach selected 8192) :
    required ⊆ selected := by
  intro t ht
  have cert := List.all_eq_true.mp cuts t ht
  unfold cut at cert
  rw [Bool.and_eq_true, Bool.and_eq_true, Bool.not_eq_true'] at cert
  obtain ⟨⟨start,finish⟩,conserve⟩ := cert
  apply Classical.byContradiction
  intro missed
  have inv : ∀ {v}, Reach selected v → inside t v = true := by
    intro v hv
    induction hv with
    | home => exact start
    | @edge x j y z _ e ih =>
      have r := List.all_eq_true.mp conserve (x,j,y,z) e
      change ((inside t x == inside t y) && ((j == t) || (inside t x == inside t z))) = true at r
      simp only [Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at r
      unfold dest
      split
      next picked =>
        rcases r.2 with e|e
        · subst j
          exact (missed (List.contains_iff_mem.mp picked)).elim
        · exact e.symm.trans ih
      next => exact r.1.symm.trans ih
  have bad := inv h
  rw [finish] at bad
  contradiction

def follows (selected : List Nat) (x : Nat) : List Nat → Bool
  | [] => x == 8192
  | v::vs => (graph.any fun (u,j,y,z) =>
       x == u && dest selected j y z == v) && follows selected v vs

theorem follow (selected : List Nat) (x : Nat) (xs : List Nat)
    (here : Reach selected x) (path : follows selected x xs = true) :
    Reach selected 8192 := by
  induction xs generalizing x with
  | nil =>
    simp [follows] at path
    exact path ▸ here
  | cons v vs ih =>
    simp only [follows, Bool.and_eq_true, List.any_eq_true] at path
    obtain ⟨⟨⟨u,j,y,z⟩,e,hit⟩,rest⟩ := path
    change (x == u) = true ∧ (dest selected j y z == v) = true at hit
    simp only [beq_iff_eq] at hit
    obtain ⟨rfl,rfl⟩ := hit
    exact ih _ (.edge here e) rest

set_option maxRecDepth 10000 in
set_option maxHeartbeats 4000000 in
theorem witness : follows required 8191 route = true := by decide +kernel

theorem minimum : Reach required 8192 ∧ required.length = 13 ∧
    ∀ s, Reach s 8192 → 13 ≤ s.length := by
  refine ⟨follow _ _ _ .home witness, rfl, ?_⟩
  intro s h
  have distinct : required.Nodup := by decide
  exact distinct.length_le_of_subset (forced _ h)

#print axioms minimum
end Rejoin42
