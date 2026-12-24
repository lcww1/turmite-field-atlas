import ThirdSides
namespace Third
open West Flow Paint Axis PairBounds
variable {w e t u east : Bool} {i j k s f : Nat} {a : Sets}
  {b c : Board} {p q : Pose} {l : List Pose}

theorem outsideStep (r : Reach b p) (word : Rule e k p (F b p) t u)
    (more : p≠H ∨ l=[]) (v : Stage w e k b p l t) (ex : Outside w p) :
    Stage w e k (update b p) (F b p) (p::l) u := by
  have st := Window.shift (b:=b) (p:=p) rfl
  have span : 2≤off w ∧ off w≤3 := by cases w <;> decide
  have keep : ¬ enters p (F b p) := by
    intro hit
    have y := (word.first hit).2.2.2
    unfold enters at hit
    unfold Outside at ex
    split at y <;> omega
  have sameU := word.other keep
  subst u
  cases v with
  | box i h eq =>
    rw [eq] at ex
    exact (coords w h ex).elim
  | far d x y z go =>
    have s := go.remoteSide ex
    have lo : (F b p).2.1<3 := by unfold enters at keep;omega
    by_cases low : (F b p).2.1<0
    · exact .below low s.stop
    by_cases beyond : Beyond w d (F b p)
    · exact .far d beyond (by omega) lo s
    have target : lane w d (F b p) := by
      have h := valid b p (colours r).1
      refine ⟨?_,?_,by omega,lo,h⟩ <;> cases d <;> simp only [Beyond,Bool.false_eq_true,↓reduceIte] at x beyond ⊢ <;> omega
    obtain ⟨i,h,y,g⟩ := s.back _ target
    have ne : F b p ≠ H := by
      intro bad
      rw [bad] at target
      cases d <;> simp [lane,H] at target
    exact .box i h y (.inl ne) g
  | above hi yes g =>
    subst t
    have landing := aboveRemote g ex
    by_cases top : 3≤(F b p).2.1
    · exact .above top rfl landing
    have back := word.back hi (by omega)
    unfold Landing at landing
    by_cases sh : shortLand e k
    · rw [ite_eq_left sh] at back landing
      exact .box (if w then 23 else 21) (by cases w <;> decide)
        (by rw [back];cases w <;> decide) (.inl (by rw [back];decide)) landing
    rw [ite_eq_right sh] at back landing
    exact .far false (by simp only [Beyond, Bool.false_eq_true,↓reduceIte];omega)
      (by omega) (by omega) landing
  | below low g =>
    have out := endRemote g ex
    by_cases down : (F b p).2.1<0
    · exact .below down out
    exact .home (onlyHome r low (by omega)) (by simp) out
  | home yes past => exact (past (more.resolve_left (fun h => h yes))).elim

inductive Passage (e : Bool) (k : Nat) (a : Board) : Board → Pose → List Pose → Bool → Prop where
  | start : Passage e k a a H [] false
  | step {b : Board} {p : Pose} {l : List Pose} {t u : Bool} : Passage e k a b p l t →
    (p≠H ∨ l=[]) → Rule e k p (F b p) t u → Passage e k a (update b p) (F b p) (p::l) u

theorem progress (r : Reach c H) (first : Ready w e k c (start w) [] false)
    (pass : Passage e k c b p l t) : Trip c b p l ∧ Stage w e k b p l t := by
  induction pass with
  | start => exact ⟨.beginTrip,.box _ (by cases w <;> decide) (hs w).1.symm (.inr rfl) first⟩
  | @step b p l t u prev more word ih =>
    have next := Trip.next ih.1 more
    refine ⟨next,?_⟩
    by_cases ex : Outside w p
    · exact outsideStep (Earlier.realAt r ih.1) word more ih.2 ex
    have fresh := (List.nodup_cons.mp (simpleTrip r next)).1
    obtain ⟨tr,s⟩ := ih
    cases s with
    | box i h pos _ go =>
      subst p;exact localStep r tr h go word fresh
    | far d x =>
      cases d <;> simp [Beyond,Outside] at ex x <;> omega
    | above hi => unfold Outside at ex;omega
    | below lo => unfold Outside at ex;omega
    | home yes past => exact (past (more.resolve_left (fun h => h yes))).elim

/-- On any subsequent silent trip in range, the ant cannot get past the
    east boundary of the selected box while still in the upper half. -/
theorem noEast (a : 12≤k) (x : 3≤p.1) (y : 0≤p.2.1) (z : p.2.1<3)
    (v : Stage w e k b p l false) : False := by
  have span : 2≤off w ∧ off w≤3 := by cases w <;> decide
  cases v with
  | box i h eq =>
    have co := coords w h
    unfold Outside at co
    rw [eq] at x
    omega
  | far d b _ _ o =>
    cases d
    · simp [Beyond] at b;omega
    · have := o.early rfl;omega
  | home eq => rw [eq] at x;revert x;decide
  | _ => omega
#print axioms progress
end Third
