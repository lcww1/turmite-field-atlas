import PhysicalRank
import FirstZero
/- Check potential labels on both possible successors. The input table
   stores one digit and four 6-bit distances in each 28-bit word. -/
namespace Slopes
open West Flow Paint Axis Passage Nested MapCheck PhysicalRank
variable {a : Board} {s t : Table} {p : Pose}
def bits (s : Table) (x y : Int) : Nat :=
  s (y+50).toNat >>> (28*(x+44).toNat)
def initial (s : Table) (x y : Int) := bits s x y % 16
def D (s : Table) (p : Pose) :=
  (bits s p.1 p.2.1 >>> (4+6*p.2.2)) % 64
def need (s : Table) (p : Pose) :=
  min (D s (other p)) (D s p + wait (val (initial s) p) - 1)
def weighted (s t : Table) (a : Board) :=
  ∀ p, area t p → val a p=val (initial s) p
def edge (s t : Table) (p : Pose) (v : Nat) :=
  area t (nextPose p v) → D s p < D s (nextPose p v) →
    D s (nextPose p v) ≤ D s (other p) ∧
    D s (nextPose p v) ≤ D s p + wait (val (initial s) p) ∧
    ¬ (left v ↔ left (val (initial s) p))
def floorOK (s : Table) (p : Pose) :=
  31 ≤ need s p ∧ (need s p = 31 → p=(37,1,2)) ∧
  (p=(37,3,2) → 33 ≤ need s p)
def good (s t : Table) (p : Pose) := area t p →
  edge s t p 0 ∧ edge s t p 1 ∧ (here t p.1 p.2.1 → floorOK s p)
instance (s t : Table) (p : Pose) (v : Nat) : Decidable (edge s t p v) := by
  unfold edge;infer_instance
instance (s : Table) (p : Pose) : Decidable (floorOK s p) := by
  unfold floorOK;infer_instance
instance (s t : Table) (p : Pose) : Decidable (good s t p) := by
  unfold good;infer_instance
def rowOK (s t : Table) (j : Nat) := ∀ i ∈ List.range 93, ∀ h ∈ [0,1,2,3],
  good s t ((i:Int)-44,(j:Int)-50,h)
instance (s t : Table) (j : Nat) : Decidable (rowOK s t j) := by
  unfold rowOK;infer_instance

structure Certificate (s t : Table) : Prop where
  lines : ∀ j<100, rowOK s t j
  root : D s H=0
theorem check (v : Certificate s t) (h : box p) : good s t p := by
  rcases p with ⟨x,y,d⟩
  simp only [box] at h
  have z := v.lines (y+50).toNat (by omega) (x+44).toNat
    (by rw [List.mem_range];omega) d (by simp;omega)
  rwa [show ((x+44).toNat:Int)-44=x by omega,show ((y+50).toNat:Int)-50=y by omega] at z

theorem slope (z : Certificate s t) (e : weighted s t a) : Slope a (area t) (D s) := by
  refine ⟨z.root,?_⟩
  intro p _ mem v
  obtain ⟨zero,one,_⟩ := check z mem.1 mem
  rw [e p mem]
  by_cases l : left v
  · have h : left v ↔ left 1 := iff_of_true l (by decide)
    rw [Paint.keep p h,h]
    exact one
  · have h : left v ↔ left 0 := iff_of_false l (by decide)
    rw [Paint.keep p h,h]
    exact zero

theorem minimum (z : Certificate s t) (u : Verified t)
    (e : weighted s t a) (g : fits t a) (r : Reach a H)
    {n : Nat} (f : first a (guard t) n) :
    let p := (atMove a n).2
    31 ≤ rank a n ∧ (rank a n = 31 → p=(37,1,2)) ∧ (p=(37,3,2) → 33 ≤ rank a n) := by
  have c := candidateAt r (closed u g) (mirrored u) (upperCheck u) f
  have m := c.2.2.1
  obtain ⟨lo,eq,hi⟩ := (check z m.1 m).2.2 (sameSite c.2.2.2.2)
  have b := (firstRank r (closed u g) (mirrored u) (upperCheck u) (slope z e) f).2
  rw [e _ m] at b
  change need s _ ≤ _ at b
  exact ⟨Nat.le_trans lo b,fun w => eq (by omega),fun w => Nat.le_trans (hi w) b⟩
#print axioms minimum
end Slopes
