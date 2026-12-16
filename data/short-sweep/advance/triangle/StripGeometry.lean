import Std

/-!
# Duplicating the strips of a square trace

The maps and proofs below are about the geometry of the *exterior* of an
arbitrary omitted rectangle. They impose no conditions on the interior.
A rectangle is expanded by s in each direction at each iteration. Top and
bottom have separate horizontal cuts. East and west have separate vertical
cuts. The two cuts of an axis need not even overlap.

This file does not formalise the dynamical finite check or the replay from
blank. It proves the expansion law and unique preimage condition used in
the accompanying induction.
-/
namespace StripGeometry

def span (s : Int) (n : Nat) := (n : Int) * s

@[simp] theorem span_zero (s : Int) : span s 0 = 0 := by
  simp [span]

theorem span_next (s : Int) (n : Nat) : span s (n + 1) = span s n + s := by
  simp [span, Int.add_mul]

def Axis (s c : Int) (n : Nat) (x y : Int) : Prop :=
  (x < c ∧ y = x - span s n) ∨
  (c + 2*s ≤ x ∧ y = x + span s n) ∨
  (c ≤ x ∧ x < c + 2*s ∧
   ∃ k : Nat, k ≤ n ∧ y = x - span s n + 2 * span s k)

variable {s c x y z : Int} {n : Nat}

theorem axis_zero : Axis s c 0 x y ↔ y = x := by
  unfold Axis
  simp
  omega

theorem axis_one (hs : 0 < s) :
    Axis s c 1 x y ↔ (x < c + 2*s ∧ y = x - s) ∨ (c ≤ x ∧ y = x + s) := by
  have u : span s 1 = s := by simp [span]
  unfold Axis
  constructor
  · rintro (h | h | ⟨a,b,k,d,f⟩)
    · omega
    · omega
    · have : k=0 ∨ k=1 := by omega
      rcases this with rfl | rfl
      · rw [span_zero] at f
        omega
      · omega
  · intro h
    by_cases a : x < c
    · left; omega
    by_cases b : x ≥ c+2*s
    · right; left; omega
    right; right
    refine ⟨by omega, by omega, ?_⟩
    rcases h with u1|u1
    · refine ⟨0,by omega,?_⟩
      rw [span_zero]
      omega
    · exact ⟨1,by omega,by omega⟩

/-- One inverse branch on either side of the new join. -/
def contract (s c y : Int) : Int := if y < c+s then y+s else y-s

theorem inverse_one (hs : 0 < s) :
    Axis s c 1 x y ↔ x = contract s c y := by
  rw [axis_one hs]
  unfold contract
  split <;> omega

theorem axis_before (h : x<c) (hs : 0<s) :
    Axis s c n x y ↔ y=x-span s n := by
  unfold Axis
  have hx : ¬ c+2*s≤x := by omega
  simp [h, hx, Int.not_le.mpr h]

theorem axis_after (h : c+2*s≤x) (hs : 0<s) :
    Axis s c n x y ↔ y=x+span s n := by
  unfold Axis
  have hx : ¬ x<c := by omega
  simp [h,hx,Int.not_lt.mpr h]

