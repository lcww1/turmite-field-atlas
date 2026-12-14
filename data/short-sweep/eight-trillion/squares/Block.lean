import Section
/-!
A finite, section-by-section hypothesis implies all stretched runs.
Each join uses only the reference states and the section's own displacement.
-/
namespace StripMotion
open StripGeometry

variable {σ : Type}
abbrev Duration := Nat → Nat → Nat

inductive Checked (p : Plan) (P : Cell → Prop) (w : Rule σ) :
    Corner → State σ → Corner → State σ → Duration → Prop
  | leg (q : Section) (s : State σ) (n : Nat) (A : Cell → Prop)
      (sub : ∀ z, A z → P z)
      (foot : ∀ z, A z → q.Foot p z)
      (pass : Within w A s n)
      (join : q.Join p s.head (run w s n).head) :
      Checked p P w q.first s q.last (run w s n) (fun a b => (q.extra a b+1)*n)
  | seq {c d e s t u i j}
      (front : Checked p P w c s d t i) (back : Checked p P w d t e u j) :
      Checked p P w c s e u (fun a b => i a b + j a b)

variable {p : Plan} {P : Cell → Prop} {w : Rule σ}
variable {c d : Corner} {s t : State σ} {D : Duration}

def Aligned (p : Plan) (P : Cell → Prop) (a b : Nat)
    (c : Corner) (s u : State σ) : Prop :=
  u.head=s.head.shift (c.shift p a b) ∧ Matches p a b P s.tape u.tape

theorem Checked.transport (h : Checked p P w c s d t D)
    (out : ∀ z,P z → p.Exterior 0 z) {a b : Nat} {u : State σ}
    (e : Aligned p P a b c s u) :
    Aligned p P a b d t (run w u (D a b)) ∧
    Within w (Image p a b P) u (D a b) := by
  induction h generalizing u with
  | leg q s n A sub foot pass join =>
    let cp:=Section.copies foot a b
    have start : u.head=s.head.shift (cp.offset 0) := by
      change u.head=s.head.shift (q.delta p a b 0)
      rw [q.start_delta,e.1]
    have glue : ∀ i,i<cp.last →
        (run w s n).head.shift (cp.offset i)=s.head.shift (cp.offset (i+1)) :=
      fun _ hi => Section.joined join hi
    obtain ⟨board,head,kept⟩:=cp.all_copies w s u n out sub pass e.2 start glue
    refine ⟨⟨?_,board⟩,kept⟩
    rw [←q.last_delta]
    exact head
  | seq front back ih ij =>
    obtain ⟨mid,left⟩ := ih e
    obtain ⟨endState,right⟩ := ij mid
    constructor
    · rw [run_add]
      exact endState
    · exact left.concat right

theorem Checked.lower (h : Checked p P w c s d t D) (a b : Nat) :
    D 0 0 ≤ D a b := by
  induction h with
  | leg q s n A sub foot pass join =>
    apply Nat.mul_le_mul_right
    cases q <;> simp [Section.extra]
  | seq front back ih ij => exact Nat.add_le_add ih ij

/-- Predicates need only be checked inside a finite rectangle. A source
whose first image is outside this rectangle must carry the virgin label. -/
structure Certificate (p : Plan) (w : Rule σ) where
  P : Cell → Prop
  margin : Int
  nonnegative : 0≤margin
  outside : ∀ z, P z → p.Exterior 0 z
  inside : ∀ z, P z → ¬ p.Exterior margin z
  blank : σ
  entrance : State σ
  exit : State σ
  corner : Corner
  duration : Duration
  positive : 0 < duration 0 0
  checked : Checked p P w corner entrance corner exit duration
  pose : exit.head=entrance.head.shift (corner.shift p 1 1)
  closure : ∀ z,P z → ∀ q,p.Expand 1 z q → P q ∨ p.Exterior margin q
  compare : ∀ z,P z → ∀ q,p.Expand 1 z q →
    (P q → exit.tape q=entrance.tape z) ∧
    (p.Exterior margin q → blank=entrance.tape z)

namespace Certificate
variable (f : Certificate p w)

