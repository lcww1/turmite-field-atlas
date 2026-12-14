import Std

/-!
# The first length-dependent turn in two phases of the gap-three family

Count completed moves from a blank grid, north at the origin.
A rule is an infinite stream of turn choices indexed by the number of
previous departures at the cell, with `true` for a right turn. The finite word
has right turns at indices p and n−3+p. Its stream is extended modulo n.
History is newest first and contains every departure, including duplicates.
-/
namespace GapThree

abbrev Cell := Int × Int
abbrev Decisions := Nat → Bool

def cyclic (p n : Nat) (i : Nat) : Bool :=
  (i % n == p) || (i % n == n-3+p)

def single (p : Nat) (i : Nat) : Bool := i == p

inductive Heading where
  | north | east | south | west
  deriving DecidableEq, Repr
open Heading

def turn : Heading → Bool → Heading
  | north, false | south, true => west
  | west, false | east, true => south
  | south, false | north, true => east
  | east, false | west, true => north

def move (z : Cell) : Heading → Cell
  | north => (z.1, z.2+1)
  | east => (z.1+1, z.2)
  | south => (z.1, z.2-1)
  | west => (z.1-1, z.2)

structure State where
  pos : Cell
  dir : Heading
  visits : List Cell
  bound : Nat
  deriving Repr

def blank : State := ⟨(0,0), north, [], 0⟩

def step (f : Decisions) (s : State) : State :=
  let k := s.visits.count s.pos
  let d := turn s.dir (f k)
  ⟨move s.pos d, d, s.pos :: s.visits, max s.bound (k+1)⟩

def walk (f : Decisions) : Nat → State
  | 0 => blank
  | t+1 => step f (walk f t)

abbrev O : Cell := (0,0)
abbrev A : Cell := (-1,0)
abbrev B : Cell := (-1,-1)
abbrev C : Cell := (0,-1)

def summary (s : State) :=
  (s.pos, s.dir, s.bound, s.visits.count O, s.visits.count A, s.visits.count B, s.visits.count C)

set_option maxHeartbeats 3000000
set_option maxRecDepth 16000

theorem base1 : summary (walk (single 1) 60) = (O, north,5,5,3,2,5) := by
  decide +kernel

theorem base2 : summary (walk (single 2) 96) = (O, north,7,7,5,3,7) := by
  decide +kernel

/-- The largest number of departures from any cell so far is an upper
bound on every read index plus one. Thus agreement below that bound
suffices to reproduce the full prefix of positions and departures. -/
theorem agreement (f g : Decisions) (t k : Nat)
    (hb : (walk f t).bound ≤ k) (hs : ∀ i, i < k → f i = g i) :
    ∀ u ≤ t, walk f u = walk g u := by
  induction t with
  | zero =>
    intro u hu
    have : u = 0 := by omega
    rw [this]; rfl
  | succ t ih =>
    change max (walk f t).bound ((walk f t).visits.count (walk f t).pos + 1) ≤ k at hb
    have earlier := ih (by omega)
    intro u hu
    by_cases h : u ≤ t
    · exact earlier u h
    · have : u = t+1 := by omega
      rw [this, walk, walk, ← earlier t (by omega)]
      simp only [step, hs ((walk f t).visits.count (walk f t).pos) (by omega)]

theorem four (p r a b : Nat) (s : State)
    (hs : summary s = (O,north,r,r,a,b,r))
    (hr : p < r) (ha : p < a) (hb : p < b) (har : a ≤ r) (hbr : b ≤ r) :
    summary (step (single p) (step (single p) (step (single p) (step (single p) s)))) =
    (O,north,r+1,r+1,a+1,b+1,r+1) := by
  rcases s with ⟨z,d,h,m⟩
  simp only [summary, Prod.mk.injEq] at hs
  rcases hs with ⟨rfl,rfl,rfl,hO,hA,hB,hC⟩
  have T₀ : single p m = false := by simp [single, Nat.ne_of_gt hr]
  have T₁ : single p a = false := by simp [single, Nat.ne_of_gt ha]
  have T₂ : single p b = false := by simp [single, Nat.ne_of_gt hb]
  have e₁ : move O west = A := rfl
  have e₂ : move A south = B := rfl
  have e₃ : move B east = C := rfl
  have e₄ : move C north = O := rfl
  have a₁ : A ≠ O := by decide
  have a₂ : B ≠ O := by decide
  have a₃ : C ≠ O := by decide
  have a₄ : B ≠ A := by decide
  have a₅ : C ≠ A := by decide
  have a₆ : C ≠ B := by decide
  simp [summary, step, hO, hA, hB, hC, T₀, T₁, T₂, turn, e₁, e₂, e₃, e₄,
        a₁, a₂, a₃, a₄, a₅, a₆,
        Ne.symm a₁, Ne.symm a₂, Ne.symm a₃, Ne.symm a₄, Ne.symm a₅, Ne.symm a₆]
  <;> omega


/-- After the base case, each complete counter-clockwise circuit adds
one departure to each of the four specified cells. -/
theorem loops (p t r a b : Nat)
    (hs : summary (walk (single p) t) = (O,north,r,r,a,b,r))
    (_hr : p < r) (ha : p < a) (hb : p < b) (har : a ≤ r) (hbr : b ≤ r) (k : Nat) :
    summary (walk (single p) (t+4*k)) = (O,north,r+k,r+k,a+k,b+k,r+k) := by
  induction k with
  | zero => simpa using hs
  | succ k ih =>
    rw [show t+4*(k+1) = t+4*k+4 by omega]
    exact four p (r+k) (a+k) (b+k) _ ih (by omega) (by omega)
      (by omega) (by omega) (by omega)