/-- The two first images are separated by 2s. Exactly one lies in the
middle band. The other supplies the missing end copy. -/
theorem axis_comp (hs : 0 < s) :
    Axis s c (n+1) x z ↔ ∃ y, Axis s c 1 x y ∧ Axis s c n y z := by
  constructor
  · rintro (⟨left,f⟩ | ⟨right,f⟩ | ⟨lo,hi,k,le,f⟩)
    · refine ⟨x-s,(axis_one hs).mpr (Or.inl ⟨by omega,rfl⟩),?_⟩
      rw [axis_before (by omega) hs]
      rw [span_next] at f
      omega
    · refine ⟨x+s,(axis_one hs).mpr (Or.inr ⟨by omega,rfl⟩),?_⟩
      rw [axis_after (by omega) hs]
      rw [span_next] at f
      omega
    · by_cases b : x<c+s
      · cases k with
        | zero =>
          refine ⟨x-s,(axis_one hs).mpr (Or.inl ⟨hi,rfl⟩),?_⟩
          rw [axis_before (by omega) hs]
          rw [span_next,span_zero] at f
          omega
        | succ i =>
          refine ⟨x+s,(axis_one hs).mpr (Or.inr ⟨lo,rfl⟩),Or.inr (Or.inr
            ⟨by omega, by omega, i, by omega, ?_⟩)⟩
          rw [span_next,span_next] at f
          omega
      · by_cases a : k=n+1
        · subst k
          refine ⟨x+s,(axis_one hs).mpr (Or.inr ⟨lo,rfl⟩),?_⟩
          rw [axis_after (by omega) hs]
          rw [span_next] at f
          omega
        · refine ⟨x-s,(axis_one hs).mpr (Or.inl ⟨hi,rfl⟩),Or.inr (Or.inr
            ⟨by omega,by omega,k,by omega,?_⟩)⟩
          rw [span_next] at f
          omega
  · rintro ⟨y,a,b⟩
    rw [axis_one hs] at a
    unfold Axis at b ⊢
    rw [span_next]
    rcases a with ⟨l,rfl⟩ | ⟨r,rfl⟩
    · rcases b with ⟨j,g⟩ | ⟨j,g⟩ | ⟨j,m,k,le,g⟩
      · by_cases h : x<c
        · left; omega
        · right; right
          refine ⟨by omega,by omega,0,by omega,?_⟩
          rw [span_zero]
          omega
      · omega
      · exact Or.inr (Or.inr ⟨by omega,by omega,k,by omega,by omega⟩)
    · rcases b with ⟨j,g⟩ | ⟨j,g⟩ | ⟨j,m,k,le,g⟩
      · omega
      · by_cases h : x≥c+2*s
        · right; left; omega
        · right; right
          refine ⟨by omega,by omega,n+1,by omega,?_⟩
          rw [span_next]
          omega
      · right; right
        refine ⟨by omega,by omega,k+1,by omega,?_⟩
        rw [span_next]
        omega

structure Plan where
  step : Int
  pos : 0<step
  left : Int
  right : Int
  low : Int
  high : Int
  across : Int → Int
  along : Int → Int
  across_inner : ∀ y, left ≤ across y ∧ across y + 2*step ≤ right+1
  along_inner : ∀ x, low ≤ along x ∧ along x + 2*step ≤ high+1
  north : ∀ y z, high<y → high<z → across y=across z
  south : ∀ y z, y<low → z<low → across y=across z
  east : ∀ x z, right<x → right<z → along x=along z
  west : ∀ x z, x<left → z<left → along x=along z

abbrev Cell := Int × Int
namespace Plan
variable (p : Plan)

def Exterior (margin : Int) (a : Cell) : Prop :=
  a.1<p.left-margin ∨ p.right+margin<a.1 ∨
  a.2<p.low-margin ∨ p.high+margin<a.2

def Expand (n : Nat) (a b : Cell) : Prop :=
  Axis p.step (p.across a.2) n a.1 b.1 ∧ Axis p.step (p.along a.1) n a.2 b.2

variable {a b q : Cell}

/-- Expansion after one step may select the other side's cut. For exterior
sources, the affected coordinate lies strictly beyond both possible cuts. -/
theorem stable (out : p.Exterior 0 a) (h : p.Expand 1 a b) :
    p.Expand n b q ↔
    Axis p.step (p.across a.2) n b.1 q.1 ∧ Axis p.step (p.along a.1) n b.2 q.2 := by
  obtain ⟨hx,hy⟩ := h
  rw [axis_one p.pos] at hx hy
  have ax := p.across_inner a.2
  have bx := p.across_inner b.2
  have ay := p.along_inner a.1
  have by' := p.along_inner b.1
  have hp := p.pos
  unfold Expand
  rcases out with w|e|d|u
  · rw [p.west b.1 a.1 (by omega) (by omega)]
    rw [axis_before (c:=p.across b.2) (by omega) hp,axis_before (c:=p.across a.2) (by omega) hp]
  · rw [p.east b.1 a.1 (by omega) (by omega)]
    rw [axis_after (c:=p.across b.2) (by omega) hp,axis_after (c:=p.across a.2) (by omega) hp]
  · rw [p.south b.2 a.2 (by omega) (by omega)]
    rw [axis_before (c:=p.along b.1) (by omega) hp,axis_before (c:=p.along a.1) (by omega) hp]
  · rw [p.north b.2 a.2 (by omega) (by omega)]
    rw [axis_after (c:=p.along b.1) (by omega) hp,axis_after (c:=p.along a.1) (by omega) hp]

