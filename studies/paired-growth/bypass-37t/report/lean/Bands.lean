import Entry
/- A tile is the unit square on the left of the incoming directed edge,
   indexed by its bottom left corner. The occupied interior is a rectangle
   of such squares. Its upper and eastern sides require 26 levels. -/
namespace Bands
open West Flow Paint Axis

abbrev Tile := Int × Int
def tile : Pose → Tile
  | (x,y,0) => (x-1,y-1)
  | (x,y,1) => (x-1,y)
  | (x,y,2) => (x,y)
  | (x,y,_) => (x,y-1)

def box (t : Tile) : Prop :=
  -55 ≤ t.1 ∧ t.1 ≤ 75 ∧ -76 ≤ t.2 ∧ t.2 ≤ 74
def inside (p : Pose) := box (tile p)
def height (u v : Int) :=
  max 0 (max (v-46-(if 20 ≤ u+v then 1 else 0)-(if u ≤ v then 1 else 0))
             (u-48-(if 2 ≤ u-v then 1 else 0)))
def level (p : Pose) := height (tile p).1 (tile p).2

def colourBand (i j : Int) := if i=j then 0 else max i j
def band (x y : Int) : Int :=
  if (x+y)%2=0 then colourBand (height (x-1) (y-1)) (height x y)
  else colourBand (height (x-1) y) (height x (y-1))

theorem symBand (i j : Int) : colourBand i j = colourBand j i := by
  unfold colourBand
  split <;> split <;> omega

