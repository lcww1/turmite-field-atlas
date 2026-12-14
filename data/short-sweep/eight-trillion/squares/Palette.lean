import Infinite
/-! Quarter-turn semantics and reduction of the raw departure counter
to the physical word's own colour modulus. -/
namespace StripMotion
open StripGeometry

def turn (r : Bool) (d : Cell) : Cell := if r then (d.2,-d.1) else (-d.2,d.1)

abbrev Table := Nat → Bool

def raw (v : Table) : Rule Nat := fun n d => (n+1,turn (v n) d)

/-- A nonempty word. The total function bit is consulted only inside
the finite set of colours. True means right. -/
structure Word where
  length : Nat
  pos : 0<length
  bit : Nat → Bool

namespace Word
variable (w : Word)
def cyclic (n : Nat) := w.bit (n%w.length)
def physical : Rule Nat := fun n d => ((n+1)%w.length,turn (w.bit n) d)

def project (s : State Nat) : State Nat := ⟨s.head,fun z=>s.tape z%w.length⟩

theorem next (s : State Nat) :
    w.project (step (raw w.cyclic) s)=step w.physical (w.project s) := by
  unfold project step
  dsimp [physical,raw,cyclic]
  congr 1
  funext z
  unfold write
  split
  · rw [Nat.mod_add_mod]
  · rfl

theorem run_project (s : State Nat) (t : Nat) :
    w.project (run (raw w.cyclic) s t)=run w.physical (w.project s) t := by
  induction t generalizing s with
  | zero => rfl
  | succ t ih => rw [run,run,ih,next]

open Certificate.Opposite

theorem transport_family {p : Plan} (f : Certificate p (raw w.cyclic)) (zero : f.blank=0)
    (o : f.Opposite) :
    ∃ seeds : Nat → State Nat,
      (∀ i,FiniteSeed 0 (seeds i).tape) ∧
      (∀ i z,(seeds i).tape z < w.length) ∧
      (∀ i,(seeds i).head.dir=f.entrance.head.dir) ∧
      ∀ i j,i<j → ¬ Similar (fun t => (run w.physical (seeds i) t).head.loc)
                           (fun t => (run w.physical (seeds j) t).head.loc) := by
  refine ⟨fun i => w.project (f.seed (i*o.spacing) 0),?_,?_,?_,?_⟩
  · intro i
    let a:=i*o.spacing
    refine ⟨p.left-f.margin-span p.step a, p.right+f.margin+span p.step a,
      p.low-f.margin-span p.step 0,p.high+f.margin+span p.step 0,?_⟩
    intro z hz
    change (f.seed a 0).tape z % w.length=0
    rw [(f.prepared a 0).2 z hz,zero,Nat.zero_mod]
  · intro i z
    exact Nat.mod_lt _ w.pos
  · intro i
    rfl
  · intro i j h
    simp only [←run_project]
    exact o.far h
end Word
end StripMotion
#print axioms StripMotion.Word.transport_family
