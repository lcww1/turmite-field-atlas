import Std
/- Physical step for RLLLLRRRRR. North is positive y. -/
namespace West

abbrev Pose := Int × Int × Nat
abbrev Board := Int → Int → Nat


def nextPose (p : Pose) (c : Nat) : Pose :=
  let (x,y,h) := p
  match (h + if 1 ≤ c ∧ c ≤ 4 then 3 else 1) % 4 with
  | 0 => (x, y+1, 0)
  | 1 => (x+1, y, 1)
  | 2 => (x, y-1, 2)
  | _ => (x-1, y, 3)

def put (b : Board) (p : Pose) (c : Nat) : Board :=
  fun x y => if x = p.1 ∧ y = p.2.1 then (c+1)%10 else b x y

end West