theorem compose (out : p.Exterior 0 a) :
    p.Expand (n+1) a q ↔ ∃ b, p.Expand 1 a b ∧ p.Expand n b q := by
  unfold Expand
  rw [axis_comp p.pos,axis_comp p.pos]
  constructor
  · rintro ⟨⟨x,hx,kx⟩,⟨y,hy,ky⟩⟩
    have h : p.Expand 1 a (x,y) := ⟨hx,hy⟩
    exact ⟨(x,y),h,(p.stable out h).mpr ⟨kx,ky⟩⟩
  · rintro ⟨b,h,k⟩
    obtain ⟨i,j⟩ := (p.stable out h).mp k
    exact ⟨⟨b.1,h.1,i⟩,⟨b.2,h.2,j⟩⟩

theorem outward_one {m : Int} (hm : 0 ≤ m) (h : p.Expand 1 a b) :
    p.Exterior m a ↔ p.Exterior (m+p.step) b := by
  obtain ⟨hx,hy⟩ := h
  rw [axis_one p.pos] at hx hy
  have ax := p.across_inner a.2
  have ay := p.along_inner a.1
  have hp := p.pos
  have west : a.1<p.left-m ↔ b.1<p.left-(m+p.step) := by omega
  have east : p.right+m<a.1 ↔ p.right+(m+p.step)<b.1 := by omega
  have south : a.2<p.low-m ↔ b.2<p.low-(m+p.step) := by omega
  have north : p.high+m<a.2 ↔ p.high+(m+p.step)<b.2 := by omega
  unfold Exterior
  rw [west,east,south,north]

theorem outward {m : Int} (hm : 0≤m) (start : p.Exterior 0 a) (h : p.Expand n a b) :
    p.Exterior m a ↔ p.Exterior (m+span p.step n) b := by
  induction n generalizing m a with
  | zero =>
    have same : b=a := Prod.ext (axis_zero.mp h.1) (axis_zero.mp h.2)
    simp [same]
  | succ n ih =>
    obtain ⟨q,h1,h2⟩ := (p.compose start).mp h
    have more := (p.outward_one (m:=0) (by omega) h1).mp start
    have hp := p.pos
    have out : p.Exterior 0 q := by
      unfold Exterior at more ⊢
      omega
    rw [p.outward_one hm h1, ih (m:=m+p.step) (by omega) out h2,span_next]
    have eq : m+p.step+span p.step n=m+(span p.step n+p.step) := by omega
    rw [eq]

