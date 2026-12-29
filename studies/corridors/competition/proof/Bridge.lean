import Constraints
/- Preparation, first protected return, launch and exact finite supply. -/
namespace Launch
open Diagonal
set_option maxRecDepth 6000
set_option maxHeartbeats 6000000

def check (q : Pose) (g : Tape) (p : Pose) : List Cell → Bool
 | [] => decide (p=q)
 | z::zs => decide (p.1=z) && check q (put g z) (step p (g z)) zs

theorem verify {q p : Pose} {g f : Tape} {xs : List Cell}
    (eq : ∀ z ∈ xs, g z=f z) (cert : check q f p xs = true) :
    walk g p xs.length = (finish g xs,q) := by
  induction xs generalizing f g p with
  | nil => simp [check] at cert;rw [cert];rfl
  | cons z xs ih =>
    simp only [check,Bool.and_eq_true,decide_eq_true_eq] at cert
    have e := eq z (by simp)
    rw [List.length_cons,walk,cert.1,e,finish]
    exact ih (by intro w hw;simp only [put,e,eq w (by simp [hw])]) cert.2

def beginAt : Pose := ((-2,2),3)
def leave : Pose := ((-3,0),2)
def port : Pose := ((-2,1),0)

def prep : List Cell := [(-2,2),(-2,3),(-3,3),(-3,2),(-4,2),(-4,3),(-5,3),(-5,2),(-6,2),(-6,1),(-5,1),(-5,2),(-4,2),(-4,1),(-3,1),(-3,2),(-4,2),(-4,1),(-3,1),(-3,0),(-2,0),(-2,1),(-3,1),(-3,0),(-4,0),(-4,1),(-3,1),(-3,2),(-2,2),(-2,3),(-3,3),(-3,2),(-2,2),(-2,1),(-3,1),(-3,0),(-2,0),(-2,-1),(-3,-1),(-3,0),(-4,0),(-4,1),(-3,1)]
def entry : List Cell := [(-2,1),(-1,1),(-1,2),(-2,2),(-2,3),(-1,3),(-1,4),(-2,4),(-2,3),(-3,3),(-3,4),(-4,4),(-4,3),(-3,3),(-3,2),(-2,2),(-2,3),(-3,3),(-3,2),(-2,2),(-2,1),(-1,1),(-1,2),(-2,2),(-2,1),(-3,1),(-3,2),(-2,2),(-2,3),(-1,3),(-1,4),(-2,4),(-2,3),(-1,3),(-1,2),(-2,2),(-2,1),(-1,1),(-1,0)]
def start (z : Cell) : Nat :=
  if z=(-6,1) then 1 else
  if z=(-6,2) then 6 else
  if z=(-5,2) then 4 else
  if z=(-4,0) then 4 else
  if z=(-4,2) then 4 else
  if z=(-3,-1) then 0 else
  if z=(-3,0) then 6 else
  if z=(-3,1) then 6 else
  if z=(-3,2) then 5 else
  if z=(-2,-1) then 4 else
  if z=(-2,0) then 3 else
  if z=(-2,1) then 3 else
  2

def stencil (z : Cell) : Nat :=
  if z=(-4,3) then 3 else
  if z=(-3,1) then 5 else
  if z=(-3,3) then 4 else
  if z=(-2,1) then 5 else
  if z=(-2,2) then 5 else
  if z=(-2,3) then 4 else
  2


def Initial (g : Tape) := ∀ z ∈ prep ++ entry, g z = start z
def Protected (g : Tape) := ∀ z ∈ entry, g z = stencil z

def seed : List Cell := [(-1,0),(-1,1),(-2,1),(-2,2),(-1,2),(-1,3),(-2,3),(-2,4),(-1,4),(-3,2),(-3,1),(-3,3),(-4,3),(-4,4),(-3,4)]
theorem prepare {g : Tape} (a : Initial g) :
    walk g beginAt 43 = (finish g prep,leave) ∧ Protected (finish g prep) := by
  have h : check leave start beginAt prep = true := by decide +kernel
  have sub : ∀ z ∈ entry, z ∈ seed := by decide +kernel
  have ok : ∀ z ∈ seed, (start z + prep.count z)%7 = stencil z := by decide +kernel
  have vs : valid start := by intro z; unfold start;split <;> repeat first | decide | split
  have v := verify (g:=g) (fun z hz => a z (List.mem_append_left _ hz)) h
  rw [show prep.length=43 by rfl] at v
  refine ⟨v,?_⟩
  intro z hz
  rw [local_write prep g start z (a z (List.mem_append_right _ hz)),counted vs]
  exact ok z (sub z hz)

theorem enter {g : Tape} (a : Protected g) :
    walk g port 39 = (finish g entry,input) ∧ Ready (finish g entry) := by
  have h : check input stencil port entry = true := by decide +kernel
  have ok : ∀ z ∈ core, z ∈ entry ∧ (stencil z + entry.count z)%7 = model z := by decide +kernel
  have vs : valid stencil := by intro z; unfold stencil;split <;> repeat first | decide | split
  have v := verify a h
  rw [show entry.length=39 by rfl] at v
  refine ⟨v,?_⟩
  intro z hz
  rw [local_write entry g stencil z (a z (ok z hz).1),counted vs]
  exact (ok z hz).2

theorem separate (g : Tape) (i : Nat) (z : Cell) (h : z ∈ edge) :
    shift (finish g entry) i z = shift g i z ∧
    shift (finish g prep) i z = shift g i z := by
  have edgePos : ∀ w ∈ edge, w.1=0 ∨ w.2=5 := by decide +kernel
  have inside : ∀ w ∈ prep ++ entry, w.1<0 ∧ w.2<5 := by decide +kernel
  have no : diag i z ∉ prep ++ entry := by
    intro bad
    have c := inside _ bad
    have d := edgePos _ h
    unfold diag at c
    omega
  simp only [List.mem_append,not_or] at no
  exact ⟨untouched _ _ _ no.2,untouched _ _ _ no.1⟩

theorem launch {g : Tape} (v : valid g) (a : Protected g) (n : Nat) :
    Runs (finish g entry) n ↔ (∀ i, i<n → Keep (shift g i)) ∧ Last (shift g n) := by
  have r := (enter a).2
  have ok : ∀ z ∈ core, common z (model z) = true := by decide +kernel
  have coreOK : Core (finish g entry) := by
    intro z hz
    rw [r z hz]
    exact ok z hz
  have vf : valid (finish g entry) := by intro z;rw [counted v];omega
  have lk (i : Nat) : Keep (shift (finish g entry) i) ↔ Keep (shift g i) := by
    constructor <;> intro p z hz <;> specialize p z hz <;> rwa [(separate g i z hz).1] at *
  have ll : Last (shift (finish g entry) n) ↔ Last (shift g n) := by
    constructor <;> intro p z hz <;> specialize p z hz <;> rwa [(separate g n z hz).1] at *
  simp only [exact_test vf,coreOK,true_and,lk,ll]

#print axioms prepare
#print axioms enter
#print axioms launch
end Launch
