import TurmiteLean.FiniteCycles

namespace TurmiteLean
namespace Bijection
def symm (e : Bijection A B) : Bijection B A :=
  ⟨e.invFun, e.toFun, e.right_inv, e.left_inv⟩
def trans (e : Bijection A B) (f : Bijection B C) : Bijection A C :=
  ⟨fun a => f.toFun (e.toFun a), fun c => e.invFun (f.invFun c),
   fun a => by rw [f.left_inv, e.left_inv],
   fun c => by rw [e.right_inv, f.right_inv]⟩
def prod (e : Bijection A B) (f : Bijection C D) : Bijection (A × C) (B × D) :=
  ⟨fun a => (e.toFun a.1, f.toFun a.2), fun b => (e.invFun b.1, f.invFun b.2),
   fun a => by simp [e.left_inv, f.left_inv],
   fun b => by simp [e.right_inv, f.right_inv]⟩
end Bijection

/-- Numeric cardinality certified by an actual bijection, including n = 0. -/
def HasCardinality (A : Type u) (n : Nat) : Prop := Nonempty (Bijection A (Fin n))

def boolBijection : Bijection Bool (Fin 2) where
  toFun b := if b then 1 else 0
  invFun i := i = 1
  left_inv := by decide
  right_inv := by decide

def finProduct (m n : Nat) : Bijection (Fin m × Fin n) (Fin (m*n)) where
  toFun a := ⟨a.1.val*n + a.2.val, by
    have := Nat.mul_le_mul_right n (show a.1.val+1 ≤ m by omega)
    rw [Nat.add_mul] at this
    omega⟩
  invFun b := (⟨b.val/n, by
    have hn : 0 < n := by
      by_cases h : n = 0
      · have := b.isLt; simp [h] at this
      · omega
    exact (Nat.div_lt_iff_lt_mul hn).mpr b.isLt⟩,
    ⟨b.val%n, Nat.mod_lt _ (by
      by_cases h : n = 0
      · have := b.isLt; simp [h] at this
      · omega)⟩)
  left_inv a := by
    have hn : 0 < n := Nat.lt_of_le_of_lt (Nat.zero_le a.2.val) a.2.isLt
    apply Prod.ext <;> apply Fin.ext
    · change (a.1.val*n + a.2.val)/n = a.1.val
      rw [Nat.add_comm, Nat.add_mul_div_right _ _ hn, Nat.div_eq_of_lt a.2.isLt]
      simp
    · simp [Nat.add_mod, Nat.mod_eq_of_lt a.2.isLt]
  right_inv b := by apply Fin.ext; simpa [Nat.mul_comm] using Nat.div_add_mod b.val n

