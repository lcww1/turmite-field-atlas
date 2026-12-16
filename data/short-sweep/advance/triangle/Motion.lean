import StretchGeometry
/-!
Finite moves in physical coordinates. Each label is updated on departure only.
An unrestricted trace is run by iterating the deterministic step function.
The visited head at a checkpoint can be counted separately.
-/
namespace StripMotion
open StripGeometry

abbrev Board (σ : Type) := Cell → σ
abbrev Rule (σ : Type) := σ → Cell → σ × Cell

structure Pose where
  loc : Cell
  dir : Cell
deriving DecidableEq,Repr

structure State (σ : Type) where
  head : Pose
  tape : Board σ

def add (z u : Cell) : Cell := (z.1+u.1,z.2+u.2)

def sub (z u : Cell) : Cell := (z.1-u.1,z.2-u.2)

theorem add_cancel {x y z : Cell} : add x z = add y z ↔ x=y := by
  simp [add,Prod.ext_iff]

theorem cancel_add {x y z : Cell} : add z x = add z y ↔ x=y := by
  simp [add,Prod.ext_iff]

def Pose.shift (h : Pose) (z : Cell) : Pose := ⟨add h.loc z,h.dir⟩

variable {σ : Type}
def write (g : Board σ) (x : Cell) (label : σ) : Board σ :=
  fun z => if z=x then label else g z

def step (w : Rule σ) (s : State σ) : State σ :=
  let p:=s.head
  let q:=w (s.tape p.loc) p.dir
  ⟨⟨add p.loc q.2,q.2⟩,write s.tape p.loc q.1⟩

def run (w : Rule σ) (s : State σ) : Nat → State σ
  | 0 => s
  | n+1 => run w (step w s) n

theorem run_add (w : Rule σ) (s : State σ) (n m : Nat) :
    run w s (n+m)=run w (run w s n) m := by
  induction n generalizing s with
  | zero => simp [run]
  | succ n ih =>
    rw [Nat.succ_add,run,run,ih]

/-- Every departure in a finite run satisfies A. -/
def Within (w : Rule σ) (A : Cell → Prop) (s : State σ) (n : Nat) : Prop :=
  ∀ i, i<n → A (run w s i).head.loc

variable {w : Rule σ} {s : State σ} {n : Nat} {A : Cell → Prop}

theorem Within.tail (h : Within w A s (n+1)) : Within w A (step w s) n := by
  intro i hi
  exact h (i+1) (by omega)

theorem Within.weaken {B : Cell → Prop} (h : Within w A s n) (f : ∀ z, A z → B z) :
    Within w B s n := by
  intro i hi
  exact f _ (h i hi)

theorem Within.concat {m : Nat} (h : Within w A s n) (g : Within w A (run w s n) m) :
    Within w A s (n+m) := by
  intro i hi
  by_cases v : i<n
  · exact h i v
  have u : i = n+(i-n) := by omega
  rw [u,run_add]
  exact g _ (by omega)

theorem Within.unchanged (h : Within w A s n) {z : Cell} (hz : ¬A z) :
    (run w s n).tape z=s.tape z := by
  induction n generalizing s with
  | zero => rfl
  | succ n ih =>
    have g : z≠s.head.loc := by
      intro e
      exact hz (e.symm ▸ (show A s.head.loc from h 0 (by omega)))
    rw [run,ih h.tail]
    simp [step,write,g]

def Same (A : Cell → Prop) (v : Cell) (s t : State σ) : Prop :=
  t.head=s.head.shift v ∧ ∀ z, A z → t.tape (add z v)=s.tape z

theorem Same.next {t : State σ} {v : Cell} (h : Same A v s t) (ha : A s.head.loc) :
    Same A v (step w s) (step w t) := by
  have agree := h.2 s.head.loc ha
  have k : t.head.loc=add s.head.loc v := congrArg Pose.loc h.1
  have j : t.head.dir=s.head.dir := by rw [h.1]; rfl
  constructor
  · simp only [step,k,j,agree,Pose.shift]
    congr 1
    apply Prod.ext <;> simp [add] <;> omega
  · intro z hz
    simp only [step,k,j,agree,write,add_cancel,h.2 z hz]

theorem Same.move {t : State σ} {v : Cell} (h : Same A v s t) (q : Within w A s n) :
    Same A v (run w s n) (run w t n) := by
  induction n generalizing s t with
  | zero => exact h
  | succ n ih =>
    exact ih (h.next (q 0 (by omega))) q.tail

theorem Same.passage {t : State σ} {v : Cell} (h : Same A v s t) (q : Within w A s n) :
    Within w (fun y => ∃ z, A z ∧ y=add z v) t n := by
  intro i hi
  have fine : Within w A s i := fun j hj => q _ (by omega)
  exact ⟨_,q i hi,congrArg Pose.loc (h.move fine).1⟩

end StripMotion
