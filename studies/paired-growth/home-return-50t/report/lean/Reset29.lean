import Eight29
/- Liam Welsh. Why an altered detached circuit has a freshly reset turn.
   No condition on the length of either path. -/
namespace Reset29
open West Flow Paint Axis Survival Separation28 Race29
variable {a b : Board} {p q z : Pose} {xs ys l : List Pose}

theorem head {f : Pose → Pose} (walk : Path f p xs q) (ne : xs ≠ []) :
    p ∈ xs := by
  cases walk with
  | nil => contradiction
  | step => exact List.mem_cons_self ..

theorem onward {f : Pose → Pose} (walk : Path f p xs q) (mem : z ∈ xs) :
    f z ∈ xs ∨ f z = q := by
  induction walk with
  | nil => simp at mem
  | @step x y rest tail ih =>
    rcases List.mem_cons.mp mem with eq|m
    · subst z
      by_cases h : rest = []
      · subst rest
        cases tail
        exact Or.inr rfl
      · exact Or.inl (List.mem_cons_of_mem _ (head tail h))
    · exact (ih m).imp_left (List.mem_cons_of_mem _)

/-- Starting together and taking the same successors until the first
    different one leaves that departure on both paths. -/
theorem common (path : Path (F a) p xs q) (diff : Altered a b xs)
    (start : p ∈ ys) (closed : ∀ z ∈ ys, F b z ∈ ys) :
    ∃ u∈xs, u∈ys ∧ Changed a b u := by
  induction path with
  | nil => simp [Altered] at diff
  | @step x y rest tail ih =>
    by_cases sw : Changed a b x
    · exact ⟨x,List.mem_cons_self ..,start,sw⟩
    have adv := closed x start
    rw [show F b x = F a x from Classical.byContradiction sw] at adv
    obtain ⟨z,hz,dz⟩ := diff
    have rem : z∈rest := (List.mem_cons.mp hz).resolve_left (fun e => sw (e ▸ dz))
    obtain ⟨w,hw,found⟩ := ih ⟨z,rem,dz⟩ adv
    exact ⟨w,List.mem_cons_of_mem _ hw,found⟩

/-- Number of further visits needed to change the stored turn. -/
def costs (d k : Nat) :=
  (¬(left ((d+k)%10) ↔ left d)) ∧ ∀ n<k, (left ((d+n)%10) ↔ left d)

/-- A change on a detached circuit forces a common departure whose
    new digit is exactly 1 or 5. This is a local cost, not a lower
    bound on a return via some different departure. -/
theorem reset (r : Reach a H) (tr : Trip a b H l) (ok : legal p)
    (before : Detached a p xs) (al : Altered a b xs)
    (after : Path (F b) p ys p) (ne : ys ≠ []) :
    ∃ u∈xs, u∈ys ∧ Changed a b u ∧
      ((val a u=0 ∧ val b u=1 ∧ costs (val b u) 4) ∨
       (val a u=4 ∧ val b u=5 ∧ costs (val b u) 6)) := by
  have st := head after ne
  have closed : ∀ z∈ys, F b z ∈ ys := by
    intro z hz
    rcases onward after hz with h|h
    · exact h
    · exact h.symm ▸ st
  obtain ⟨u,hu,hy,sw⟩ := common before.path al st closed
  obtain ⟨_,⟨_,post⟩⟩ := subpath before.path hu
  have off : u∉l := fun h => absent r tr before (along r tr post h)
  obtain ⟨ready,_,_,_,_,v⟩ := exposed r tr (legalOn before.path hu ok) off sw
  refine ⟨u,hu,hy,sw,?_⟩
  rcases ready with h|h
  · refine Or.inl ⟨h,by omega,?_⟩
    rw [show val b u = 1 by omega]
    unfold costs left
    constructor
    · decide
    · intro n hn
      omega
  · refine Or.inr ⟨h,by omega,?_⟩
    rw [show val b u = 5 by omega]
    unfold costs left
    constructor
    · decide
    · intro n hn
      omega
#print axioms reset
end Reset29
