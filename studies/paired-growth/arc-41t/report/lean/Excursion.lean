import Paint
namespace Paint
open West Flow

/- Paths are stored last departure first. Advance only until the first return. -/
inductive Trip (b₀ : Board) : Board → Pose → List Pose → Prop where
  | beginTrip : Trip b₀ b₀ H []
  | next {b p l} : Trip b₀ b p l → (p ≠ H ∨ l = []) →
       Trip b₀ (update b p) (F b p) (p::l)

structure Good (b₀ b : Board) (i : Label) (p : Pose) (l : List Pose) : Prop where
  simple : l.Nodup
  current : legal p
  colour : i p = i H
  earlier : ∀ z ∈ l, legal z ∧ i z = i H
  previous : ∀ z ∈ p::l, z ≠ H → ∃ q ∈ l, F b₀ q = z
  fresh : p ∉ l ∨ p=H
  untouched : ∀ z, (∀ q ∈ l, ¬ same z q) → val b z = val b₀ z
  frozen : ∀ z, legal z → i z = i H → z ∉ l → F b z = F b₀ z

theorem track {b₀ b : Board} {i : Label} {p : Pose} {l : List Pose}
    (k : linked b₀ i i) (r : Trip b₀ b p l) : Good b₀ b i p l := by
  induction r with
  | beginTrip => exact ⟨by simp,by simp [legal,H],rfl,by simp,by simp,by simp,
      fun _ _ => rfl, fun _ _ _ _ => rfl⟩
  | @next b p l _ h ih =>
    have fresh : p ∉ l := by
      rcases h with ne|nil
      · exact ih.fresh.resolve_right ne
      · simp [nil]
    have eq := ih.frozen p ih.current ih.colour fresh
    rw [eq]
    refine ⟨List.nodup_cons.mpr ⟨fresh,ih.simple⟩, valid _ _ ih.current,?_,?_,?_,?_,?_,?_⟩
    · exact (k.1 p ih.current).symm.trans ih.colour
    · simp only [List.forall_mem_cons]
      exact ⟨⟨ih.current,ih.colour⟩,ih.earlier⟩
    · intro z mem ne
      rcases List.mem_cons.mp mem with e|m
      · exact ⟨p,by simp,e.symm⟩
      obtain ⟨u,w,r⟩ := ih.previous z m ne
      exact ⟨u,List.mem_cons_of_mem _ w,r⟩
    · by_cases endpt : F b₀ p = H
      · exact Or.inr endpt
      left
      intro seen
      obtain ⟨q,m,e⟩ := ih.previous _ seen endpt
      have eqp := inject b₀ (ih.earlier q m).1 ih.current e
      exact fresh (eqp ▸ m)
    · intro z hz
      rw [away b (hz p (by simp))]
      exact ih.untouched z fun q m => hz q (List.mem_cons_of_mem _ m)
    · intro z a v outside
      simp only [List.mem_cons,not_or] at outside
      by_cases j : same z p
      · have odd := (k.2.1 z p a ih.current j outside.1).mp (v.trans ih.colour.symm)
        have u : val b z = val b₀ z := by
          apply ih.untouched
          intro q m e
          have ne : z ≠ q := fun he => outside.2 (he.symm ▸ m)
          have qeq := triple a ih.current (ih.earlier q m).1 j e outside.1 ne
          exact fresh (qeq.symm ▸ m)
        have w : val (update b p) z = (val b₀ z+1)%10 := by
          rw [atCell j,change,← atCell (b:=b) j,u]
        unfold F;rw [w];exact keep _ (stays (k.2.2 z) odd)
      · rw [← ih.frozen z a v outside.2]
        unfold F;rw [away b j]

theorem simpleTrip {b₀ b : Board} {p : Pose} {l : List Pose}
    (k : Reach b₀ H) (r : Trip b₀ b p l) : l.Nodup := by
  obtain ⟨_,v⟩ := atHome k
  exact (track v r).simple

theorem frozenStep {b₀ b : Board} {p : Pose} {l : List Pose}
    (k : Reach b₀ H) (r : Trip b₀ b p l) (h : p ≠ H ∨ l = []) :
    F b p = F b₀ p := by
  obtain ⟨_,v⟩ := atHome k
  have t := track v r
  refine t.frozen p t.current t.colour ?_
  rcases h with e|e
  · exact t.fresh.resolve_right e
  · simp [e]

theorem countOnce (l : List Pose) (q : Pose) (h : l.Nodup) : l.count q ≤ 1 := by
  induction l with
  | nil => simp
  | cons p t ih =>
    obtain ⟨ne,rest⟩ := List.nodup_cons.mp h
    by_cases e : p=q
    · subst p
      simp [List.count_eq_zero_of_not_mem ne]
    · simp [e,ih rest]
theorem oneMarker {b₀ b : Board} {p : Pose} {l : List Pose}
    (k : Reach b₀ H) (r : Trip b₀ b p l) :
    l.count (48,10,0) ≤ 1 :=
  countOnce _ _ (simpleTrip k r)

theorem noSecondArrival {b₀ b : Board} {l : List Pose}
    (k : Reach b₀ H) (r : Trip b₀ b (48,10,0) l) : (48,10,0) ∉ l := by
  obtain ⟨_,v⟩ := atHome k
  exact (track v r).fresh.resolve_right (by decide)
#print axioms simpleTrip
#print axioms frozenStep
#print axioms oneMarker
#print axioms noSecondArrival
end Paint
