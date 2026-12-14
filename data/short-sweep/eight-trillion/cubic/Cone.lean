import Pulse
/-!
A pane is parameterised by two arbitrary natural numbers. A line is a
nonnegative affine expression in them. During a repeated packet, a
further bias of three per completed lap is added at the twelve cells of
the small perimeter.
-/
namespace Cubic
open StripMotion StripGeometry

structure Line where
  c : Nat
  u : Nat
  v : Nat
deriving DecidableEq, Repr

namespace Line
def eval (a : Line) (u v : Nat) := a.c+a.u*u+a.v*v
def plus (a b : Line) : Line := ⟨a.c+b.c,a.u+b.u,a.v+b.v⟩
def times (a : Line) (b : Nat) : Line := ⟨a.c*b,a.u*b,a.v*b⟩
def fix (c : Nat) : Line := ⟨c,0,0⟩
def le (a b : Line) : Bool := decide (a.c≤b.c ∧ a.u≤b.u ∧ a.v≤b.v)
def pred (a : Line) : Line := ⟨a.c-1,a.u,a.v⟩

@[simp] theorem plus_eval (a b : Line) (u v) :
    (a.plus b).eval u v=a.eval u v+b.eval u v := by simp [eval,plus];grind
@[simp] theorem times_eval (a : Line) (b u v) :
    (a.times b).eval u v=a.eval u v*b := by simp [eval,times];grind
@[simp] theorem fix_eval (a u v) : (fix a).eval u v=a := by simp [eval,fix]

theorem pred_eval (a : Line) (h : 0<a.c) (u v) :
    a.pred.eval u v+1=a.eval u v := by unfold pred eval;dsimp;omega
theorem lower (a : Line) (u v) : a.c ≤ a.eval u v := by unfold eval;omega
theorem le_eval {a b : Line} (e : a.le b=true) (u v) :
    a.eval u v ≤ b.eval u v := by
  simp only [le,decide_eq_true_eq] at e
  exact Nat.add_le_add (Nat.add_le_add e.1 (Nat.mul_le_mul_right u e.2.1))
    (Nat.mul_le_mul_right v e.2.2)
end Line

/-- This is the exact physical word LLR L…L R in the raw-counter model. -/
def turns (n : Nat) : Table := fun i => decide (i%n=2 ∨ i%n=n-1)

theorem active {n i b d : Nat} (e : i=b+n*d) (hb : b<n) :
    turns n i=decide (b=2 ∨ b=n-1) := by
  simp [turns,e,Nat.mod_eq_of_lt hb]

theorem window {n m a q l lo hi : Nat} {z : Cell} {r : Bool}
    (n4 : 4≤n) (good : below z) (start : m=a+n*q)
    (gap : (lo=0 ∧ hi=2) ∨ (lo=3 ∧ hi=n-1))
    {d : Nat}
    (early : n*d+lo≤a) (late : a+l≤n*d+hi) (last : r=true → n*d+hi≤a+l) :
    Reads (turns n) z m l r := by
  have low : n*d≤a := by omega
  have upper : hi<n := by omega
  have split (j : Nat) : m+j=(a-n*d+j)+n*(q+d) := by rw [Nat.mul_add];omega
  refine ⟨fun _=>good,?_,?_⟩
  · intro i il
    rw [active (split i) (by omega)]
    simp only [decide_eq_false_iff_not]
    omega
  · intro b
    rw [active (split l) (by omega)]
    simp only [decide_eq_true_eq]
    specialize last b
    omega

def safe (n t a l : Line) (δ : Nat) (z : Cell) (r : Bool) : Bool :=
  let d:=a.c/n.c
  let x:=n.times d
  let short:=decide (a.c%n.c≤2)
  let low:=x.plus (Line.fix (if short then 0 else 3))
  let high:=x.plus (if short then Line.fix 2 else n.pred)
  let b:=a.plus l
  (decide (l=Line.fix 0) && !r) ||
  (decide (z.2<10) && low.le a &&
   (b.plus (t.times δ)).le (high.plus (Line.fix δ)) && (!r || high.le b))

theorem safe_sound {n t a l : Line} {δ u v h m q : Nat} {z : Cell} {r : Bool}
    (n4 : 4≤n.c) (ok : safe n t a l δ z r=true)
    (bound : h<t.eval u v) (start : m=(a.eval u v+δ*h)+n.eval u v*q) :
    Reads (turns (n.eval u v)) z m (l.eval u v) r := by
  simp only [safe,Bool.or_eq_true,Bool.and_eq_true,decide_eq_true_eq,Bool.not_eq_true'] at ok
  rcases ok with ⟨a0,r0⟩|⟨⟨⟨here,low⟩,high⟩,last⟩
  · simp [a0,r0,Reads]
  let d:=a.c/n.c
  let hi:=if a.c%n.c≤2 then Line.fix 2 else n.pred
  let lo:=if a.c%n.c≤2 then 0 else 3
  have gn:=n.lower u v
  have g : (lo=0 ∧ hi.eval u v=2) ∨ (lo=3 ∧ hi.eval u v=n.eval u v-1) := by
    unfold lo hi
    split
    · simp
    · have hp:=n.pred_eval (by omega) u v
      omega
  apply window (by omega) here start g (d:=d)
  · have ql:=Line.le_eval low u v
    simp only [Line.plus_eval,Line.fix_eval,Line.times_eval] at ql
    exact Nat.le_trans ql (Nat.le_add_right _ _)
  · have qh:=Line.le_eval high u v
    simp only [Line.plus_eval,Line.fix_eval,Line.times_eval] at qh
    have e:=(Nat.mul_le_mul_left δ bound)
    rw [Nat.mul_succ] at e
    rw [Nat.mul_comm _ δ] at qh
    unfold d hi
    omega
  · intro b
    rcases last with z | h
    · simp [b] at z
    have ql:=Line.le_eval h u v
    simp only [Line.plus_eval,Line.times_eval] at ql
    unfold d hi
    omega

end Cubic
#print axioms Cubic.safe_sound
