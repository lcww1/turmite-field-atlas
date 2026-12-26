import Physical32

/- Derive the physical disjointness assumption from first passage
   alone. The query may have been visited before the tested interval. -/
namespace Last32
open West Flow Paint Survival Cycles32 SwitchCut Stable32 Physical32

variable {α : Type} {g : α → α} {h t p u : α} {xs ys : List α}

/-- A deterministic path cannot encounter each of two distinct
    destinations before the other. -/
theorem earlier (ne : t ≠ h) (a : Path g p xs t) (b : Path g p ys h)
    (noH : h ∉ xs) (noT : t ∉ ys) : False := by
  induction a generalizing ys with
  | nil =>
    cases b with
    | nil => exact ne rfl
    | step => exact noT (List.mem_cons_self ..)
  | step _ ih =>
    cases b with
    | nil => exact noH (List.mem_cons_self ..)
    | step b =>
      exact ih ne b (fun m => noH (List.mem_cons_of_mem _ m))
        (fun m => noT (List.mem_cons_of_mem _ m))

theorem disjoint (ne : t ≠ h) (a : Path g u xs t) (b : Path g p ys h)
    (noH : h ∉ xs) (noT : t ∉ ys) : p ∉ xs := by
  induction a with
  | nil => simp
  | step w ih =>
    intro mem
    rcases List.mem_cons.mp mem with e|m
    · subst p
      exact earlier ne (.step w) b noH noT
    · exact ih ne (fun y => noH (List.mem_cons_of_mem _ y)) noT m

theorem privateRoute (ne : t ≠ h) (mid : p ≠ h) (a : Path g u xs t)
    (b : Path g p ys h) (noH : h ∉ xs.tail) (noT : t ∉ ys) : p ∉ xs := by
  cases a with
  | nil => simp
  | step w =>
    intro mem
    rcases List.mem_cons.mp mem with e|m
    · subst p
      exact earlier ne (.step w) b (by simp only [List.tail_cons] at noH; simp [Ne.symm mid,noH]) noT
    · exact disjoint ne w b noH noT m

variable {B : Nat → Board} {head : Nat → Pose} {n : Nat}
theorem lastChange {xs : List Pose} {t : Pose} (ne : t ≠ H)
    (start : Reach (B 0) (head 0))
    (moves : ∀ i < n, Later t (B i) (head i) (B (i+1)))
    (absent : ∀ i < n, t ≠ head i)
    (cert : Certificate (G (B 0)) H t xs)
    (short : H ∉ xs.tail) :
    ((∀ k ≤ n, Reaches (G (B k)) H t ↔ Reaches (G (B 0)) H t) ↔
     (∀ i < n, ∀ z ∈ xs, ¬edits B head i z)) ∧
    ((∀ i < n, ∀ z ∈ xs, ¬edits B head i z) ↔
     (∀ g, Permitted (edits B head) n (G (B 0)) g →
       (Reaches g H t ↔ Reaches (G (B 0)) H t))) := by
  apply physical start moves cert
  intro i hi clean
  have lead : ∃ u, Path (G (B i)) u xs t := by
    cases cert with
    | attached path _ => exact ⟨_,keep path clean⟩
    | detached path _ _ => exact ⟨_,keep path clean⟩
  obtain ⟨u,a⟩ := lead
  have tail : ∀ {x p y}, Later t x p y → t ≠ p → p ≠ H ∧
      ∃ ys, Path (G x) p ys H ∧ t ∉ ys := by
    intro x p y step diff
    cases step with
    | step r tr mid back off =>
      have ok := (colours (Earlier.realAt r tr)).1
      exact ⟨mid,_,liftPath (remaining r tr (.more mid back)) ok,by simp [diff,off]⟩
  obtain ⟨mid,_,b,off⟩ := tail (moves i hi) (absent i hi)
  exact privateRoute ne mid a b short off

#print axioms lastChange
end Last32
