import StripGeometry
/-! Independent stretches on the two axes. The uniform advance of a physical
block still uses one step in both coordinates. -/
namespace StripGeometry

theorem span_pos {s : Int} (hs : 0 < s) (i : Nat) : 0 ≤ span s i := by
  exact Int.mul_nonneg (by omega) (by omega)

theorem span_le {s : Int} (hs : 0 < s) {i n : Nat} (hi : i ≤ n) : span s i ≤ span s n := by
  exact Int.mul_le_mul_of_nonneg_right (by omega) (by omega)

theorem span_lt {s : Int} (hs : 0 < s) {i n : Nat} (hi : i < n) : span s i < span s n := by
  exact Int.mul_lt_mul_of_pos_right (by omega) hs

theorem span_inj {s : Int} (hs : 0 < s) {i n : Nat} (h : span s i = span s n) : i = n := by
  by_cases u : i<n
  · have := span_lt hs u; omega
  by_cases v : n<i
  · have := span_lt hs v; omega
  omega

theorem axis_injective {s c x y z : Int} {n : Nat} (hs : 0<s)
    (hx : Axis s c n x z) (hy : Axis s c n y z) : x=y := by
  induction n generalizing x y with
  | zero =>
    rw [axis_zero] at hx hy
    omega
  | succ k ih =>
    obtain ⟨x',a,b⟩ := (axis_comp hs).mp hx
    obtain ⟨y',d,e⟩ := (axis_comp hs).mp hy
    have eq := ih b e
    rw [inverse_one hs,eq] at a
    rw [inverse_one hs] at d
    exact a.trans d.symm

theorem axis_out {s c x y l r : Int} {n : Nat} (hs : 0<s) (hl : l≤c) (hr : c+2*s≤r+1)
    (h : Axis s c n x y) :
    (x<l ↔ y<l-span s n) ∧ (r<x ↔ r+span s n<y) := by
  have sp := span_pos hs n
  rcases h with h|h|⟨a,b,i,m,e⟩
  · omega
  · omega
  · have u := span_pos hs i
    have v := span_le hs m
    omega

namespace Plan
variable (p : Plan)
def Stretch (a b : Nat) (x y : Cell) : Prop :=
  Axis p.step (p.across x.2) a x.1 y.1 ∧ Axis p.step (p.along x.1) b x.2 y.2

def Beyond (a b : Nat) (m : Int) (q : Cell) : Prop :=
  q.1<p.left-m-span p.step a ∨ p.right+m+span p.step a<q.1 ∨
  q.2<p.low-m-span p.step b ∨ p.high+m+span p.step b<q.2

variable {a b : Nat} {x y z : Cell}
theorem stretch_zero : p.Stretch 0 0 x y ↔ y=x := by
  unfold Stretch
  rw [axis_zero,axis_zero]
  exact Prod.ext_iff.symm

theorem beyond_zero {m : Int} : p.Beyond 0 0 m x ↔ p.Exterior m x := by
  simp [Beyond,Exterior]

theorem outward2 {m : Int} (hm : 0≤m) (h : p.Stretch a b x y) :
    p.Exterior m x ↔ p.Beyond a b m y := by
  have A := p.across_inner x.2
  have B := p.along_inner x.1
  have leftRight := axis_out (l:=p.left-m) (r:=p.right+m) p.pos (by omega) (by omega) h.1
  have lowHigh := axis_out (l:=p.low-m) (r:=p.high+m) p.pos (by omega) (by omega) h.2
  unfold Exterior Beyond
  rw [leftRight.1,leftRight.2,lowHigh.1,lowHigh.2]

