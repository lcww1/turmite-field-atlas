import ThirdFar
namespace Third
open West Flow Paint Axis PairBounds
variable {w e t : Bool} {i j k s f : Nat} {b c : Board} {p : Pose} {l : List Pose}
theorem height (v : Passage e k c b p l t) :
    Trip c b p l ∧ p.2.1 ≤ (l.length:Int) ∧ (t=true → 6≤(l.length:Int)+p.2.1) := by
  induction v with
  | start => exact ⟨.beginTrip,by decide,by simp⟩
  | @step b p l t u prev more word ih =>
    have st := Window.shift (b:=b) (p:=p) rfl
    refine ⟨.next ih.1 more,?_,?_⟩
    · simp only [List.length_cons];omega
    intro yes
    simp only [List.length_cons]
    by_cases hit : enters p (F b p)
    · unfold enters at hit;omega
    have := ih.2.2 ((word.other hit).symm.trans yes)
    omega

/-- The first twelve trips must each make the prescribed single passage,
    all remaining completed trips must stay below the strip. No gaps can
    intervene in the first twelve. k counts completed home trips. -/
inductive History (e : Bool) : Nat → Board → Prop where
  | base {a : Board} : Reach a H → History e 0 a
  | next {k : Nat} {a b : Board} {l : List Pose} {t : Bool} :
    History e k a → Passage e k a b H l t → l≠[] → (k<12 → t=true) → History e (k+1) b

set_option maxRecDepth 6000
set_option maxHeartbeats 5000000
theorem compact : ∀ h ∈ List.range 10, ∀ j ∈ List.range 10,
    age h j + budget h j = 12 →
    (homeMask (age h j)).testBit h=true ∧ (eastMask (age h j)).testBit j=true := by decide +kernel

theorem eligible (r : Reach b H) (a : k≤12 → k≤past b) (g : 12≤k+room b) : validPair k b := by
  have h : val b H<10 := smallDigits r _ _
  have j : val b E<10 := smallDigits r _ _
  by_cases bound : k≤12
  · have v := (bounds r).1
    have eq : k=past b := by have := a bound;omega
    rw [eq]
    exact compact _ (List.mem_range.mpr h) _ (List.mem_range.mpr j)
      (show past b+room b=12 by omega)
  have fullH : homeMask k=1023 := by
    simp [homeMask,Array.getD_eq_getD_getElem?]
    rw [List.getElem?_eq_none (by simp;omega)];rfl
  have fullE : eastMask k=1023 := by
    simp [eastMask,Array.getD_eq_getD_getElem?]
    rw [List.getElem?_eq_none (by simp;omega)];rfl
  unfold validPair
  rw [fullH,fullE]
  exact ⟨(full _ (List.mem_range.mpr h)).1,(full _ (List.mem_range.mpr j)).1⟩

theorem prepare (v : History e k b) (tests : ∀ w, test w e=true) :
    Reach b H ∧ (k≤12 → k≤past b) ∧
    (k<limit e → 12≤k+room b → ∃ w, Ready w e k b (start w) [] false) := by
  induction v with
  | @base b r =>
    refine ⟨r,by omega,?_⟩
    intro _ high
    have ok := eligible r (k:=0) (by omega) high
    have h := (full (b 1 1) (List.mem_range.mpr (smallDigits r _ _))).2
    rcases h with h|h
    · exact ⟨true,initialDone r h (tests _) ok⟩
    · exact ⟨false,initialDone r h (tests _) ok⟩
  | @next k b c l t prev pass ne must ih =>
    obtain ⟨r,age,ready⟩ := ih
    obtain ⟨tr,_,height'⟩ := height pass
    have r' := Earlier.realAt r tr
    have less (early : k<12) : past b < past c ∧ room c < room b := by
      have high := height' (must early)
      simp only [H] at high
      exact dec r tr ne (longLive r tr (by omega))
    have a (low : k+1≤12) : k+1≤past c := by
      have := less (by omega);have := age (by omega);omega
    refine ⟨r',a,?_⟩
    intro bound g
    have back : 12≤k+room b := by
      by_cases early : k<12
      · have := less early;omega
      omega
    obtain ⟨w,h⟩ := ready (by omega) back
    have out := (progress r h pass).2.done ne
    exact ⟨w,out (by by_cases hx : k<12;exact .inl (must hx);exact .inr (by omega))
      bound (eligible r' a g)⟩

/-- Even reaching x=3 on the upper approach before touching the strip
    is impossible through trips 20 or 22. -/
theorem reduction (tests : ∀ w, test w e=true) (v : History e k c) (after : 12≤k)
    (pass : Passage e k c b p l false) (x : 3≤p.1) (y : 0≤p.2.1) (z : p.2.1<3) :
    limit e ≤ k := by
  apply Nat.le_of_not_lt
  intro small
  obtain ⟨r,_,go⟩ := prepare v tests
  obtain ⟨w,h⟩ := go (by omega) (by omega)
  exact noEast after x y z (progress r h pass).2
#print axioms reduction
end Third