theorem diag (u v : Int) :
    let a := height (u-1) (v-1)
    let b := height u v
    let c := height (u-1) v
    let d := height u (v-1)
    a ≤ b+1 ∧ b ≤ a+1 ∧ c ≤ d+1 ∧ d ≤ c+1 := by
  dsimp only [height]
  constructor
  · split <;> (repeat' first | omega | split)
  constructor
  · split <;> (repeat' first | omega | split)
  all_goals constructor <;> (repeat' first | omega | split)

variable {p : Pose} {a b : Board} {n : Nat} {l : List Pose}

theorem leftTile (p : Pose) (c : Nat) (h : legal p) (k : left c) :
    tile (nextPose p c) = tile p := by
  rcases p with ⟨x,y,d⟩
  simp only [legal] at h
  have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  unfold left at k
  rcases hd with rfl|rfl|rfl|rfl <;> simp [nextPose,tile,k] <;> omega

theorem oneBand (p : Pose) (c : Nat) (h : legal p) (k : ¬ left c) :
    level (nextPose p c) ≤ level p + 1 ∧
    band p.1 p.2.1 = colourBand (level p) (level (nextPose p c)) := by
  rcases p with ⟨x,y,d⟩
  simp only [legal] at h
  have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  unfold left at k
  have z := diag x y
  rcases hd with rfl|rfl|rfl|rfl
  · have e : (x+y)%2=0 := by omega
    simp [nextPose,tile,level,band,k,e]
    exact z.2.1
  · have e : (x+y)%2≠0 := by omega
    simp [nextPose,tile,level,band,k,e]
    exact z.2.2.2
  · have e : (x+y)%2=0 := by omega
    simp [nextPose,tile,level,band,k,e]
    exact ⟨z.1,symBand _ _⟩
  · have e : (x+y)%2≠0 := by omega
    simp [nextPose,tile,level,band,k,e]
    exact ⟨z.2.2.1,symBand _ _⟩

theorem insideRev (h : legal p) : inside (rev p) ↔ inside p := by
  rcases p with ⟨x,y,d⟩
  simp only [legal] at h
  have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  rcases hd with rfl|rfl|rfl|rfl <;> simp [rev,tile,inside,box] <;> omega

/-- The first step out of a reflection-invariant region must occur before
    the first southbound crossing. No completed return is assumed. -/
theorem upper (s : symm a) (first : ∀ i, 0 < i → i < n+1 → orbit a i ≠ H)
    (prior : ∀ i ≤ n, inside (orbit a i)) (out : ¬ inside (orbit a (n+1))) :
    ∀ i ≤ n, 0 ≤ (orbit a i).2.1 := by
  intro i hi
  apply Int.le_of_not_gt
  intro low
  obtain ⟨k,pos,le,fixed⟩ := crossed low
  have home : orbit a (k+k) = H := by
    rw [midpoint s fixed k (by omega),Nat.sub_self]
    rfl
  have early : n+1 ≤ k+k := by
    apply Nat.le_of_not_gt
    intro after
    exact first _ (by omega) after home
  apply out
  rw [show n+1=k+(n+1-k) by omega,midpoint s fixed _ (by omega)]
  exact (insideRev (admissible a _)).mpr (prior _ (by omega))

theorem exitHeight (h : legal p) (high : 0 ≤ p.2.1) (in0 : inside p)
    (out : ¬ inside (F a p)) : p.1 = -55 ∨ 26 ≤ level p := by
  by_cases t : left (val a p)
  · exact False.elim (out (by unfold inside F;rw [leftTile p _ h t];exact in0))
  rcases p with ⟨x,y,d⟩
  simp only [legal] at h
  have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  unfold left at t
  rcases hd with rfl|rfl|rfl|rfl <;>
    simp [inside,box,F,nextPose,t,tile,level,height] at high in0 out ⊢ <;>
    (repeat' first | omega | split)

def testCell (x y : Int) : Prop := -54 ≤ x ∧ x ≤ 75 ∧ 0 ≤ y ∧ y ≤ 74 ∧ (y ≠ 0 ∨ x%2=0)
theorem innerStep (h : legal p) (high : 0 ≤ p.2.1)
    (before : inside p) (after : inside (F a p)) (t : ¬left (val a p))
    (above : 0 ≤ (F a p).2.1) (rise : level p < level (F a p)) :
    testCell p.1 p.2.1 := by
  rcases p with ⟨x,y,d⟩
  simp only [legal] at h
  have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  unfold left at t
  rcases hd with rfl|rfl|rfl|rfl <;>
    simp [inside,box,F,nextPose,t,tile,testCell,level,height] at high before after above rise ⊢ <;>
    (repeat' first | omega | split)

theorem originLevel (a : Board) : level (orbit a 0) = 0 := by
  simp [orbit,level,tile,height,H] <;> omega

theorem crossLevel {k : Int} (pos : 0 < k) (high : k ≤ level (orbit a n)) :
    ∃ i < n, level (orbit a i) < k ∧ k ≤ level (orbit a (i+1)) := by
  induction n with
  | zero => rw [originLevel] at high;omega
  | succ n ih =>
    by_cases e : k ≤ level (orbit a n)
    · obtain ⟨i,h,z⟩ := ih e
      exact ⟨i,by omega,z⟩
    · exact ⟨n,by omega,Int.lt_of_not_ge e,high⟩

def active (a : Board) (k : Int) :=
    ∃ x y, testCell x y ∧ band x y = k ∧ ¬left (a x y)

theorem required (prior : ∀ i ≤ n, inside (orbit a i))
    (north : ∀ i ≤ n, 0 ≤ (orbit a i).2.1)
    {k : Int} (pos : 0 < k) (high : k ≤ level (orbit a n)) : active a k := by
  obtain ⟨i,hi,below,above⟩ := crossLevel pos high
  have h := admissible a i
  rw [orbit] at above
  have t : ¬left (val a (orbit a i)) := by
    intro step
    unfold level F at above
    rw [leftTile _ _ h step] at above
    exact (Int.not_le_of_gt below) above
  obtain ⟨gap,num⟩ := oneBand _ _ h t
  change level (F a (orbit a i)) ≤ _ at gap
  have cell := innerStep h (north i (by omega)) (prior _ (by omega)) (prior (i+1) hi) t
    (north (i+1) hi) (by omega)
  refine ⟨_,_,cell,?_,t⟩
  rw [num]
  change colourBand (level (orbit a i)) (level (F a (orbit a i))) = k
  unfold colourBand
  split <;> omega

/-- If the first exit of a physical trip is not west, every one of
    the 26 distinct level sets has a right turn in the initial home field. -/
theorem westOrAll (r : Reach a H) (trip : Trip a b p l)
    (len : l.length = n+1) (prior : ∀ i ≤ n, inside (orbit a i))
    (out : ¬inside p) :
    (orbit a n).1 = -55 ∨ ∀ k : Int, 1 ≤ k → k ≤ 26 → active a k := by
  obtain ⟨loc,first,_⟩ := geometry r trip
  rw [len] at loc first
  have gone : ¬ inside (orbit a (n+1)) := by rw [loc];exact out
  have north := upper (atHomeSymmetric r) first prior gone
  rcases exitHeight (admissible a n) (north n (by omega)) (prior n (by omega))
    (a:=a) gone with west|far
  · exact .inl west
  · exact .inr fun _ pos le => required prior north (by omega) (by omega)

#print axioms westOrAll
end Bands
