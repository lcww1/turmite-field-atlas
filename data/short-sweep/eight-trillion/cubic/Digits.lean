import Cone
/-!
Three parallel base-65536 integers hold the coefficients of the
affine labels. Every write requires a local no-carry check.
The addresses are physical cells in the previously verified east panel.
-/
namespace Cubic
open StripGeometry StripMotion
abbrev panel := East.frame

def digit (code i : Nat) := (code / 65536^i)%65536

theorem digit_raise (code i j t : Nat) (h : digit code i + t < 65536) :
    digit (code+65536^i*t) j=if j=i then digit code i+t else digit code j := by
  unfold digit at *
  induction i generalizing j code with
  | zero =>
    cases j with
    | zero => simp at *; omega
    | succ j =>
      simp only [Nat.pow_zero, Nat.one_mul, Nat.pow_succ',←Nat.div_div_eq_div_mul,
        Nat.succ_ne_zero,ite_false] at *
      rw [show (code+t)/65536=code/65536 by simp at h;omega]
  | succ i ih =>
    rw [Nat.pow_succ',←Nat.div_div_eq_div_mul] at h
    cases j with
    | zero => simp [Nat.pow_succ', Nat.mul_assoc]
    | succ j =>
      simp only [Nat.pow_succ',←Nat.div_div_eq_div_mul,Nat.succ.injEq]
      rw [Nat.mul_assoc,Nat.add_mul_div_left _ _ (by omega),ih _ _ h]

def peek (code : Nat) (z : Cell) : Nat :=
  if panel.Inside z then digit code (panel.slot z) else 0

theorem peek_raise (code : Nat) {z : Cell} {v : Nat} (inside : panel.Inside z)
    (bound : peek code z + v < 65536) (y : Cell) :
    peek (code + 65536^(panel.slot z)*v) y=
      peek code y + if y=z then v else 0 := by
  simp only [peek,inside,ite_true] at bound
  by_cases h : panel.Inside y
  · have iff : panel.slot y=panel.slot z ↔ y=z :=
      ⟨panel.separate h inside, fun e => e ▸ rfl⟩
    simp only [peek,h,ite_true,digit_raise _ _ _ _ bound,iff]
    split <;> simp_all
  · have neq : y≠z := by intro k;subst z;exact h inside
    simp [peek,h,neq]

structure Grid where
  c : Nat
  u : Nat
  v : Nat
deriving DecidableEq

namespace Grid
def zero : Grid := ⟨0,0,0⟩
def read (g : Grid) (z : Cell) : Line := ⟨peek g.c z,peek g.u z,peek g.v z⟩
def increase (g : Grid) (z : Cell) (a : Line) : Grid :=
  let b:=65536^panel.slot z
  ⟨g.c+b*a.c,g.u+b*a.u,g.v+b*a.v⟩
def fits (g : Grid) (z : Cell) (a : Line) : Bool :=
  let j:=(g.read z).plus a
  decide (panel.Inside z ∧ j.c<65536 ∧ j.u<65536 ∧ j.v<65536)

@[simp] theorem zero_read (z : Cell) : zero.read z=Line.fix 0 := by
  simp [zero,read,peek,digit,Line.fix]

theorem off (g : Grid) {z : Cell} (outside : ¬panel.Inside z) :
    g.read z=Line.fix 0 := by simp [read,peek,outside,Line.fix]

variable {g : Grid} {z : Cell} {a : Line}

theorem addition (f : g.fits z a=true) (y : Cell) :
    (g.increase z a).read y=if y=z then (g.read z).plus a else g.read y := by
  unfold fits at f
  dsimp only [read,Line.plus] at f
  have f:=of_decide_eq_true f
  simp only [read,increase,peek_raise _ f.1 f.2.1,peek_raise _ f.1 f.2.2.1,
    peek_raise _ f.1 f.2.2.2]
  split <;> simp_all [Line.plus]

theorem rise (f : g.fits z a=true) (y : Cell) (u v : Nat) :
    ((g.increase z a).read y).eval u v=
      (g.read y).eval u v + if y=z then a.eval u v else 0 := by
  rw [addition f];split <;> simp_all

theorem stay (f : g.fits z a=true) {y : Cell} (h : y≠z) :
    (g.increase z a).read y=g.read y := by simp [addition f,h]

end Grid

def core (z : Cell) : Bool := decide (-1≤z.1 ∧ z.1≤0 ∧ -1≤z.2 ∧ z.2≤0)
def ring (z : Cell) : Nat :=
  if decide (-2≤z.1 ∧ z.1≤1 ∧ -2≤z.2 ∧ z.2≤1) && !core z then 3 else 0

def outside (z : Cell) : Prop := East.layout.Exterior 0 z
instance (z : Cell) : Decidable (outside z) := by
  unfold outside Plan.Exterior
  infer_instance

/-- The true departure count equals the stored representative plus a
nonnegative multiple of n. The equality is exact when the representative
vanishes and at every point outside the central rectangle. -/
def Label (z : Cell) (n m a : Nat) : Prop :=
  ∃ d : Nat, m=a+n*d ∧ (outside z ∨ a=0 → d=0)

theorem Label.keep {z : Cell} {n m a : Nat} (h : Label z n m a) (j : Nat) :
    Label z n (m+j) (a+j) := by
  obtain ⟨d,e,k⟩:=h
  exact ⟨d,by omega,fun q=>k (q.imp_right (by omega))⟩

theorem Label.trans {z : Cell} {n m a b : Nat} (h : Label z n m a) (k : Label z n a b) :
    Label z n m b := by
  obtain ⟨d,e,i⟩:=h
  obtain ⟨q,f,j⟩:=k
  refine ⟨d+q,by rw [Nat.mul_add];omega,?_⟩
  intro y
  specialize j y
  simp only [j,Nat.mul_zero,Nat.add_zero] at f
  rw [i (f.symm ▸ y),j]

def Matches (n u v h : Nat) (g : Grid) (a : Board Nat) : Prop :=
  ∀ z, Label z n (a z) ((g.read z).eval u v+ring z*h)

theorem Matches.push {n u v h : Nat} {g : Grid} {a : Board Nat} {z : Cell} {l : Line}
    (match0 : Matches n u v h g a) (f : g.fits z l=true) :
    Matches n u v h (g.increase z l) (charge a z (l.eval u v)) := by
  intro y
  unfold charge
  rw [Grid.rise f]
  rw [Nat.add_right_comm]
  exact (match0 y).keep _

theorem Matches.blank (n u v) : Matches n u v 0 Grid.zero blank.tape := by
  intro z
  exact ⟨0,by simp [Cubic.blank],fun _=>rfl⟩
end Cubic
#print axioms Cubic.Matches.push