/-- Sufficient information at the branching pose to make the difference exact. -/
theorem arrival {n p : Nat} (hn : 8 ≤ n) (hp : p = 1 ∨ p = 2) :
    let s := walk (single p) (4*n+32*p)
    s.pos = O ∧ s.dir = north ∧ s.bound = n-3+p ∧ s.visits.count O = n-3+p := by
  rcases hp with rfl | rfl
  · have h := loops 1 60 5 3 2 base1 (by decide) (by decide)
      (by decide) (by decide) (by decide) (n-7)
    rw [show 60+4*(n-7) = 4*n+32*1 by omega, show 5+(n-7) = n-3+1 by omega] at h
    simp only [summary, Prod.mk.injEq] at h
    exact ⟨h.1, h.2.1, h.2.2.1, h.2.2.2.1⟩
  · have h := loops 2 96 7 5 3 base2 (by decide) (by decide)
      (by decide) (by decide) (by decide) (n-8)
    rw [show 96+4*(n-8) = 4*n+32*2 by omega, show 7+(n-8) = n-3+2 by omega] at h
    simp only [summary, Prod.mk.injEq] at h
    exact ⟨h.1, h.2.1, h.2.2.1, h.2.2.2.1⟩

theorem common {n p m : Nat} (hn : 8 ≤ n) (hp : p = 1 ∨ p = 2) (hm : n ≤ m) :
    ∀ t ≤ 4*n+32*p, walk (single p) t = walk (cyclic p m) t := by
  apply agreement _ _ _ (n-3+p) (Nat.le_of_eq (arrival hn hp).2.2.1)
  intro i hi
  simp [single, cyclic, Nat.mod_eq_of_lt (show i<m by omega),
    show i ≠ m-3+p by omega]

/-- For every pair of lengths n < m, equality of the entire state (including
raw departure histories) holds through the displayed time. The *next* move
from the origin goes east for n and west for m. -/
theorem first_split {n m p : Nat} (hn : 8 ≤ n) (hm : n < m)
    (hp : p = 1 ∨ p = 2) :
    let t := 4*n + 32*p
    (∀ u ≤ t, walk (cyclic p n) u = walk (cyclic p m) u) ∧
    (walk (cyclic p n) t).pos = O ∧ (walk (cyclic p n) t).dir = north ∧
    (walk (cyclic p n) t).visits.count O = n-3+p ∧
    (walk (cyclic p n) (t+1)).pos = (1,0) ∧
    (walk (cyclic p m) (t+1)).pos = (-1,0) := by
  have h := arrival hn hp
  have e := common hn hp (Nat.le_refl n)
  have f := common hn hp (Nat.le_of_lt hm)
  have right : cyclic p n (n-3+p) = true := by
    simp [cyclic, Nat.mod_eq_of_lt (show n-3+p<n by omega)]
  have left : cyclic p m (n-3+p) = false := by
    simp [cyclic, Nat.mod_eq_of_lt (show n-3+p<m by omega)]
    omega
  refine ⟨fun u hu => (e u hu).symm.trans (f u hu), ?_⟩
  simp only [walk, ← e (4*n+32*p) (Nat.le_refl _), ← f (4*n+32*p) (Nat.le_refl _), step, h.1, h.2.1,
    h.2.2.2, right, left, turn, move]
  <;> decide

/-- The base word has n−4 letters L followed by RLLR. The two rotations
begin at colours K = n−2 and n−3 respectively. -/
def rotate (n K i : Nat) : Bool :=
  let j := (i+K) % n
  j == n-4 || j == n-1

theorem spelling {n p : Nat} (hn : 8 ≤ n) (hp : p = 1 ∨ p = 2) :
    rotate n (n-1-p) = cyclic p n := by
  funext i
  have hi := Nat.mod_lt i (show n>0 by omega)
  have hk : n-1-p < n := by omega
  unfold rotate cyclic
  rw [Nat.add_mod, Nat.mod_eq_of_lt hk]
  by_cases h : i%n+(n-1-p)<n
  · rw [Nat.mod_eq_of_lt h]
    apply Bool.eq_iff_iff.mpr
    simp only [Bool.or_eq_true, beq_iff_eq]
    omega
  · rw [Nat.mod_eq_sub_mod (by omega), Nat.mod_eq_of_lt (by omega)]
    apply Bool.eq_iff_iff.mpr
    simp only [Bool.or_eq_true, beq_iff_eq]
    omega

/-- Direct statement in terms of literal starting colours, with the
completed-move convention for the first differing positions. -/
theorem gap_three {n m p : Nat} (hn : 8 ≤ n) (hm : n < m)
    (hp : p = 1 ∨ p = 2) :
    let t := 4*n + 32*p
    let f := rotate n (n-1-p)
    let g := rotate m (m-1-p)
    (∀ u ≤ t, walk f u = walk g u) ∧
    (walk f t).pos = O ∧ (walk f t).dir = north ∧
    (walk f t).visits.count O = n-3+p ∧
    (walk f (t+1)).pos = (1,0) ∧ (walk g (t+1)).pos = (-1,0) := by
  rw [spelling hn hp, spelling (show 8 ≤ m by omega) hp]
  exact first_split hn hm hp

end GapThree
#print axioms GapThree.gap_three
