import Twin
/- Uniform physical trace on a six-cell window. -/
namespace Six
open West Flow Paint Axis PairBounds Bridge Twin

def inBand (x y : Int) := (x= -1 ∨ x=0 ∨ x=1) ∧ (y=0 ∨ y= -1)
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

def western (h w : Nat) : List Event := [(H,h),(A,w),(U,w),(T,h)]
def eastern (h e : Nat) : List Event := [(H,h),(E,e),(C,e),(D,h)]
def forty := western 3 1 ++ western 4 2 ++ eastern 5 5 ++ eastern 6 6 ++
    eastern 7 7 ++ eastern 8 8 ++ eastern 9 9 ++ eastern 0 0 ++ western 1 3 ++ western 2 4
def sample : Board := fun x _ => if x= -1 then 1 else if x=0 then 3 else 5

set_option maxRecDepth 12000
set_option maxHeartbeats 12000000
theorem verify : Six.check sample H H forty = true := by decide +kernel

theorem common {a : Board} (s : symm a) (h : digits a 1 3 5) :
    play a H 40 = (forty,H) := by
  obtain ⟨west,home,east⟩ := h
  have eq : Six.agrees a sample := by
    rintro x y ⟨hx,hy⟩
    have mirror0 : a x (-1)=a x 0 := s x 0
    rcases hy with rfl|rfl <;> rcases hx with rfl|rfl|rfl <;>
      simp [sample,mirror0,west,home,east]
  exact Six.sound a sample H H forty eq verify

theorem reachable {a : Board} (r : Reach a H) (h : digits a 1 3 5) :
    play a H 40 = (forty,H) := common (atHomeSymmetric r) h

#print axioms common
#print axioms reachable
end Six
