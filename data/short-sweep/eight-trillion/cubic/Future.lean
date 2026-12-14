import Entrance
/-!
Transfer at every integer time. The packed terminal label of a whole
block is at most seven at every lifted departure cell. Counts only grow,
so every read during that block is at most six. Consequently the future
rules never see a second right index.
-/
namespace Cubic
open StripMotion StripGeometry

abbrev walk (n : Nat) := run (raw (turns n))
def word (n : Nat) (h : 10≤n) := phase n 2 (by omega)
def physical (n : Nat) (h : 10≤n) (t : Nat) := run (word n h).physical blank t
def actual (n t : Nat) := walk n blank t

theorem compatible (n : Nat) (h : 10≤n) : East.Compatible (word n h) := by
  intro i hi
  change i≤6 at hi
  change decide (i%n=2 ∨ i%n=n+2-3)=decide (i=2)
  rw [Nat.mod_eq_of_lt (show i<n by omega)]
  simp only [show i≠n+2-3 by omega,or_false]

theorem cyclic (n : Nat) (h : 10≤n) : (word n h).cyclic=turns n := by
  funext i
  change decide (i%n=2 ∨ i%n=n+2-3)=decide (i%n=2 ∨ i%n=n-1)
  rw [show n+2-3=n-1 by omega]

theorem heads (n : Nat) (h : 10≤n) (t : Nat) :
    (physical n h t).head=(actual n t).head := by
  have zero : (word n h).project blank=blank := by
    simp [Word.project,blank]
  unfold actual walk physical
  rw [←cyclic n h,←zero,←Word.run_project]
  conv => rhs; rw [zero]
  rfl

theorem later (v : Table) (a : State Nat) (z : Cell) (i : Nat) :
    a.tape z≤(run (raw v) a i).tape z := by
  induction i generalizing a with
  | zero => exact Nat.le_refl _
  | succ i ih =>
    apply Nat.le_trans _ (ih (step (raw v) a))
    simp [step,write,raw]
    split <;> simp_all

theorem grows (v : Table) (a : State Nat) (i j : Nat) (h : i<j) :
    let z:=(run (raw v) a i).head.loc
    (run (raw v) a i).tape z < (run (raw v) a j).tape z := by
  have eq : j=i+(j-i) := by omega
  dsimp only
  conv => rhs; rw [eq,run_add]
  rw [show j-i=(j-i-1)+1 by omega,run]
  apply Nat.lt_of_lt_of_le _ (later _ _ _ _)
  simp [step,write,raw]

theorem guarded {w : Word} {a : State Nat} (h : Reached a)
    (ok : East.Compatible w) (t : Nat) :
    let b:=run (raw w.cyclic) a t
    outside b.head.loc ∧ b.tape b.head.loc≤6 := by
  let f:=East.witness ok
  obtain ⟨i,lo,hi⟩:=f.index 0 0 t
  have here:=f.iterate 0 0 a (h.ready ok) i
  have ⟨align,inside⟩:=f.checked.transport f.outside here.1
  have high:=hi
  rw [Certificate.clock] at high
  obtain ⟨z,hz,y⟩:=inside (t-f.clock 0 0 i) (by omega)
  rw [←run_add,Nat.add_sub_of_le lo] at y
  have g:=align.2 _ hz _ y
  rw [←run_add] at g
  have d:=grows w.cyclic a _ _ hi
  have endLow : f.exit.tape z<8 := by
    change panel.decode East.s17.code z < 8
    unfold Panel.decode Panel.digit
    split
    · exact Nat.mod_lt _ (by decide)
    · decide
  have ext:=(East.layout.outward2 (m:=0) (by omega) y).mp (f.outside z hz)
  have space:=span_ge East.layout.pos (0+i)
  refine ⟨?_,?_⟩
  · unfold Plan.Beyond at ext
    unfold outside Plan.Exterior
    omega
  · dsimp only at d
    rw [Certificate.clock,g] at d
    omega

theorem directed {n : Nat} (hn : 10≤n) {a : State Nat} (h : Reached a) (t : Nat) :
    outside (walk n a t).head.loc ∧
    (walk n a t).tape (walk n a t).head.loc≤6 := by
  have g:=guarded h (compatible n hn) t
  rw [cyclic] at g
  exact g

def agree (a b : State Nat) : Prop :=
  a.head=b.head ∧ ∀ z,outside z→a.tape z=b.tape z

theorem future {n m : Nat} (hn : 10≤n) (hm : 10≤m)
    {a b : State Nat} (h : Reached a) (q : Reached b) (t : Nat) :
    agree (walk n a t) (walk m b t) := by
  induction t with
  | zero =>
    exact ⟨h.head.trans q.head.symm,fun z hz=>(h.outside_eq z hz).trans (q.outside_eq z hz).symm⟩
  | succ t ih =>
    obtain ⟨head,tape⟩:=ih
    have ⟨here,small⟩:=directed hn h t
    have eq:=tape _ here
    have index:= (congrArg Pose.loc head)
    have bits : turns n ((walk n a t).tape (walk n a t).head.loc)=
        turns m ((walk m b t).tape (walk m b t).head.loc) := by
      rw [←index,←eq]
      unfold turns
      rw [Nat.mod_eq_of_lt (by omega),Nat.mod_eq_of_lt (by omega)]
      simp only [show (walk n a t).tape (walk n a t).head.loc≠n-1 by omega,
        show (walk n a t).tape (walk n a t).head.loc≠m-1 by omega]
    change agree (run _ _ (t+1)) (run _ _ (t+1))
    rw [run_add,run_add]
    change agree (step (raw (turns n)) (walk n a t)) (step (raw (turns m)) (walk m b t))
    rw [head] at bits eq
    constructor
    · simp only [step,raw,bits,head]
    · intro z hz
      simp only [step,raw,write,eq,head,tape z hz]

end Cubic
#print axioms Cubic.future
