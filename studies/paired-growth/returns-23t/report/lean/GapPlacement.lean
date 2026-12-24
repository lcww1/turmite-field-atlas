import GapDetours
/- A theorem on physical boards, for any reachable home, with no
   restriction on the rest of the board or on excursion lengths. -/
namespace Spacing
open West Flow Paint Axis TwoRow Window
variable {g : Nat} {a b c : Board} {p q : Pose} {i k : Nat} {l : List Pose}
  {t u : Bool}

theorem advance (r : Reach a H) (tr : Trip a b p l) (more : p≠H ∨ l=[])
    (word : Rule k p (F b p) t u) (s : Stage g k b p l t) :
    Stage g k (update b p) (F b p) (p::l) u := by
  have now := Earlier.realAt r tr
  have fresh := (List.nodup_cons.mp (simpleTrip r (Trip.next tr more))).1
  by_cases ex : Outside p
  · exact remoteStep now rfl word more s ex
  unfold Outside at ex
  cases s with
  | box i h pos _ go => exact localStep now h pos go word fresh
  | home yes past => exact False.elim (past (more.resolve_left (fun h => h yes)))
  | _ => omega

/-- The flag is false until the unique entrance. The pre-filled silent trip forbids an entrance. Only the entrance and
    landing are prescribed. All intervening steps are real updates. -/
inductive Passage (g k : Nat) (a : Board) : Board → Pose → List Pose → Bool → Prop where
  | start : Passage g k a a H [] (k==g)
  | step {b : Board} {p : Pose} {l : List Pose} {t u : Bool} : Passage g k a b p l t → (p≠H ∨ l=[]) →
    Rule k p (F b p) t u → Passage g k a (update b p) (F b p) (p::l) u

theorem progress (r : Reach a H) (first : Ready g k a 4 [] (k==g))
    (w : Passage g k a b p l t) : Trip a b p l ∧ Stage g k b p l t := by
  induction w with
  | start => exact ⟨.beginTrip,.box 4 (by decide) rfl (.inr rfl) first⟩
  | step _ more word ih =>
    exact ⟨.next ih.1 more,advance r ih.1 more word ih.2⟩


/-- With slot g counted from zero, trips 0..6 have one contact
    each except for trip g, which must be a nonempty silent trip. -/
inductive Series (g : Nat) : Nat → Board → Prop where
  | base {a : Board} : Reach a H → Series g 0 a
  | next {k : Nat} {a b : Board} {l : List Pose} :
    Series g k a → Passage g k a b H l true → l≠[] → Series g (k+1) b

theorem ready (hg : g ∈ [1,2,4,5]) (w : Series g k b) :
    Reach b H ∧ Ready g k b 4 [] (k==g) := by
  induction w with
  | base r =>
    have ne : 0≠g := by simp at hg;omega
    exact ⟨r,by rw [beq_eq_false_iff_ne.mpr ne];exact init hg r⟩
  | next _ pass ne ih =>
    obtain ⟨trip,stage⟩ := progress ih.1 ih.2 pass
    exact ⟨Earlier.realAt ih.1 trip,stage.done ne⟩

theorem lastBox (r : Reach b (decode i)) (go : Ready g 7 b i l false)
    (h : i<16) (fresh : decode i ∉ l)
    (high : 2≤(F b (decode i)).2.1) : (F b (decode i)).1≤ 0 := by
  obtain ⟨j,v,opts⟩ := jump go h fresh (smallDigits r _ _)
  by_cases inner : j<16
  · have eq : F b (decode i)=decode j := by simpa [expected,inner] using v
    rw [eq] at high
    have := coordinates j inner
    omega
  by_cases direct : j=17
  · subst j
    have eq : F b (decode i)=(0,2,0) := by simpa [expected] using v
    rw [eq];decide
  have nr : j≠20 := fun eq => (opts.right eq).1 rfl
  by_cases down : j=16
  · subst j
    simp [expected] at v
    omega
  by_cases good : j=18
  · subst j
    have eq : F b (decode i)=(-2,2,0) := by simpa [expected] using v
    rw [eq];decide
  by_cases left : j=19
  · subst j
    have eq : F b (decode i)=(-3,0,3) := by simpa [expected] using v
    rw [eq];decide
  simp [expected,inner,down,direct,good,left,nr] at v

theorem finalMove (r : Reach a H) (tr : Trip a b p l) (more : p≠H ∨ l=[])
    (s : Stage g 7 b p l false) (high : 2≤(F b p).2.1) : (F b p).1≤ 0 := by
  have fresh := (List.nodup_cons.mp (simpleTrip r (Trip.next tr more))).1
  cases s with
  | box i h pos _ go =>
    subst p
    exact lastBox (Earlier.realAt r tr) go h fresh high
  | west x _ _ =>
    have geom := shift (b:=b) (p:=p) rfl
    omega
  | east _ _ _ early => exact False.elim (early rfl)
  | above _ used => cases used
  | below low =>
    have geom := shift (b:=b) (p:=p) rfl
    omega
  | home yes past => exact False.elim (past (more.resolve_left (fun h => h yes)))

theorem traceBound (hg : g ∈ [1,2,4,5]) (w : Series g 7 a) (tr : Trip a b p l)
    (before : ∀ z∈l, z.2.1<2) :
    (p.2.1<2 → Stage g 7 b p l false) ∧ (2≤p.2.1 → p.1≤ 0) := by
  obtain ⟨r,first⟩ := ready hg w
  have ne : 7≠g := by simp at hg;omega
  simp only [beq_eq_false_iff_ne.mpr ne] at first
  induction tr with
  | beginTrip =>
    exact ⟨fun _ => .box 4 (by decide) rfl (.inr rfl) first,by simp [H]⟩
  | @next b p l tr more ih =>
    have low : p.2.1<2 := before p (by simp)
    have st := (ih (fun z e => before z (List.mem_cons_of_mem _ e))).1 low
    refine ⟨fun last => advance r tr more ?_ st,finalMove r tr more st⟩
    exact ⟨by unfold enters;intro;omega,fun _ => rfl,by intro;omega⟩


/-- If a single silent trip is inserted between the first and the
    shifted contact, it must follow contact three or six. -/
theorem place (hg : 1≤g ∧ g≤6) (w : Series g 7 a) (tr : Trip a b p l)
    (prev : ∀ z∈l, z.2.1<2) (hit : p=(2,2,0)) : g=3 ∨ g=6 := by
  apply Classical.byContradiction;intro no
  have hh : g ∈ [1,2,4,5] := by simp;omega
  subst p
  have bad := (traceBound hh w tr prev).2 (by decide)
  contradiction
#print axioms place
end Spacing
