import Dyadic
/-! Physical finite checks for the three local tiles. Empty entries in
the starting field may be arbitrary. All runs use the actual 19-colour
step. Disjoint tiles are assembled by matching the incoming and outgoing
poses and using the unchanged tape outside each rectangle. -/
namespace Gate.Tiles
open StripGeometry StripMotion

inductive Tile where | plain | marker | cap deriving DecidableEq,Repr

def plain : List Nat := [0,0,8,5,4]
def rows : Tile → List (List Nat)
  | .plain => [plain,plain]
  | .marker => [[0,10,8,5,4],[0,10,6,5,0],[0,0,6,5,0],plain]
  | .cap => [[0,10,8,5,4],[0,11,6,5,4],[0,11,5,4,4],[12,9,0,0,0],
            [10,9,5,5,0],[0,10,6,4,0],[0,0,6,4,0],[0,0,6,4,0]]

def blankTile (a : Tile) (z : Cell) : Nat :=
  if z.1 < -8 ∨ z.1 > -4 ∨ z.2 < 0 ∨ z.2 ≥ (rows a).length then 0 else
    ((rows a)[z.2.toNat]?.getD [])[(z.1+8).toNat]?.getD 0
def use (a : Tile) (z : Cell) : Prop := blankTile a z ≠ 0

theorem strip {a : Tile} {z : Cell} (h : use a z) :
    -8 ≤ z.1 ∧ z.1 ≤ -4 ∧ 0 ≤ z.2 ∧ z.2 < (rows a).length := by
  unfold use blankTile at h
  split at h <;> omega

def len (a : Tile) (i : Nat) : Nat := match a with
  | .plain => 4
  | .marker => if i=1 then 24 else 8
  | .cap => if i=0 then 20 else 18
def input (a : Tile) (i : Nat) : Pose :=
  if i=1 then ⟨(-5,0),(0,1)⟩
  else ⟨(if i=0 then -6 else -4,(rows a).length-1),(0,-1)⟩
def output (a : Tile) (i : Nat) : Pose :=
  if i=1 ∧ a≠.cap then ⟨(-5,(rows a).length),(0,1)⟩
  else ⟨(if i=0 then -6 else -4,-1),(0,-1)⟩

def sample (a : Tile) : Nat → State Nat
  | 0 => ⟨input a 0,blankTile a⟩
  | i+1 => ⟨input a (i+1),(run rule (sample a i) (len a i)).tape⟩

def scan (a : Tile) (endAt : Pose) : Nat → State Nat → Bool
  | 0,s => decide (s.head=endAt)
  | k+1,s => blankTile a s.head.loc != 0 && scan a endAt k (step rule s)

def test (a : Tile) (i : Nat) := scan a (output a i) (len a i) (sample a i)

set_option maxHeartbeats 8000000 in
set_option maxRecDepth 8192 in
theorem checked (a : Tile) (i : Nat) (valid : i < if a=.cap then 2 else 3) :
    test a i = true := by
  cases a <;> simp at valid
  · have h : i=0 ∨ i=1 ∨ i=2 := by omega
    rcases h with rfl|rfl|rfl <;> decide +kernel
  · have h : i=0 ∨ i=1 ∨ i=2 := by omega
    rcases h with rfl|rfl|rfl <;> decide +kernel
  · have h : i=0 ∨ i=1 := by omega
    rcases h with rfl|rfl <;> decide +kernel

theorem scanSound (a : Tile) (endAt : Pose) (k : Nat) (s : State Nat)
    (pass : scan a endAt k s) :
    Within rule (use a) s k ∧ (run rule s k).head=endAt := by
  induction k generalizing s with
  | zero =>
    exact ⟨fun i h=>False.elim (by omega),of_decide_eq_true pass⟩
  | succ k ih =>
    simp only [scan, Bool.and_eq_true, bne_iff_ne] at pass
    obtain ⟨inside,heading⟩:=ih (step rule s) pass.2
    refine ⟨?_,heading⟩
    intro i hi
    cases i with
    | zero => exact pass.1
    | succ j => exact inside j (by omega)

theorem play (a : Tile) (i : Nat) (valid : i < if a=.cap then 2 else 3)
    {s : State Nat} {v : Cell} (ready : Same (use a) v (sample a i) s) :
    let t := run rule s (len a i)
    t.head=(output a i).shift v ∧
    (∀ z, use a z → t.tape (add z v)=(sample a (i+1)).tape z) ∧
    (∀ w, (∀ z, use a z → w ≠ add z v) → t.tape w=s.tape w) := by
  obtain ⟨safe,out⟩:=scanSound _ _ _ _ (show scan a (output a i) (len a i) (sample a i) from checked a i valid)
  have q := ready.move safe
  unfold Same at q
  rw [out] at q
  refine ⟨q.1,q.2,?_⟩
  intro w h
  apply (ready.passage safe).unchanged
  rintro ⟨z,hz,eq⟩
  exact h z hz eq

#print axioms checked
#print axioms play
end Gate.Tiles
