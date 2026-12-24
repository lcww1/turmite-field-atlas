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

end Flow