theorem cardinality_unique {A : Type u} {m n : Nat}
    (hm : HasCardinality A m) (hn : HasCardinality A n) : m = n := by
  obtain ⟨e⟩ := hm
  obtain ⟨f⟩ := hn
  let g := e.symm.trans f
  have inj : ∀ i j, g.toFun i = g.toFun j → i = j := by
    intro i j h
    simpa [g.left_inv] using congrArg g.invFun h
  have nd : ((List.finRange m).map g.toFun).Nodup :=
    List.Pairwise.map _ (fun i j h he => h (inj i j he)) (List.nodup_finRange m)
  have le := nd.length_le_of_subset (l₂ := List.finRange n) (by intro i _; simp)
  have inj' : ∀ i j, g.invFun i = g.invFun j → i = j := by
    intro i j h
    simpa [g.right_inv] using congrArg g.toFun h
  have nd' : ((List.finRange n).map g.invFun).Nodup :=
    List.Pairwise.map _ (fun i j h he => h (inj' i j he)) (List.nodup_finRange n)
  have le' := nd'.length_le_of_subset (l₂ := List.finRange m) (by intro i _; simp)
  simp only [List.length_map, List.length_finRange] at le le'
  omega

def distinctList [DecidableEq A] : List A → List A
  | [] => []
  | a :: xs => if a ∈ distinctList xs then distinctList xs else a :: distinctList xs

theorem mem_distinctList [DecidableEq A] (a : A) (xs : List A) :
    a ∈ distinctList xs ↔ a ∈ xs := by
  induction xs generalizing a with
  | nil => simp [distinctList]
  | cons b xs ih =>
    simp only [distinctList]
    split <;> rename_i h
    · have hb := (ih b).mp h
      simp only [ih, List.mem_cons]
      exact ⟨Or.inr, fun h => h.elim (fun he => he ▸ hb) id⟩
    · simp [ih]

theorem nodup_distinctList [DecidableEq A] (xs : List A) : (distinctList xs).Nodup := by
  induction xs with
  | nil => simp [distinctList]
  | cons a xs ih => simp only [distinctList]; split <;> simp_all

noncomputable def listEnumeration {A : Type u} (xs : List A) (nd : xs.Nodup)
    (covers : ∀ a, a ∈ xs) : Bijection (Fin xs.length) A := by
  classical
  have existsIndex (a : A) : ∃ i : Fin xs.length, xs[i.val] = a := by
    obtain ⟨i, hi, he⟩ := List.mem_iff_getElem.mp (covers a)
    exact ⟨⟨i, hi⟩, he⟩
  exact {
    toFun := fun i => xs[i.val]
    invFun := fun a => Classical.choose (existsIndex a)
    left_inv := fun i => Fin.ext (nd.eq_of_getElem_eq _ _ (Classical.choose_spec (existsIndex _)))
    right_inv := fun a => Classical.choose_spec (existsIndex a) }

theorem finite_cardinality_exists {A : Type u} (finite : FinitePorts A) :
    ∃ n, HasCardinality A n := by
  classical
  obtain ⟨xs, covers⟩ := finite
  exact ⟨(distinctList xs).length, ⟨(listEnumeration _ (nodup_distinctList xs)
    (fun a => (mem_distinctList a xs).mpr (covers a))).symm⟩⟩

theorem finite_of_cardinality {A : Type u} {n : Nat} (h : HasCardinality A n) : FinitePorts A := by
  obtain ⟨e⟩ := h
  refine ⟨(List.finRange n).map e.invFun, ?_⟩
  intro a
  exact List.mem_map.mpr ⟨e.toFun a, by simp, e.left_inv a⟩

namespace PerfectMatching
variable {P : Type u} (M : PerfectMatching P)

theorem edge_has_representative (e : M.Edge) : ∃ p, M.edge p = e := by
  induction e using Quotient.inductionOn with
  | h p => exact ⟨p, rfl⟩
noncomputable def edgeRepresentative (e : M.Edge) : P := Classical.choose (M.edge_has_representative e)
theorem edgeRepresentative_spec (e : M.Edge) : M.edge (M.edgeRepresentative e) = e :=
  Classical.choose_spec (M.edge_has_representative e)

/-- Each undirected matching edge has exactly two distinct endpoints. -/
noncomputable def edgeEndpointBijection : Bijection (M.Edge × Bool) P := by
  classical
  let rep := M.edgeRepresentative
  have hr := M.edgeRepresentative_spec
  refine {
    toFun := fun eb => if eb.2 then M.mate (rep eb.1) else rep eb.1
    invFun := fun p => (M.edge p, if p = rep (M.edge p) then false else true)
    left_inv := ?_
    right_inv := ?_ }
  · rintro ⟨e, b⟩
    cases b
    · simp [rep, hr]
    · simp [rep, M.edge_mate, hr, M.fixedPointFree]
  · intro p
    have h := (M.edge_eq_iff _ _).mp (hr (M.edge p))
    rcases h with h | h
    · change (if (if p = rep (M.edge p) then false else true) then
        M.mate (rep (M.edge p)) else rep (M.edge p)) = p
      rw [ite_eq_left (show p = rep (M.edge p) from h.symm)]
      exact h
    · have hn : p ≠ rep (M.edge p) := by
        intro he
        exact M.fixedPointFree (rep (M.edge p)) (h.trans he)
      simp only [ite_eq_right hn, ite_true]
      exact h

theorem finite_edges (finite : FinitePorts P) : FinitePorts M.Edge := by
  obtain ⟨xs, covers⟩ := finite
  refine ⟨xs.map M.edge, ?_⟩
  intro e
  obtain ⟨p, rfl⟩ := M.edge_has_representative e
  exact List.mem_map.mpr ⟨p, covers p, rfl⟩

/-- A perfect matching on 2n vertices has exactly n undirected edges. -/
theorem edge_cardinality {n : Nat} (h : HasCardinality P (2*n)) : HasCardinality M.Edge n := by
  obtain ⟨k, ⟨e⟩⟩ := finite_cardinality_exists (M.finite_edges (finite_of_cardinality h))
  have hp : HasCardinality P (k*2) :=
    ⟨M.edgeEndpointBijection.symm.trans ((e.prod boolBijection).trans (finProduct k 2))⟩
  have hk : k = n := by have := cardinality_unique h hp; omega
  subst k
  exact ⟨e⟩

end PerfectMatching
end TurmiteLean
