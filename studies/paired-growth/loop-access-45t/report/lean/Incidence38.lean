import Back38
/- Each direction of travel alternates horizontal and vertical. Each
   cell of a closed walk therefore accounts for one incident horizontal
   edge and one incident vertical edge per departure. -/
namespace Incidence38
open West Flow

def atSite (x y : Int) (p : Pose) : Nat := if p.1=x ∧ p.2.1=y then 1 else 0
def pending (x y : Int) (d : Nat) (p : Pose) : Nat :=
  if p.2.2%2=d then atSite x y p else 0
def edge (x y : Int) (d : Nat) (p : Pose) (c : Nat) :=
  pending x y d (nextPose p c) +
  (if (nextPose p c).2.2%2=d then atSite x y p else 0)

theorem incident (x y : Int) (d : Nat) (p : Pose) (c : Nat)
    (ok : legal p) (b : d<2) :
    pending x y d p + edge x y d p c = atSite x y p + pending x y d (nextPose p c) := by
  have h : (nextPose p c).2.2%2 ≠ p.2.2%2 := by
    have s := (Axis.alternateStep ok c).1
    omega
  unfold edge
  by_cases j : p.2.2%2=d
  · have n : (nextPose p c).2.2%2 ≠ d := by omega
    simp [pending,j,n]
  · have n : (nextPose p c).2.2%2=d := by omega
    simp [pending,j,n,Nat.add_comm]

def visits (x y : Int) (es : List Event) := (es.map fun z => atSite x y z.1).sum
def edges (x y : Int) (d : Nat) (es : List Event) :=
  (es.map fun z => edge x y d z.1 z.2).sum

theorem walk (x y : Int) (d : Nat) (b : d<2) (n : Nat)
    (a : Board) (p : Pose) (h : legal p) :
    pending x y d p + edges x y d (play a p n).1 =
      visits x y (play a p n).1 + pending x y d (play a p n).2 := by
  induction n generalizing a p with
  | zero => simp [play,visits,edges]
  | succ n ih =>
    let c := a p.1 p.2.1
    have s := incident x y d p c h b
    have t := ih (put a p c) (nextPose p c) (balance p c x y h).1
    simp only [play,edges,visits,List.map_cons,List.sum_cons] at t ⊢
    unfold c at *
    omega

theorem closedEdges (x y : Int) (d : Nat) (b : d<2) (n : Nat)
    (a : Board) (p : Pose) (h : legal p) (e : (play a p n).2=p) :
    edges x y d (play a p n).1 = visits x y (play a p n).1 := by
  have g := walk x y d b n a p h
  rw [e] at g
  omega

/-- Solve each line from its zero exterior. -/
theorem line {f g count : Nat → Nat} (s : f 0 = g 0)
    (a : ∀ i, f i + f (i+1) = count i)
    (b : ∀ i, g i + g (i+1) = count i) (n : Nat) : f n = g n := by
  induction n with
  | zero => exact s
  | succ n ih => have := a n;have := b n;omega

/-- A and B are incoming headings, differing by two quarter turns.
    O is the clockwise successor of A. -/
theorem force (al ar bl br i o l n : Nat)
    (ip : i=al+ar) (op : o=ar+bl) (lp : l=al+bl)
    (tot : n=al+ar+bl+br) :
    2*ar+l=i+o ∧ 2*al+o=i+l ∧ 2*bl+i=o+l ∧
    2*br+i+o+l=2*n := by omega

theorem fourCell (al ar bl : Nat) (ip : al+ar=2) (op : ar+bl=2)
    (lp : al+bl=4) (required : ar≥1) : False := by omega

theorem eightCell (axis north : Nat) (h : axis+north=46)
    (n : north=48) : False := by omega

#print axioms closedEdges
#print axioms force
#print axioms fourCell
end Incidence38