def Ready (a b : Nat) (s : State σ) : Prop :=
  Aligned p f.P a b f.corner f.entrance s ∧
  ∀ y,p.Beyond a b f.margin y → s.tape y=f.blank

theorem original (virgin : ∀ y,p.Exterior f.margin y → f.entrance.tape y=f.blank) :
    f.Ready 0 0 f.entrance := by
  refine ⟨⟨?_,?_⟩,?_⟩
  · simp [Corner.shift,signed,Pose.shift,add,span_zero]
  · intro z hz y h
    rw [p.stretch_zero] at h
    rw [h]
  · intro y hy
    exact virgin y (p.beyond_zero.mp hy)

theorem block (a b : Nat) (u : State σ) (arrived : f.Ready a b u) :
    f.Ready (a+1) (b+1) (run w u (f.duration a b)) ∧
    Within w (Image p a b f.P) u (f.duration a b) := by
  obtain ⟨⟨head,tape⟩,inside⟩ := f.checked.transport f.outside arrived.1
  have virgin : ∀ y,p.Beyond a b f.margin y →
       (run w u (f.duration a b)).tape y=f.blank := by
    intro y hy
    have off : ¬ Image p a b f.P y := by
      rintro ⟨z,hz,q⟩
      exact f.inside z hz ((p.outward2 f.nonnegative q).mpr hy)
    exact (inside.unchanged off).trans (arrived.2 y hy)
  refine ⟨⟨⟨?_,?_⟩,?_⟩,inside⟩
  · rw [head,f.pose,Corner.next]
  · intro z hz y hy
    obtain ⟨q,h1,h2⟩ := (p.compose2 (f.outside z hz)).mp hy
    obtain ⟨here,far⟩:=f.compare z hz q h1
    rcases f.closure z hz q h1 with hp | away
    · exact (tape q hp y h2).trans (here hp)
    · exact (virgin y ((p.outward2 f.nonnegative h2).mp away)).trans (far away)
  · intro y hy
    exact virgin y (p.beyond_step hy)

def clock (f : Certificate p w) (a b : Nat) : Nat → Nat
  | 0 => 0
  | n+1 => clock f a b n + f.duration (a+n) (b+n)

theorem clock_grows (a b n : Nat) : f.clock a b n < f.clock a b (n+1) := by
  rw [clock]
  have := f.checked.lower (a+n) (b+n)
  have := f.positive
  omega

theorem iterate (a b : Nat) (s : State σ) (e : f.Ready a b s) (n : Nat) :
    f.Ready (a+n) (b+n) (run w s (f.clock a b n)) := by
  induction n with
  | zero => exact e
  | succ n ih =>
    rw [clock,run_add]
    exact (f.block _ _ _ ih).1

/-- A finite seed is obtained by assigning only the projected labels.
All sites outside the stretched reference rectangle are blank. -/
noncomputable def seed (a b : Nat) : State σ := by
  classical
  exact ⟨f.entrance.head.shift (f.corner.shift p a b),fun y =>
    if h : ∃ z, f.P z ∧ p.Stretch a b z y then f.entrance.tape h.choose else f.blank⟩

theorem prepared (a b : Nat) : f.Ready a b (f.seed a b) := by
  classical
  refine ⟨⟨rfl,?_⟩,?_⟩
  · intro z hz y e
    have projected : ∃ x, f.P x ∧ p.Stretch a b x y := ⟨z,hz,e⟩
    have uniq : z = projected.choose := p.injective2 (f.outside z hz) e projected.choose_spec.2
    simp only [seed,dite_eq_left projected]
    exact congrArg f.entrance.tape uniq.symm
  · intro y hy
    have away : ¬ ∃ x, f.P x ∧ p.Stretch a b x y := by
      rintro ⟨z,hz,e⟩
      exact f.inside z hz ((p.outward2 f.nonnegative e).mpr hy)
    simp only [seed,dite_eq_right away]

theorem from_seed (a b n : Nat) :
    f.Ready (a+n) (b+n) (run w (f.seed a b) (f.clock a b n)) :=
  f.iterate a b _ (f.prepared a b) n

end Certificate
end StripMotion
#print axioms StripMotion.Checked.transport
#print axioms StripMotion.Certificate.iterate
#print axioms StripMotion.Certificate.from_seed
