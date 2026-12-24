import Detours
/- A theorem on physical boards, for any reachable home, with no
   restriction on the rest of the board or on excursion lengths. -/
namespace Window
open West Flow Paint Axis TwoRow
variable {a b c : Board} {p q : Pose} {i k : Nat} {l : List Pose}
  {t u : Bool}

theorem advance (r : Reach a H) (tr : Trip a b p l) (more : p≠H ∨ l=[])
    (word : Rule k p (F b p) t u) (s : Stage k b p l t) :
    Stage k (update b p) (F b p) (p::l) u := by
  have now := Earlier.realAt r tr
  have fresh := (List.nodup_cons.mp (simpleTrip r (Trip.next tr more))).1
  by_cases ex : Outside p
  · exact remoteStep now rfl word more s ex
  unfold Outside at ex
  cases s with
  | box i h pos _ go => exact localStep now h pos go word fresh
  | home yes past => exact False.elim (past (more.resolve_left (fun h => h yes)))
  | _ => omega

/-- The flag is false until the unique entrance. Only the entrance and
    landing are prescribed. All intervening steps are real updates. -/
inductive Passage (k : Nat) (a : Board) : Board → Pose → List Pose → Bool → Prop where
  | start : Passage k a a H [] false
  | step {b : Board} {p : Pose} {l : List Pose} {t u : Bool} : Passage k a b p l t → (p≠H ∨ l=[]) →
    Rule k p (F b p) t u → Passage k a (update b p) (F b p) (p::l) u

theorem progress (r : Reach a H) (first : Ready k a 4 [] false)
    (w : Passage k a b p l t) : Trip a b p l ∧ Stage k b p l t := by
  induction w with
  | start => exact ⟨.beginTrip,.box 4 (by decide) rfl (.inr rfl) first⟩
  | step _ more word ih =>
    exact ⟨.next ih.1 more,advance r ih.1 more word ih.2⟩

/-- A sequence of successive complete physical home trips, beginning at a
    reachable home, with one (0,2,N) to (−1,1,S) strip passage per trip. -/
inductive Repeats : Nat → Board → Prop where
  | base {a : Board} : Reach a H → Repeats 0 a
  | next {k : Nat} {a b : Board} {l : List Pose} : Repeats k a → Passage k a b H l true → Repeats (k+1) b

theorem ready (w : Repeats k b) :
    Reach b H ∧ Ready k b 4 [] false ∧ (k=6 → correct (val b H)=true) := by
  induction w with
  | base r => exact ⟨r,init r,by omega⟩
  | next _ pass ih =>
    obtain ⟨trip,stage⟩ := progress ih.1 ih.2.1 pass
    exact ⟨Earlier.realAt ih.1 trip,stage.done.2,fun h => stage.done.1 (by omega)⟩

theorem lastBox (r : Reach b (decode i)) (go : Ready 6 b i l false)
    (h : i<16) (fresh : decode i ∉ l)
    (high : 2≤(F b (decode i)).2.1) : (F b (decode i)).1≤ -2 := by
  obtain ⟨j,v,opts⟩ := jump go h fresh (smallDigits r _ _)
  by_cases inner : j<16
  · have eq : F b (decode i)=decode j := by simpa [expected,inner] using v
    rw [eq] at high
    have := coordinates j inner
    omega
  have ne : j≠17 := fun eq => (opts.enter eq).1 rfl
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
  simp [expected,inner,down,ne,good,left,nr] at v

theorem finalMove (r : Reach a H) (tr : Trip a b p l) (more : p≠H ∨ l=[])
    (s : Stage 6 b p l false) (high : 2≤(F b p).2.1) : (F b p).1≤ -2 := by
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

theorem traceBound (w : Repeats 6 a) (tr : Trip a b p l)
    (before : ∀ z∈l, z.2.1<2) :
    (p.2.1<2 → Stage 6 b p l false) ∧ (2≤p.2.1 → p.1≤ -2) := by
  obtain ⟨r,first,_⟩ := ready w
  induction tr with
  | beginTrip =>
    exact ⟨fun _ => .box 4 (by decide) rfl (.inr rfl) first,by simp [H]⟩
  | @next b p l tr more ih =>
    have low : p.2.1<2 := before p (by simp)
    have st := (ih (fun z e => before z (List.mem_cons_of_mem _ e))).1 low
    refine ⟨fun last => advance r tr more ?_ st,finalMove r tr more st⟩
    exact ⟨by unfold enters;intro;omega,fun _ => rfl,by intro;omega⟩

/-- After the six specified trips the next home digit is 1, 3 or 4.
    If the seventh trip reaches the strip, its first entrance has x ≤ −2. -/
theorem seventh (w : Repeats 6 a) :
    (val a H=1 ∨ val a H=3 ∨ val a H=4) ∧
    ∀ {b : Board} {p : Pose} {l : List Pose}, Trip a b p l → (∀ z∈l, z.2.1<2) → 2≤p.2.1 → p.1≤ -2 := by
  constructor
  · have dig := (ready w).2.2 rfl
    simp [correct] at dig
    omega
  · exact fun tr prev => (traceBound w tr prev).2
#print axioms seventh
end Window