theorem injective2 (out : p.Exterior 0 x)
    (hx : p.Stretch a b x z) (hy : p.Stretch a b y z) : x=y := by
  have A := p.across_inner x.2
  have B := p.along_inner x.1
  have C := p.across_inner y.2
  have D := p.along_inner y.1
  have ax := axis_out p.pos A.1 A.2 hx.1
  have ay := axis_out p.pos B.1 B.2 hx.2
  have bx := axis_out p.pos C.1 C.2 hy.1
  have by' := axis_out p.pos D.1 D.2 hy.2
  obtain ⟨hx1,hx2⟩ := hx
  obtain ⟨hy1,hy2⟩ := hy
  unfold Exterior at out
  rcases out with w|e|s|n
  · rw [p.west x.1 y.1 (by omega) (by omega)] at hx2
    rw [axis_before (by omega) p.pos] at hx1 hy1
    exact Prod.ext (by omega) (axis_injective p.pos hx2 hy2)
  · rw [p.east x.1 y.1 (by omega) (by omega)] at hx2
    rw [axis_after (by omega) p.pos] at hx1 hy1
    exact Prod.ext (by omega) (axis_injective p.pos hx2 hy2)
  · rw [p.south x.2 y.2 (by omega) (by omega)] at hx1
    rw [axis_before (by omega) p.pos] at hx2 hy2
    exact Prod.ext (axis_injective p.pos hx1 hy1) (by omega)
  · rw [p.north x.2 y.2 (by omega) (by omega)] at hx1
    rw [axis_after (by omega) p.pos] at hx2 hy2
    exact Prod.ext (axis_injective p.pos hx1 hy1) (by omega)

theorem stable2 (out : p.Exterior 0 x) (h : p.Expand 1 x y) :
    p.Stretch a b y z ↔
    Axis p.step (p.across x.2) a y.1 z.1 ∧ Axis p.step (p.along x.1) b y.2 z.2 := by
  obtain ⟨hx,hy⟩ := h
  rw [axis_one p.pos] at hx hy
  have ax := p.across_inner x.2
  have bx := p.across_inner y.2
  have ay := p.along_inner x.1
  have by' := p.along_inner y.1
  have hp := p.pos
  unfold Stretch
  rcases out with w|e|d|u
  · rw [p.west y.1 x.1 (by omega) (by omega)]
    rw [axis_before (c:=p.across y.2) (by omega) hp,axis_before (c:=p.across x.2) (by omega) hp]
  · rw [p.east y.1 x.1 (by omega) (by omega)]
    rw [axis_after (c:=p.across y.2) (by omega) hp,axis_after (c:=p.across x.2) (by omega) hp]
  · rw [p.south y.2 x.2 (by omega) (by omega)]
    rw [axis_before (c:=p.along y.1) (by omega) hp,axis_before (c:=p.along x.1) (by omega) hp]
  · rw [p.north y.2 x.2 (by omega) (by omega)]
    rw [axis_after (c:=p.along y.1) (by omega) hp,axis_after (c:=p.along x.1) (by omega) hp]

theorem compose2 (out : p.Exterior 0 x) :
    p.Stretch (a+1) (b+1) x z ↔ ∃ y, p.Expand 1 x y ∧ p.Stretch a b y z := by
  unfold Stretch
  rw [axis_comp p.pos,axis_comp p.pos]
  constructor
  · rintro ⟨⟨i,hx,kx⟩,⟨j,hy,ky⟩⟩
    have h : p.Expand 1 x (i,j) := ⟨hx,hy⟩
    exact ⟨(i,j),h,(p.stable2 out h).mpr ⟨kx,ky⟩⟩
  · rintro ⟨y,h,k⟩
    obtain ⟨i,j⟩ := (p.stable2 out h).mp k
    exact ⟨⟨y.1,h.1,i⟩,⟨y.2,h.2,j⟩⟩

theorem beyond_step {m : Int} (h : p.Beyond (a+1) (b+1) m x) :
    p.Beyond a b m x := by
  unfold Beyond at *
  rw [span_next,span_next] at h
  have hp:=p.pos
  omega

end Plan

def sixteen : Plan where
  step := 2
  pos := by decide
  left := -28
  right := 27
  low := -27
  high := 28
  across := fun y => if y>22 then -1 else -6
  along := fun x => if x>2 then -1 else 19
  across_inner := by intro y; split <;> decide
  along_inner := by intro x; split <;> decide
  north := by intros; split <;> split <;> omega
  south := by intros; split <;> split <;> omega
  east := by intros; split <;> split <;> omega
  west := by intros; split <;> split <;> omega

end StripGeometry
#print axioms StripGeometry.Plan.compose2
#print axioms StripGeometry.Plan.injective2
