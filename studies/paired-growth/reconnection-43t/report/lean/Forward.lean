import Survival
namespace Survival
variable {α : Type} {f g : α → α} {x y z home target : α} {xs : List α}

theorem trailClosed (p : Path f x xs y) (m : z ∈ xs) :
    f z ∈ xs ∨ f z = y := by
  induction p with
  | nil => simp at m
  | @step a b ys q ih =>
    rcases List.mem_cons.mp m with e | l
    · subst z
      cases q with
      | nil => exact .inr rfl
      | step => exact .inl (List.mem_cons_of_mem _ (List.mem_cons_self ..))
    · exact (ih l).imp (List.mem_cons_of_mem _) id

theorem misses (p : Path f home xs home) (nonempty : xs ≠ [])
    (no : target ∉ xs) : ¬ Reaches f home target := by
  have h : home ∈ xs := by
    -- Get membership of the start of a nonempty path.
    have src : ∀ {a b : α} {us : List α}, Path f a us b → us ≠ [] → a ∈ us := by
      intro a b us e n
      cases e with
      | nil => contradiction
      | step => exact List.mem_cons_self ..
    exact src p nonempty
  have closed : ∀ a, a ∈ xs → f a ∈ xs := by
    intro a m
    rcases trailClosed p m with e|e
    · exact e
    · rw [e]; exact h
  exact fun r => no (stays closed r h)

/-- A changed exit continues along the walker's remaining route back to home.
    All other exits on the prefix keep their old successors. -/
def Redirect (g : α → α) (home target z : α) :=
  ∃ rest, Path g (g z) rest home ∧ target ∉ rest

theorem bypass {D : α → Prop} (p : Path f x xs target) (ex : target ∉ xs)
    (stay : ∀ a ∈ xs, ¬ D a → g a = f a)
    (cut : ∀ a ∈ xs, D a → Redirect g home target a)
    (hit : ∃ a ∈ xs, D a) :
    ∃ us, Path g x us home ∧ us ≠ [] ∧ target ∉ us := by
  induction p with
  | nil => simp at hit
  | @step a b ys q ih =>
    have no : b ≠ a ∧ b ∉ ys := by simpa only [List.mem_cons, not_or] using ex
    by_cases c : D a
    · obtain ⟨r,pr,hr⟩ := cut a (List.mem_cons_self ..) c
      exact ⟨a::r, Path.step pr, by simp, by simp [no.1,hr]⟩
    · have h : ∃ u ∈ ys, D u := by
        obtain ⟨u,m,d⟩ := hit
        rcases List.mem_cons.mp m with e|e
        · exact False.elim (c (e ▸ d))
        · exact ⟨u,e,d⟩
      obtain ⟨r,pr,_,hr⟩ := ih no.2
        (fun u m => stay u (List.mem_cons_of_mem _ m))
        (fun u m => cut u (List.mem_cons_of_mem _ m)) h
      rw [← stay a (List.mem_cons_self ..) c] at pr
      exact ⟨a::r,Path.step pr,by simp,by simp [no.1,hr]⟩

/-- A new connection survives without interruption up to the next departure
    iff no remaining switch affects a cell of the original forward prefix.
    A later reconnection cannot repair a missed intermediate board. -/
theorem forwardCriterion {F : Nat → α → α} {D : Nat → α → Prop} {n : Nat}
    (p : Path (F 0) home xs target) (ex : target ∉ xs)
    (stay : ∀ i < n, ∀ z ∈ xs, ¬ D i z → F (i+1) z = F i z)
    (cut : ∀ i < n, ∀ z ∈ xs, D i z → Redirect (F (i+1)) home target z) :
    (∀ k ≤ n, Reaches (F k) home target) ↔ (∀ i < n, ∀ z ∈ xs, ¬ D i z) := by
  constructor
  · intro live
    have all : ∀ k ≤ n, Path (F k) home xs target ∧ (∀ i < k, ∀ z ∈ xs, ¬ D i z) := by
      intro k
      induction k with
      | zero => exact fun _ => ⟨p,by simp⟩
      | succ k ih =>
        intro h
        obtain ⟨q,prior⟩ := ih (by omega)
        have no : ∀ z ∈ xs, ¬ D k z := by
          intro a ha da
          obtain ⟨us,pr,ne,nt⟩ := bypass q ex (stay k h) (cut k h) ⟨a,ha,da⟩
          exact misses pr ne nt (live (k+1) h)
        refine ⟨keep q (fun a ha => stay k h a ha (no a ha)),?_⟩
        intro i hi
        by_cases e : i = k
        · exact e.symm ▸ no
        · exact prior i (by omega)
    exact (all n (Nat.le_refl n)).2
  · intro no k hk
    have q : Path (F k) home xs target := by
      induction k with
      | zero => exact p
      | succ j ih =>
        exact keep (ih (by omega)) (fun a ha => stay j hk a ha (no j hk a ha))
    exact ⟨xs,q⟩
/-- The first affected departure disconnects the target on the very next
    field, even when a later switch connects it again. -/
theorem firstCut {F : Nat → α → α} {D : Nat → α → Prop} {m : Nat}
    (p : Path (F 0) home xs target) (ex : target ∉ xs)
    (stay : ∀ i ≤ m, ∀ z ∈ xs, ¬ D i z → F (i+1) z = F i z)
    (cut : ∀ z ∈ xs, D m z → Redirect (F (m+1)) home target z)
    (before : ∀ i < m, ∀ z ∈ xs, ¬ D i z) (hit : ∃ z ∈ xs, D m z) :
    (∀ i ≤ m, Path (F i) home xs target) ∧ ¬ Reaches (F (m+1)) home target := by
  have stable : ∀ i ≤ m, Path (F i) home xs target := by
    intro i
    induction i with
    | zero => exact fun _ => p
    | succ i ih =>
      intro h
      exact keep (ih (by omega)) (fun a ha => stay i (by omega) a ha (before i h a ha))
  have h := Nat.le_refl m
  obtain ⟨_,pr,ne,nt⟩ := bypass (stable m h) ex (stay m h) cut hit
  exact ⟨stable,misses pr ne nt⟩
#print axioms forwardCriterion
#print axioms firstCut
end Survival
