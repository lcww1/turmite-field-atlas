import West
/- Necessary row, column and local edge conditions on closed walks.
   Coordinates are absolute, with y increasing north. -/
namespace Flow
open West
def legal (p : Pose) := p.2.2 < 4 ∧ (p.1+p.2.1-(p.2.2:Int))%2 = 0
def even (p : Pose) := (p.1+p.2.1)%2 = 0
def row (y : Int) (p : Pose) : Int :=
  if p.2.1 = y then (if (p.1+p.2.1)%2 = 0 then 1 else -1) else 0
def col (x : Int) (p : Pose) : Int :=
  if p.1 = x then (if (p.1+p.2.1)%2 = 0 then 1 else -1) else 0
def hr (y : Int) (p : Pose) : Int := if p.2.1 = y ∧ p.2.2%2 = 1 then 1 else 0
def vc (x : Int) (p : Pose) : Int := if p.1 = x ∧ p.2.2%2 = 0 then 1 else 0

theorem balance (p : Pose) (c : Nat) (x y : Int) (h : legal p) :
    legal (nextPose p c) ∧
    hr y p + row y p = hr y (nextPose p c) ∧
    vc x p - col x p = vc x (nextPose p c) := by
  rcases p with ⟨u,v,d⟩
  simp only [legal] at h
  have s : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  rcases s with rfl|rfl|rfl|rfl <;>
    by_cases t : 1 ≤ c ∧ c ≤ 4 <;>
    simp [legal,hr,vc,row,col,nextPose,t] <;> (repeat' first | omega | split)

def delta (x y : Int) (p : Pose) (c : Nat) : Nat :=
  (if p.1>x ∧ p.2.1=y then 1 else 0) +
  (if p.1=x ∧ p.2.1>y then 1 else 0) +
  (if p.1=x ∧ p.2.1=y then
     if 1 ≤ c ∧ c ≤ 4 then ((x+y)%2).toNat else 1 - ((x+y)%2).toNat
   else 0)

def pending (x y : Int) (p : Pose) : Nat :=
  if p.2.2%2=1 then
    if p.2.1=y ∧ (p.1>x ∨ (p.1=x ∧ p.2.2=3)) then 1 else 0
  else if p.1=x ∧ (p.2.1>y ∨ (p.2.1=y ∧ p.2.2=2)) then 1 else 0

set_option maxHeartbeats 5000000 in
theorem parity (p : Pose) (c : Nat) (x y : Int) (h : legal p) :
    (pending x y p + delta x y p c)%2 = pending x y (nextPose p c)%2 := by
  rcases p with ⟨u,v,d⟩
  simp only [legal] at h
  have s : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  rcases s with rfl|rfl|rfl|rfl <;>
    by_cases t : 1 ≤ c ∧ c ≤ 4 <;>
    simp [delta,pending,nextPose,t] <;> (repeat' first | omega | split)

def sumR (y : Int) (es : List Event) := (es.map fun e => row y e.1).sum
def sumC (x : Int) (es : List Event) := (es.map fun e => col x e.1).sum
def sumD (x y : Int) (es : List Event) := (es.map fun e => delta x y e.1 e.2).sum

theorem path (n : Nat) (a : Board) (p : Pose) (x y : Int) (h : legal p) :
    hr y p + sumR y (play a p n).1 = hr y (play a p n).2 ∧
    vc x p - sumC x (play a p n).1 = vc x (play a p n).2 ∧
    (pending x y p + sumD x y (play a p n).1)%2 = pending x y (play a p n).2%2 := by
  induction n generalizing a p with
  | zero => simp [play,sumR,sumC,sumD]
  | succ n ih =>
    let c := a p.1 p.2.1
    obtain ⟨valid,r,s⟩ := balance p c x y h
    have par := parity p c x y h
    have tail := ih (put a p c) _ valid
    simp only [sumR,sumC,sumD] at tail
    simp only [play,sumR,sumC,sumD,List.map_cons,List.sum_cons]
    unfold c at *
    omega

theorem closed (n : Nat) (a : Board) (p : Pose) (x y : Int) (h : legal p)
    (stop : (play a p n).2 = p) :
    sumR y (play a p n).1 = 0 ∧ sumC x (play a p n).1 = 0 ∧
    sumD x y (play a p n).1 % 2 = 0 := by
  have bound := path n a p x y h
  rw [stop] at bound
  omega

def leftPrefix (c : Nat) := if c=2 ∨ c=4 then 1 else 0
theorem left_count (c : Nat) (h : c < 10) :
    (leftPrefix c + (if 1 ≤ c ∧ c ≤ 4 then 1 else 0))%2 = leftPrefix ((c+1)%10) := by
  unfold leftPrefix
  (repeat' first | omega | split)
#print axioms closed
#print axioms left_count
end Flow
