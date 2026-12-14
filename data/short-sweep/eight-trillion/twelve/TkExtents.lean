import TkSegments
/-!
After the first visit to row 44 there are eight extent changes per
block. Each change is a one-site extension, in the order east, south,
west, north, east, south, west, north.
-/
namespace Blank12
open StripGeometry StripMotion Sides

def t0 (j : Nat) := arrival+evenTime j
def t1 (j : Nat) := t0 j+345+16*j
def t2 (j : Nat) := t0 j+686+32*j
def t3 (j : Nat) := t0 j+1043+48*j
def t4 (j : Nat) := t0 j+1394+64*j
def t5 (j : Nat) := t0 j+1751+80*j
def t6 (j : Nat) := t0 j+2124+96*j
def t7 (j : Nat) := t0 j+2473+112*j

structure Changes (j : Nat) : Prop where
  step0 : ∀ i,t0 j≤i → i<t1 j → Exact i (box0.grow j)
  step1 : ∀ i,t1 j≤i → i<t2 j → Exact i (box1.grow j)
  step2 : ∀ i,t2 j≤i → i<t3 j → Exact i (box2.grow j)
  step3 : ∀ i,t3 j≤i → i<t4 j → Exact i (box3.grow j)
  step4 : ∀ i,t4 j≤i → i<t5 j → Exact i (box4.grow j)
  step5 : ∀ i,t5 j≤i → i<t6 j → Exact i (box5.grow j)
  step6 : ∀ i,t6 j≤i → i<t7 j → Exact i (box6.grow j)
  step7 : ∀ i,t7 j≤i → i<t0 (j+1) → Exact i (box7.grow j)

theorem plus_box (j : Nat) : box8.grow j=box0.grow (j+1) := by
  simp [Box.grow,box8,box0]
  all_goals omega

theorem tnext (j : Nat) : t7 j+d7 j=t0 (j+1) := by
  unfold t7 t0 d7 evenTime
  grind

theorem block (h : Input) (j : Nat) (start : Exact (t0 j) (box0.grow j)) :
    Changes j ∧ Exact (t0 (j+1)) (box0.grow (j+1)) := by
  obtain ⟨a,b,h0⟩:=go0.advance (h.aligned j) start
    (show t0 j+d0 j=t1 j by unfold d0 t1;omega) (edge0 j)
  obtain ⟨a,b,h1⟩:=go1.advance a b (show t1 j+d1 j=t2 j by unfold d1 t1 t2;omega) (edge1 j)
  obtain ⟨a,b,h2⟩:=go2.advance a b (show t2 j+d2 j=t3 j by unfold d2 t2 t3;omega) (edge2 j)
  obtain ⟨a,b,h3⟩:=go3.advance a b (show t3 j+d3 j=t4 j by unfold d3 t3 t4;omega) (edge3 j)
  obtain ⟨a,b,h4⟩:=go4.advance a b (show t4 j+d4 j=t5 j by unfold d4 t4 t5;omega) (edge4 j)
  obtain ⟨a,b,h5⟩:=go5.advance a b (show t5 j+d5 j=t6 j by unfold d5 t5 t6;omega) (edge5 j)
  obtain ⟨a,b,h6⟩:=go6.advance a b (show t6 j+d6 j=t7 j by unfold d6 t6 t7;omega) (edge6 j)
  obtain ⟨_,b,h7⟩:=go7.advance a b (tnext j) (edge7 j)
  rw [plus_box] at b
  exact ⟨⟨h0,h1,h2,h3,h4,h5,h6,h7⟩,b⟩

theorem Input.boxLaw (h : Input) (j : Nat) : Changes j := by
  have e : Exact (t0 j) (box0.grow j) := by
    induction j with
    | zero => exact initialBox h
    | succ j ih => exact (block h j ih).2
  exact (block h j e).1

def Box.width (b : Box) := b.east-b.west+1
def Box.height (b : Box) := b.north-b.south+1

def skew (t : Nat) := ∀ b,Exact t b →
    b.width=b.height+1 ∨ b.width=b.height+2

theorem Input.almostSquare (h : Input) (t : Nat) (lo : arrival≤t) : skew t := by
  obtain ⟨j,a,b⟩:=witness.index 0 0 (t-arrival)
  rw [elapsed] at a b
  have low : t0 j≤t := by unfold t0;omega
  have high : t<t0 (j+1) := by unfold t0;omega
  have c:=h.boxLaw j
  intro z hz
  by_cases e1:t<t1 j
  · rw [hz.unique (c.step0 t low e1)]
    simp [Box.width,Box.height,Box.grow,box0] <;> omega
  by_cases e2:t<t2 j
  · rw [hz.unique (c.step1 t (by omega) e2)]
    simp [Box.width,Box.height,Box.grow,box1] <;> omega
  by_cases e3:t<t3 j
  · rw [hz.unique (c.step2 t (by omega) e3)]
    simp [Box.width,Box.height,Box.grow,box2] <;> omega
  by_cases e4:t<t4 j
  · rw [hz.unique (c.step3 t (by omega) e4)]
    simp [Box.width,Box.height,Box.grow,box3] <;> omega
  by_cases e5:t<t5 j
  · rw [hz.unique (c.step4 t (by omega) e5)]
    simp [Box.width,Box.height,Box.grow,box4] <;> omega
  by_cases e6:t<t6 j
  · rw [hz.unique (c.step5 t (by omega) e6)]
    simp [Box.width,Box.height,Box.grow,box5] <;> omega
  by_cases e7:t<t7 j
  · rw [hz.unique (c.step6 t (by omega) e7)]
    simp [Box.width,Box.height,Box.grow,box6] <;> omega
  rw [hz.unique (c.step7 t (by omega) high)]
  simp [Box.width,Box.height,Box.grow,box7] <;> omega

end Blank12
#print axioms Blank12.Input.boxLaw
#print axioms Blank12.Input.almostSquare
