import TurmiteLean.Lattice

namespace TurmiteLean

/-- Integer extrema of arc-supporting cell centres; widths in the census add one. -/
structure BoundingBox where
  xmin : Int
  xmax : Int
  ymin : Int
  ymax : Int
  validX : xmin ≤ xmax
  validY : ymin ≤ ymax
  deriving DecidableEq, Repr

namespace BoundingBox
abbrev OptionalBox := Option BoundingBox

def empty : OptionalBox := none

def point (c : Cell) : OptionalBox := some ⟨c.1,c.1,c.2,c.2,Int.le_refl _,Int.le_refl _⟩

def hull : OptionalBox → OptionalBox → OptionalBox
  | none,b => b
  | a,none => a
  | some a,some b => some ⟨min a.xmin b.xmin,max a.xmax b.xmax,
      min a.ymin b.ymin,max a.ymax b.ymax,by have := a.validX; have := b.validX; omega,
      by have := a.validY; have := b.validY; omega⟩

def Contains : OptionalBox → Cell → Prop
  | none,_ => False
  | some b,c => b.xmin ≤ c.1 ∧ c.1 ≤ b.xmax ∧ b.ymin ≤ c.2 ∧ c.2 ≤ b.ymax

/-- Coordinate inclusion, with empty below every box. -/
def Below : OptionalBox → OptionalBox → Prop
  | none,_ => True
  | some _,none => False
  | some a,some b => b.xmin ≤ a.xmin ∧ a.xmax ≤ b.xmax ∧ b.ymin ≤ a.ymin ∧ a.ymax ≤ b.ymax

theorem ext {a b : BoundingBox} (x₀ : a.xmin = b.xmin) (x₁ : a.xmax = b.xmax)
    (y₀ : a.ymin = b.ymin) (y₁ : a.ymax = b.ymax) : a = b := by
  cases a; cases b; simp_all

theorem below_refl (a : OptionalBox) : Below a a := by cases a <;> simp [Below]
theorem below_trans {a b c : OptionalBox} (h : Below a b) (k : Below b c) : Below a c := by
  cases a <;> cases b <;> cases c <;> simp_all [Below] <;> omega

theorem below_antisymm {a b : OptionalBox} (h : Below a b) (k : Below b a) : a = b := by
  cases a with
  | none => cases b <;> simp_all [Below]
  | some a =>
    cases b with
    | none => simp_all [Below]
    | some b =>
      simp only [Below] at h k
      exact congrArg some (ext (by omega) (by omega) (by omega) (by omega))

theorem point_below (c : Cell) (b : OptionalBox) : Below (point c) b ↔ Contains b c := by
  cases b <;> rfl

theorem below_iff_contains (a b : OptionalBox) : Below a b ↔ ∀ c, Contains a c → Contains b c := by
  cases a with
  | none => simp [Below,Contains]
  | some a =>
    cases b with
    | none =>
      simp only [Below,Contains]
      constructor
      · intro h; exact h.elim
      · intro h; exact h (a.xmin,a.ymin) ⟨Int.le_refl _,a.validX,Int.le_refl _,a.validY⟩
    | some b =>
      simp only [Below,Contains]
      constructor
      · intro h c hc; omega
      · intro h
        have l := h (a.xmin,a.ymin) ⟨Int.le_refl _,a.validX,Int.le_refl _,a.validY⟩
        have u := h (a.xmax,a.ymax) ⟨a.validX,Int.le_refl _,a.validY,Int.le_refl _⟩
        exact ⟨l.1,u.2.1,l.2.2.1,u.2.2.2⟩

theorem hull_below (a b c : OptionalBox) : Below (hull a b) c ↔ Below a c ∧ Below b c := by
  cases a <;> cases b <;> cases c <;> simp_all [Below,hull] <;> omega

theorem hull_left (a b : OptionalBox) : Below a (hull a b) :=
  ((hull_below a b (hull a b)).mp (below_refl _)).1
theorem hull_right (a b : OptionalBox) : Below b (hull a b) :=
  ((hull_below a b (hull a b)).mp (below_refl _)).2

theorem hull_comm (a b : OptionalBox) : hull a b = hull b a :=
  below_antisymm ((hull_below _ _ _).mpr ⟨hull_right _ _,hull_left _ _⟩)
    ((hull_below _ _ _).mpr ⟨hull_right _ _,hull_left _ _⟩)
theorem hull_assoc (a b c : OptionalBox) : hull (hull a b) c = hull a (hull b c) := by
  apply below_antisymm
  · apply (hull_below _ _ _).mpr
    exact ⟨(hull_below _ _ _).mpr ⟨hull_left _ _,below_trans (hull_left b c) (hull_right _ _)⟩,
      below_trans (hull_right b c) (hull_right _ _)⟩
  · apply (hull_below _ _ _).mpr
    exact ⟨below_trans (hull_left a b) (hull_left _ _),
      (hull_below _ _ _).mpr ⟨below_trans (hull_right a b) (hull_left _ _),hull_right _ _⟩⟩
theorem hull_idem (a : OptionalBox) : hull a a = a :=
  below_antisymm ((hull_below _ _ _).mpr ⟨below_refl _,below_refl _⟩) (hull_left _ _)
