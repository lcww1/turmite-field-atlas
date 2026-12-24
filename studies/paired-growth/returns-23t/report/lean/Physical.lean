import Arcs
namespace Survival
variable {α : Type} {f : α → α} {a b h x : α} {xs rest : List α}

/-- A frozen path to a target outside the remaining physical path cannot
    enter that path unless it goes back through home. -/
theorem avoidRest
    (p : Path f a xs b) (no : h ∉ xs) (ne : b ≠ h) (away : b ∉ rest)
    (closed : ∀ z ∈ rest, f z ∈ rest ∨ f z = h) :
    ∀ z ∈ xs, z ∉ rest := by
  induction p with
  | nil => simp
  | @step u v ys q ih =>
    have n : h ∉ ys := fun e => no (List.mem_cons_of_mem _ e)
    have later := ih n ne away
    have k : f u ∉ rest ∧ f u ≠ h := by
      cases q with
      | nil => exact ⟨away,ne⟩
      | step =>
        exact ⟨later _ (List.mem_cons_self ..), fun e => n (e ▸ List.mem_cons_self ..)⟩
    intro z m
    rcases List.mem_cons.mp m with e|e
    · subst z
      intro j
      exact (closed u j).elim k.1 k.2
    · exact later z e

theorem disjointAtOpening {walker : α}
    (p : Path f h xs b) (simple : h ∉ xs.tail) (ne : b ≠ h)
    (r : Path f walker rest h) (last : h ∉ rest) (away : b ∉ rest) :
    ∀ z ∈ xs, z ∉ rest := by
  cases p with
  | nil => simp
  | step q =>
    intro z m
    rcases List.mem_cons.mp m with e|e
    · exact e.symm ▸ last
    · exact avoidRest q simple ne away (fun _ m => trailClosed r m) z e

/-- Each write is local. A switched exit other than the physical departure
    must take the physical walker's old exit. Unwalked suffixes still follow
    the original field, and end at home. -/
structure Sweep (F : Nat → α → α) (D : Nat → α → Prop) (n : Nat)
    (home walker target : α) (rest : List α) : Prop where
  route : Path (F 0) walker rest home
  firstReturn : home ∉ rest
  absent : target ∉ rest
  unchanged : ∀ i < n, ∀ z, ¬ D i z → F (i+1) z = F i z
  localStep : ∀ i < n, ∃ y ∈ rest, ∃ tail,
    Path (F 0) (F 0 y) tail home ∧ (∀ z ∈ tail, z ∈ rest) ∧
    SameOn (F 0) (F (i+1)) tail ∧
    (∀ z, D i z → z ≠ y → F (i+1) z = F 0 y)

variable {F : Nat → α → α} {D : Nat → α → Prop} {n : Nat} {walker : α}

/-- Derive the bypass, without assuming a changed prefix already leads home. -/
theorem redirectOfSweep (p : Path (F 0) h xs b) (simple : h ∉ xs.tail)
    (ne : b ≠ h) (run : Sweep F D n h walker b rest) :
    ∀ i < n, ∀ z ∈ xs, D i z → Redirect (F (i+1)) h b z := by
  intro i hi z hz changed
  have outside := disjointAtOpening p simple ne run.route run.firstReturn run.absent z hz
  obtain ⟨y,hy,t,pt,sub,stable,swap⟩ := run.localStep i hi
  have diff : z ≠ y := fun e => outside (e.symm ▸ hy)
  exact toSuffix pt (fun v => run.absent (sub b v)) (swap z changed diff) stable

theorem physicalSurvival (p : Path (F 0) h xs b) (simple : h ∉ xs.tail)
    (ne : b ≠ h) (fresh : b ∉ xs) (run : Sweep F D n h walker b rest) :
    (∀ i ≤ n, Reaches (F i) h b) ↔ (∀ i < n, ∀ z ∈ xs, ¬ D i z) :=
  forwardCriterion p fresh (fun i hi z _ => run.unchanged i hi z)
    (redirectOfSweep p simple ne run)

theorem physicalFirstCut {m : Nat} (p : Path (F 0) h xs b) (simple : h ∉ xs.tail)
    (ne : b ≠ h) (fresh : b ∉ xs) (run : Sweep F D n h walker b rest)
    (hm : m < n) (before : ∀ i < m, ∀ z ∈ xs, ¬ D i z) (hit : ∃ z ∈ xs, D m z) :
    (∀ i ≤ m, Path (F i) h xs b) ∧ ¬ Reaches (F (m+1)) h b :=
  firstCut p fresh (fun i hi z _ => run.unchanged i (by omega) z)
    (redirectOfSweep p simple ne run m hm) before hit
#print axioms disjointAtOpening
#print axioms physicalSurvival
#print axioms physicalFirstCut
end Survival
