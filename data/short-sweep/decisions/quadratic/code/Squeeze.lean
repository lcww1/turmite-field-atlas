import Std

/- Finite templates are generated in Templates.lean. These lemmas concern
   slot counts and chronological keys, independent of the ant encoding. -/
namespace Lag

def isGap (p dx i j d : Int) : Prop :=
  0 ≤ i ∧ i < p ∧ 0 ≤ j ∧ j < p ∧ 2*d = dx*p + 2*(j-i)

theorem lower {k p dx i j d : Int} (hp : 0 < p)
    (h : isGap p dx i j d) (far : 8+3*k ≤ dx) :
    (3*k+6)*p < 2*d := by
  rcases h with ⟨_,hi,hj,_,e⟩
  have m := Int.mul_le_mul_of_nonneg_right far (Int.le_of_lt hp)
  simp only [Int.add_mul] at m ⊢
  omega

theorem upper {k p dx i j d : Int} (hp : 0 < p)
    (h : isGap p dx i j d) (near : dx ≤ 15+3*k) :
    2*d < (3*k+17)*p := by
  rcases h with ⟨hi,_,_,hj,e⟩
  have m := Int.mul_le_mul_of_nonneg_right near (Int.le_of_lt hp)
  simp only [Int.add_mul] at m ⊢
  omega

theorem quadratic {k b p D : Int} (hp : 0 < p)
    (hl : 296 ≤ b) (hu : b ≤ 408) (scale : p = 128*k+b)
    (l : (3*k+6)*p < 2*D) (u : 2*D < (3*k+17)*p) :
    3*p*p - 456*p < 256*D ∧ 256*D < 3*p*p + 1288*p := by
  have a : (3*p-456)*p ≤ (128*(3*k+6))*p :=
    Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
  have c : (128*(3*k+17))*p ≤ (3*p+1288)*p :=
    Int.mul_le_mul_of_nonneg_right (by omega) (by omega)
  rw [Int.sub_mul,Int.mul_assoc 128] at a
  rw [Int.add_mul,Int.mul_assoc 128] at c
  omega

/-- Left group at coordinates ≤ -7; two parity counts, with multiplicity. -/
def leftCount (row : List Int) (n : Int) : Nat :=
  (row.filter fun x => decide (x ≤ -7 ∧ x%2 = n)).length

def bridge (row : List Int) : Bool :=
  row.contains 1 && row.all (fun x => decide (x ≤ -7 ∨ x ≥ 0)) &&
    decide (leftCount row 0 = 4 ∧ leftCount row 1 = 4)

/-- Before the first +1 in the odd lane, count exactly the four
    negative-cluster departures of parity (1+gap)%2. -/
def before (row : List Int) (z : Int) : List Int :=
  row.filter (fun x => decide (x ≤ -7 ∧ x%2 = (1+z)%2))

theorem fourth {row : List Int} (b : bridge row = true) (z : Int) :
    (before row z).length = 4 := by
  simp only [bridge, Bool.and_eq_true, decide_eq_true_eq] at b
  change leftCount row ((1+z)%2) = 4
  rcases (by omega : (1+z)%2 = 0 ∨ (1+z)%2 = 1) with h|h
  · rw [h]; exact b.2.1
  · rw [h]; exact b.2.2

def expand (z x : Int) : Int := if x ≤ -6 then x-z else x

theorem same_lane {row : List Int} {z x : Int} (hz : 0 ≤ z)
    (b : bridge row = true) (h : x ∈ row) :
    x ∈ before row z ↔ expand z x < 1 ∧ (expand z x)%2 = 1 := by
  simp only [bridge, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at b
  have e := b.1.2 x h
  simp only [before, List.mem_filter, decide_eq_true_eq, h, true_and, expand]
  split <;> omega

theorem separated {row : List Int} {k x : Int}
    (hx : x ∈ before row (3*k)) : 8+3*k ≤ 1-expand (3*k) x := by
  simp only [before, List.mem_filter, decide_eq_true_eq] at hx
  unfold expand
  split <;> omega

def narrow (row : List Int) : Bool :=
  row.all (fun x => row.all fun y => decide (y-x ≤ 15))

theorem bounded {row : List Int} {k x y z : Int} (h : narrow row = true)
    (a : x ∈ row) (b : y ∈ row) (l : 0 ≤ z) (u : z ≤ 3*k) :
    expand z y - expand z x ≤ 15+3*k := by
  simp only [narrow, List.all_eq_true, decide_eq_true_eq] at h
  have := h x a y b
  unfold expand
  split <;> split <;> omega

end Lag
