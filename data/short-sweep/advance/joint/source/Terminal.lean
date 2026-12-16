import Std

/-! Integer accounting for appending the last, possibly partial, lap.
One entry represents one piece on one line. Rows without matches may be
omitted. The same earlier matches are viewed at two different cut times.
The link between physical trajectories and these counts is external. -/
namespace Terminal

structure Row where
  p : Nat             -- all outward reinforcing matches
  q : Nat             -- all inward reinforcing matches
  older : Nat         -- older outward offers
  heavy : Nat         -- those already heavy at the earlier cutoff
  later : Nat         -- those heavy after including the terminal piece
  order : heavy ≤ later
  subset : later ≤ older
  total : older ≤ p

def nxt (a : Row) (d : Nat) := d + a.q - a.p
def gain (a : Row) (d : Nat) := if d = 0 then a.older - a.q else 0
def forced (a : Row) (d : Nat) (after : Bool) :=
  if d = 0 then (if after then a.later else a.heavy) - a.q else 0

def V : List Row → Nat → Nat
  | [], _ => 0
  | a::l, d => gain a d + V l (nxt a d)

def H (after : Bool) : List Row → Nat → Nat
  | [], _ => 0
  | a::l, d => forced a d after + H after l (nxt a d)

def conversions : List Row → Nat → Nat
  | [], _ => 0
  | a::l, d =>
    (if d = 0 then a.later - a.heavy else 0) + conversions l (nxt a d)

def remainder : List Row → Nat → Nat
  | [], d => d
  | a::l, d => remainder l (nxt a d)

def largest : List Row → Nat → Nat
  | [], _ => 0
  | a::l, d => max (gain a d) (largest l (nxt a d))

def allowance (delta peak : Nat) : Nat :=
  if delta = 0 then 0 else delta + (peak - 1)

theorem narrow (a : Row) (x y : Nat) (xy : x ≤ y) :
    nxt a x ≤ nxt a y ∧ nxt a y - nxt a x ≤ y - x := by
  unfold nxt
  omega

/-- A raised initial deficit can only suppress gain. Lost gain is charged to
the decrease of that deficit difference. Only the final, possibly oversized,
charge is allowed to overrun the remaining difference. -/
theorem credit (a : Row) (x y m : Nat) (xy : x ≤ y)
    (peak : gain a x ≤ m) :
    gain a x + allowance (nxt a y - nxt a x) m ≤
      gain a y + allowance (y - x) m := by
  have hp := a.total
  have hd := narrow a x y xy
  by_cases he : x = y
  · subst y
    simp [allowance]
  by_cases zero : x = 0
  · subst x
    have yn : y ≠ 0 := Ne.symm he
    simp only [gain, ite_true, ite_eq_right yn] at peak ⊢
    unfold nxt allowance
    split <;> split <;> omega
  · have yn : y ≠ 0 := by omega
    simp only [gain, ite_eq_right yn, ite_eq_right zero]
    unfold allowance
    split <;> split <;> omega

theorem loss_aux (l : List Row) (x y m : Nat) (xy : x ≤ y)
    (peak : largest l x ≤ m) :
    V l x ≤ V l y + allowance (y-x) m := by
  induction l generalizing x y with
  | nil => simp [V]
  | cons a l ih =>
    simp only [largest] at peak
    have one := credit a x y m xy (by omega)
    have tail := ih (nxt a x) (nxt a y) (narrow a x y xy).1 (by omega)
    simp only [V]
    omega

theorem loss (l : List Row) (x y : Nat) (xy : x ≤ y) :
    V l x - V l y ≤ allowance (y-x) (largest l x) :=
  Nat.sub_le_iff_le_add'.mpr (by
    have := loss_aux l x y (largest l x) xy (by omega)
    omega)

/-- Earlier light demand cannot increase. The rise in heavy demand on
records that remain active is at most the number of promoted offers. -/
theorem monotone (l : List Row) (x y : Nat) (xy : x ≤ y) :
    V l y ≤ V l x ∧ H true l y ≤ H false l x + conversions l y ∧
    V l y + H false l x ≤ V l x + H true l y := by
  induction l generalizing x y with
  | nil => simp [V,H]
  | cons a l ih =>
    obtain ⟨v,h,t⟩ := ih _ _ (narrow a x y xy).1
    have h1 := a.order
    have h2 := a.subset
    simp only [V,H,conversions,gain,forced,ite_true,Bool.false_eq_true,ite_false]
    by_cases b : y = 0
    · have k : x = 0 := by omega
      simp only [ite_eq_left b,ite_eq_left k]
      omega
    · simp only [ite_eq_right b]
      split <;> omega

theorem heavy_le (l : List Row) (d : Nat) (b : Bool) :
    H b l d ≤ V l d := by
  induction l generalizing d with
  | nil => simp [H,V]
  | cons a l ih =>
    have := ih (nxt a d)
    have := a.order
    have := a.subset
    simp only [H,V,gain,forced]
    split <;> try omega
    split <;> omega

/-- Appending one last piece incurs exactly its own gain plus the
re-evaluation of the old rows at the final line tolerance. -/
theorem append_one (l : List Row) (a : Row) (d : Nat) (b : Bool) :
    V (l ++ [a]) d = V l d + gain a (remainder l d) ∧
    H b (l ++ [a]) d = H b l d + forced a (remainder l d) b := by
  induction l generalizing d with
  | nil => simp [V,H,remainder]
  | cons z l ih =>
    obtain ⟨v,h⟩ := ih (nxt z d)
    simp [V,H,remainder,v,h,Nat.add_assoc]

theorem line_budget (l : List Row) (a : Row) (x y : Nat) (xy : x ≤ y) :
    let v := V (l ++ [a]) y
    let h := H true (l ++ [a]) y
    let e := gain a (remainder l y)
    let f := forced a (remainder l y) true
    v ≤ V l x + e ∧ V l x + e ≤ v + allowance (y-x) (largest l x) ∧
    h ≤ H false l x + conversions l y + f ∧
    v - h ≤ V l x - H false l x + (e - f) := by
  dsimp only
  have old := heavy_le l x false
  have cap := loss l x y xy
  obtain ⟨v,h,t⟩ := monotone l x y xy
  obtain ⟨j,k⟩ := append_one l a y true
  omega

#print axioms line_budget
end Terminal
