import Schedule
/-!
At the joins the same integer parameters may have new coordinates.
The transfer is exact on the exterior. At interior points where a
positive multiple of n is discarded the retained representative must
still be strictly positive.
-/
namespace Cubic
open StripGeometry StripMotion

def X : Line := ⟨0,1,0⟩
def Y : Line := ⟨0,0,1⟩
def Z : Line := Line.fix 0
def X' : Line := ⟨1,1,0⟩
def Y' : Line := ⟨1,0,1⟩

def subIn (a l r : Line) : Line :=
  ((Line.fix a.c).plus (l.times a.u)).plus (r.times a.v)

@[simp] theorem subIn_eval (a l r : Line) (u v : Nat) :
    (subIn a l r).eval u v=a.eval (l.eval u v) (r.eval u v) := by
  simp [Line.eval,subIn,Line.plus,Line.times,Line.fix]
  grind

def allow (n a b : Line) (z : Cell) :=
  decide (a=b) || (decide (0<b.c) && decide (¬outside z) &&
    decide (a=b.plus (n.times ((a.c-b.c)/n.c))))

def test (n : Line) (s : Scene) (l r : Line) (t : Scene) (i j : Line) : Bool :=
  decide (s.pose=t.pose) &&
    panel.cells.all fun z=>allow n (subIn (s.grid.read z) l r) (subIn (t.grid.read z) i j) z

theorem allow_sound {n a b : Line} {z : Cell} (ok : allow n a b z=true) (u v : Nat) :
    Label z (n.eval u v) (a.eval u v) (b.eval u v) := by
  simp only [allow,Bool.or_eq_true,Bool.and_eq_true,decide_eq_true_eq] at ok
  rcases ok with e|⟨⟨b0,inside⟩,e⟩
  · exact ⟨0,by simp [e],fun _=>rfl⟩
  let d:=(a.c-b.c)/n.c
  have hv:=congrArg (fun l : Line=>l.eval u v) e
  have h:=b.lower u v
  exact ⟨d,by simpa only [Line.plus_eval,Line.times_eval] using hv,
    fun f=>by rcases f with f|f;exact False.elim (inside f);omega⟩

theorem transfer {n l r i j : Line} {s t : Scene} {a : State Nat}
    (ok : test n s l r t i j=true) (u v : Nat)
    (e : s.has (n.eval u v) (l.eval u v) (r.eval u v) 0 a) :
    t.has (n.eval u v) (i.eval u v) (j.eval u v) 0 a := by
  simp only [test,Bool.and_eq_true,decide_eq_true_eq,List.all_eq_true] at ok
  refine ⟨e.1.trans ok.1,?_⟩
  intro z
  apply (e.2 z).trans
  by_cases h : panel.Inside z
  · have hh:=allow_sound (ok.2 z (panel.covers h)) u v
    simpa only [subIn_eval,Nat.mul_zero,Nat.add_zero] using hh
  · simp only [Grid.off _ h,Line.fix_eval,Nat.mul_zero,Nat.add_zero]
    exact ⟨0,by omega,fun _=>rfl⟩

end Cubic
#print axioms Cubic.transfer
