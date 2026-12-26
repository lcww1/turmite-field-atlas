import Cuts31
import Forward
/- Liam Welsh. When is the final answer forced even if later exchanges
   can be omitted? The route of the query itself is the negative certificate.
   Its positive counterpart is the forward segment from home to the query. -/
namespace Stable32
open Survival
variable {α : Type} {f g : α → α} {h t x : α} {xs : List α}

/-- For the attached case use a path terminating on the first visit
    to the target. For detachment use a nonempty cycle avoiding home. -/
inductive Certificate (f : α → α) (h t : α) (xs : List α) : Prop where
  | attached (path : Path f h xs t) (out : t ∉ xs)
  | detached (path : Path f t xs t) (nonempty : xs ≠ []) (out : h ∉ xs)

/-- A touched path can be followed until its first redirected departure. -/
theorem leave {D : α → Prop} (path : Path f x xs t)
    (same : ∀ u ∈ xs, ¬D u → g u = f u)
    (redirect : ∀ u ∈ xs, D u → Redirect g h t u)
    (touch : ∃ u ∈ xs, D u) : Reaches g x h := by
  induction path with
  | nil => simp at touch
  | @step a b us _ ih =>
    by_cases d : D a
    · obtain ⟨r,p,_⟩ := redirect a (by simp) d
      exact ⟨_,.step p⟩
    have more : ∃ u ∈ us, D u := by
      obtain ⟨u,m,k⟩ := touch
      rcases List.mem_cons.mp m with e | e
      · exact False.elim (d (e ▸ k))
      · exact ⟨u,e,k⟩
    obtain ⟨r,p⟩ := ih (fun u m => same u (List.mem_cons_of_mem _ m))
      (fun u m => redirect u (List.mem_cons_of_mem _ m)) more
    rw [←same a (by simp) d] at p
    exact ⟨_,.step p⟩

theorem kept (c : Certificate f h t xs) (old : Cyclic f) (new : Cyclic g)
    (intact : SameOn f g xs) : Reaches g h t ↔ Reaches f h t := by
  cases c with
  | attached path _ => exact iff_of_true ⟨_,keep path intact⟩ ⟨_,path⟩
  | detached path ne off =>
    exact iff_of_false (fun r => misses (keep path intact) ne off (reverse new r))
      (fun r => misses path ne off (reverse old r))

theorem touched {D : α → Prop} (c : Certificate f h t xs)
    (old : Cyclic f) (new : Cyclic g)
    (same : ∀ u ∈ xs, ¬D u → g u = f u)
    (redirect : ∀ u ∈ xs, D u → Redirect g h t u)
    (touch : ∃ u ∈ xs, D u) : ¬(Reaches g h t ↔ Reaches f h t) := by
  intro agree
  cases c with
  | attached path out =>
    obtain ⟨r,p,ne,ex⟩ := bypass path out same redirect touch
    exact misses p ne ex (agree.mpr ⟨_,path⟩)
  | detached path ne off =>
    have post := reverse new (leave path same redirect touch)
    exact misses path ne off (reverse old (agree.mp post))

variable {F : Nat → α → α} {D : Nat → α → Prop} {n : Nat}

def Permitted (D : Nat → α → Prop) (n : Nat) (f g : α → α) :=
  Cyclic g ∧ ∀ u, (∀ i < n, ¬ D i u) → g u = f u

/-- For the actual sequence we require redirection only on a certificate
    that has not yet been touched. In counterfactual terminal permutations,
    the only restriction beyond cyclicity is the support of the changes. -/
theorem sharp (c : Certificate (F 0) h t xs)
    (cy : ∀ k ≤ n, Cyclic (F k))
    (same : ∀ i < n, ∀ u, ¬D i u → F (i+1) u = F i u)
    (red : ∀ i < n, SameOn (F 0) (F i) xs →
        ∀ u ∈ xs, D i u → Redirect (F (i+1)) h t u) :
    ((∀ k ≤ n, Reaches (F k) h t ↔ Reaches (F 0) h t) ↔
     (∀ i < n, ∀ u ∈ xs, ¬ D i u)) ∧
    ((∀ i < n, ∀ u ∈ xs, ¬ D i u) ↔
     (∀ g, Permitted D n (F 0) g → (Reaches g h t ↔ Reaches (F 0) h t))) := by
  let stable := ∀ k ≤ n, Reaches (F k) h t ↔ Reaches (F 0) h t
  have untouched : stable → ∀ i < n, ∀ u ∈ xs, ¬ D i u := by
    intro good
    have step : ∀ i < n, SameOn (F 0) (F i) xs → ∀ u ∈ xs, ¬D i u := by
      intro i hi clean u hu hit
      have lift : ∀ v ∈ xs, ¬D i v → F (i+1) v = F 0 v :=
        fun v hv no => (same i hi v no).trans (clean v hv)
      exact touched c (cy 0 (by omega)) (cy (i+1) hi) lift (red i hi clean)
        ⟨u,hu,hit⟩ (good (i+1) hi)
    have chain : ∀ k ≤ n, SameOn (F 0) (F k) xs := by
      intro k
      induction k with
      | zero => exact fun _ _ _ => rfl
      | succ k ih =>
        intro hk u hu
        have prior := ih (by omega)
        exact (same k hk u (step k hk prior u hu)).trans (prior u hu)
    exact fun i hi => step i hi (chain i (by omega))
  have guaranteed : (∀ i < n, ∀ u ∈ xs, ¬D i u) →
      ∀ g, Permitted D n (F 0) g → (Reaches g h t ↔ Reaches (F 0) h t) :=
    fun safe _ ok => kept c (cy 0 (by omega)) ok.1
      (fun u hu => ok.2 u (fun i hi => safe i hi u hu))
  have prefixes : (∀ g, Permitted D n (F 0) g → (Reaches g h t ↔ Reaches (F 0) h t)) →
      stable := by
    intro all k hk
    apply all
    refine ⟨cy k hk,?_⟩
    intro u no
    induction k with
    | zero => rfl
    | succ k ih => exact (same k hk u (no k hk)).trans (ih (by omega))
  exact ⟨⟨untouched,fun safe => prefixes (guaranteed safe)⟩,
    ⟨guaranteed,fun all => untouched (prefixes all)⟩⟩

#print axioms sharp
end Stable32