theorem inverse (out : p.Exterior p.step b) :
    ∃ a, p.Expand 1 a b ∧ ∀ a', p.Expand 1 a' b → a'=a := by
  have hp := p.pos
  have across_eq : ∀ z : Cell, Axis p.step (p.across z.2) 1 z.1 b.1 ↔
      z.1 = contract p.step (p.across z.2) b.1 := fun _ => inverse_one hp
  have along_eq : ∀ z : Cell, Axis p.step (p.along z.1) 1 z.2 b.2 ↔
      z.2 = contract p.step (p.along z.1) b.2 := fun _ => inverse_one hp
  have pick_x (x : Int) (fixed : ∀ y, contract p.step (p.across y) b.1=x) :
      ∃ a, p.Expand 1 a b ∧ ∀ a', p.Expand 1 a' b → a'=a := by
    refine ⟨(x,contract p.step (p.along x) b.2),⟨(inverse_one hp).mpr (fixed _).symm,
      (inverse_one hp).mpr rfl⟩,?_⟩
    intro a' h
    have first := ((across_eq a').mp h.1).trans (fixed _)
    have second := (along_eq a').mp h.2
    rw [first] at second
    exact Prod.ext first second
  have pick_y (y : Int) (fixed : ∀ x, contract p.step (p.along x) b.2=y) :
      ∃ a, p.Expand 1 a b ∧ ∀ a', p.Expand 1 a' b → a'=a := by
    refine ⟨(contract p.step (p.across y) b.1,y),⟨(inverse_one hp).mpr rfl,
      (inverse_one hp).mpr (fixed _).symm⟩,?_⟩
    intro a' h
    have second := ((along_eq a').mp h.2).trans (fixed _)
    have first := (across_eq a').mp h.1
    rw [second] at first
    exact Prod.ext first second
  rcases out with w|e|d|u
  · apply pick_x (b.1+p.step)
    intro y
    have h := p.across_inner y
    unfold contract
    split <;> omega
  · apply pick_x (b.1-p.step)
    intro y
    have h := p.across_inner y
    unfold contract
    split <;> omega
  · apply pick_y (b.2+p.step)
    intro x
    have h := p.along_inner x
    unfold contract
    split <;> omega
  · apply pick_y (b.2-p.step)
    intro x
    have h := p.along_inner x
    unfold contract
    split <;> omega

/-- Every point outside the enlarged hole belongs to exactly one original
exterior source, including points arbitrarily far beyond the stored box. -/
theorem unique_preimage (out : p.Exterior (span p.step n) b) :
    ∃ a, p.Exterior 0 a ∧ p.Expand n a b ∧
      ∀ a', p.Exterior 0 a' → p.Expand n a' b → a'=a := by
  induction n with
  | zero =>
    rw [span_zero] at out
    refine ⟨b,out,⟨axis_zero.mpr rfl,axis_zero.mpr rfl⟩,?_⟩
    exact fun a' _ h => (Prod.ext (axis_zero.mp h.1) (axis_zero.mp h.2)).symm
  | succ n ih =>
    have hp := p.pos
    rw [span_next] at out
    have out' : p.Exterior (span p.step n) b := by
      unfold Exterior at out ⊢
      omega
    obtain ⟨q,oq,hq,uq⟩ := ih out'
    have grow : p.Exterior p.step q := by
      rw [p.outward (by omega) oq hq, Int.add_comm]
      exact out
    obtain ⟨a,ha,ua⟩ := p.inverse grow
    have oa : p.Exterior 0 a := by
      rw [p.outward_one (by omega) ha,Int.zero_add]
      exact grow
    refine ⟨a,oa,(p.compose oa).mpr ⟨q,ha,hq⟩,?_⟩
    intro a' oa' h
    obtain ⟨z,h1,h2⟩ := (p.compose oa').mp h
    have more := (p.outward_one (m:=0) (by omega) h1).mp oa'
    have oz : p.Exterior 0 z := by
      unfold Exterior at more ⊢
      omega
    have eq := uq z oz h2
    rw [eq] at h1
    exact ua _ h1

end Plan
/-- These plans use the same branch thresholds as the native trace checker.
Within each plan the omitted rectangle J is specified by the four bounds. -/
def six : Plan where
  step := 2
  pos := by decide
  left := -8400
  right := 8420
  low := -8355
  high := 8356
  across := fun _ => 0
  along := fun x => if x>3 then 3500 else -2400
  across_inner := by intro y; decide
  along_inner := by intro x; split <;> decide
  north := by intros; rfl
  south := by intros; rfl
  east := by intros; split <;> split <;> omega
  west := by intros; split <;> split <;> omega

def eight : Plan where
  step := 19
  pos := by decide
  left := -20352
  right := 20371
  low := -20364
  high := 20348
  across := fun _ => 4000
  along := fun _ => -8000
  across_inner := by intro y; decide
  along_inner := by intro x; decide
  north := by intros; rfl
  south := by intros; rfl
  east := by intros; rfl
  west := by intros; rfl

def eleven : Plan where
  step := 2
  pos := by decide
  left := -5
  right := 7
  low := -6
  high := 5
  across := fun y => if y>3 then -2 else -3
  along := fun x => if x>1 then -1 else 0
  across_inner := by intro y; split <;> decide
  along_inner := by intro x; split <;> decide
  north := by intros; split <;> split <;> omega
  south := by intros; split <;> split <;> omega
  east := by intros; split <;> split <;> omega
  west := by intros; split <;> split <;> omega

/-- The reference visit band for LRLLLLLLLLRL at h=44. The omitted rectangle
is K with four layers removed. The expanded width on each side is four. -/
def twelve : Plan where
  step := 2
  pos := by decide
  left := -41
  right := 40
  low := -40
  high := 40
  across := fun y => if y>3 then -1 else -39
  along := fun x => if x>2 then -2 else 0
  across_inner := by intro y; split <;> decide
  along_inner := by intro x; split <;> decide
  north := by intros; split <;> split <;> omega
  south := by intros; split <;> split <;> omega
  east := by intros; split <;> split <;> omega
  west := by intros; split <;> split <;> omega

end StripGeometry

#print axioms StripGeometry.Plan.compose
#print axioms StripGeometry.Plan.outward
#print axioms StripGeometry.Plan.unique_preimage