@[simp] theorem hull_empty_left (a : OptionalBox) : hull empty a = a := rfl
@[simp] theorem hull_empty_right (a : OptionalBox) : hull a empty = a := by cases a <;> rfl

def unionList : List OptionalBox → OptionalBox
  | [] => empty
  | b :: bs => hull b (unionList bs)

theorem unionList_below (bs : List OptionalBox) (b : OptionalBox) :
    Below (unionList bs) b ↔ ∀ a, a ∈ bs → Below a b := by
  induction bs with
  | nil => simp [unionList,empty,Below]
  | cons a bs ih => simp [unionList,hull_below,ih]

theorem unionList_enumeration (as bs : List OptionalBox) (h : ∀ a, a ∈ as ↔ a ∈ bs) :
    unionList as = unionList bs := by
  apply below_antisymm
  · apply (unionList_below _ _).mpr
    intro a ha
    exact (unionList_below bs _).mp (below_refl _) a ((h a).mp ha)
  · apply (unionList_below _ _).mpr
    intro a ha
    exact (unionList_below as _).mp (below_refl _) a ((h a).mpr ha)

def ofCells (cs : List Cell) : OptionalBox := unionList (cs.map point)

def Bounds (support : Cell → Prop) (b : OptionalBox) : Prop := ∀ c, support c → Contains b c
/-- A box contains the support and is below every box containing it. -/
def Exact (support : Cell → Prop) (b : OptionalBox) : Prop :=
  Bounds support b ∧ ∀ d, Bounds support d → Below b d

theorem exact_unique {support : Cell → Prop} {a b : OptionalBox}
    (ha : Exact support a) (hb : Exact support b) : a = b := below_antisymm (ha.2 _ hb.1) (hb.2 _ ha.1)

theorem ofCells_exact (cs : List Cell) : Exact (fun c => c ∈ cs) (ofCells cs) := by
  have spec (b) : Below (ofCells cs) b ↔ Bounds (fun c => c ∈ cs) b := by
    simp only [ofCells,unionList_below,List.mem_map,Bounds]
    constructor
    · intro h c hc; exact (point_below c b).mp (h _ ⟨c,hc,rfl⟩)
    · intro h a ha; obtain ⟨c,hc,rfl⟩ := ha; exact (point_below c b).mpr (h c hc)
  exact ⟨(spec _).mp (below_refl _),fun d hd => (spec d).mpr hd⟩

/-- An exact finite enumeration, allowing repetitions and any order. -/
def FiniteSupport (support : Cell → Prop) : Prop := ∃ cs : List Cell, ∀ c, support c ↔ c ∈ cs

noncomputable def supportBox (support : Cell → Prop) (finite : FiniteSupport support) : OptionalBox :=
  ofCells (Classical.choose finite)

theorem supportBox_exact (support : Cell → Prop) (finite : FiniteSupport support) :
    Exact support (supportBox support finite) := by
  have h := ofCells_exact (Classical.choose finite)
  exact ⟨fun c hc => h.1 c ((Classical.choose_spec finite c).mp hc),
    fun d hd => h.2 d (fun c hc => hd c ((Classical.choose_spec finite c).mpr hc))⟩

theorem supportBox_eq {P Q : Cell → Prop} (p : FiniteSupport P) (q : FiniteSupport Q)
    (h : ∀ c, P c ↔ Q c) : supportBox P p = supportBox Q q := by
  have he : P = Q := funext (fun c => propext (h c))
  subst Q; rfl

theorem exact_empty : Exact (fun _ => False) empty := ⟨fun _ h => h.elim,fun _ _ => trivial⟩
theorem exact_hull {P Q : Cell → Prop} {a b : OptionalBox} (ha : Exact P a) (hb : Exact Q b) :
    Exact (fun c => P c ∨ Q c) (hull a b) := by
  refine ⟨?_,fun d hd => (hull_below _ _ _).mpr ⟨ha.2 _ (fun c h => hd c (Or.inl h)),
    hb.2 _ (fun c h => hd c (Or.inr h))⟩⟩
  intro c hc
  rcases hc with h | h
  · exact (below_iff_contains _ _).mp (hull_left _ _) c (ha.1 c h)
  · exact (below_iff_contains _ _).mp (hull_right _ _) c (hb.1 c h)

/-- Every finite family of exact boxes gives the exact box of the union of supports. -/
theorem exact_family {A : Type u} (xs : List A) (P : A → Cell → Prop) (box : A → OptionalBox)
    (h : ∀ a, a ∈ xs → Exact (P a) (box a)) :
    Exact (fun c => ∃ a, a ∈ xs ∧ P a c) (unionList (xs.map box)) := by
  induction xs with
  | nil => simpa [unionList] using exact_empty
  | cons a xs ih =>
    have he : (fun c => ∃ b, b ∈ a::xs ∧ P b c) =
        (fun c => P a c ∨ ∃ b, b ∈ xs ∧ P b c) := by
      funext c; apply propext; simp
    rw [he]
    exact exact_hull (h a (by simp)) (ih (fun b hb => h b (by simp [hb])))

def extrema (b : OptionalBox) : Option (Int × Int × Int × Int) :=
  b.map (fun b => (b.xmin,b.xmax,b.ymin,b.ymax))
end BoundingBox
end TurmiteLean
