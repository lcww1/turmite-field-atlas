import Std
/- The two-column experiment for RLLLLRRRRR. Coordinates point east and north.
   The supplied colours and arrival pose are hypotheses. There is no arrival-time claim. -/
namespace West
abbrev Pose := Int × Int × Nat
abbrev Event := Pose × Nat
abbrev Board := Int → Int → Nat
def enter (y : Int) : Pose := (-42, y, 3)

def nextPose (p : Pose) (c : Nat) : Pose :=
  let (x,y,h) := p
  match (h + if 1 ≤ c ∧ c ≤ 4 then 3 else 1) % 4 with
  | 0 => (x, y+1, 0)
  | 1 => (x+1, y, 1)
  | 2 => (x, y-1, 2)
  | _ => (x-1, y, 3)

def put (b : Board) (p : Pose) (c : Nat) : Board :=
  fun x y => if x = p.1 ∧ y = p.2.1 then (c+1)%10 else b x y

def play (b : Board) (p : Pose) : Nat → List Event × Pose
  | 0 => ([], p)
  | n+1 =>
    let c := b p.1 p.2.1
    let a := play (put b p c) (nextPose p c) n
    ((p,c)::a.1,a.2)

def inBand (x y : Int) : Prop := (x = -42 ∨ x = -43) ∧ -76 ≤ y ∧ y ≤ 75
instance (x y : Int) : Decidable (inBand x y) := by unfold inBand; infer_instance
def agrees (b a : Board) : Prop := ∀ x y, inBand x y → b x y = a x y

def check (a : Board) (z : Pose) (dst : Pose) : List Event → Bool
  | [] => decide (z = dst)
  | (p,c)::l =>
    decide (z = p ∧ inBand p.1 p.2.1 ∧ a p.1 p.2.1 = c) &&
    check (put a p c) (nextPose p c) dst l

theorem sound (b a : Board) (z dst : Pose) (l : List Event)
    (agree : agrees b a) (v : check a z dst l = true) :
    play b z l.length = (l,dst) := by
  induction l generalizing b a z with
  | nil =>
    simp only [check, decide_eq_true_eq] at v
    subst z
    rfl
  | cons e l ih =>
    rcases e with ⟨p,c⟩
    simp only [check, Bool.and_eq_true, decide_eq_true_eq] at v
    obtain ⟨⟨rfl, inside, colour⟩, rest⟩ := v
    have read := (agree _ _ inside).trans colour
    have update : agrees (put b z c) (put a z c) := by
      intro x y ok
      simp only [put,agree x y ok]
    simp only [List.length_cons, play, read, ih _ _ _ update rest]

end West
