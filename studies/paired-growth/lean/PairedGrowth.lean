import TurmiteLean.Highways.WordWalker

/-! A conditional first-passage theorem for every literal beginning LRR.
All coordinates are physical cells with north positive. Each segment guards every
departure, leaving the last landing free to make the next expansion. -/
namespace PairedGrowth
open TurmiteLean TurmiteLean.Highways
abbrev Board := Cell → Nat

/-- The first three colours suffice. The suffix can be empty. -/
structure Model where
  d : Int
  suffix : List Rotor

def Model.ant (M : Model) : Word :=
  ⟨.left :: .right :: .right :: M.suffix, by simp⟩

def Model.inc (M : Model) (c : Nat) : Nat :=
  if c = 0 then 1 else if c = 1 then 2 else (c+1)%M.ant.turns.length

theorem Model.inc_eq (M : Model) (c : Nat) : M.inc c = (c+1)%M.ant.turns.length := by
  have h : M.ant.turns.length ≥ 3 := by simp [Model.ant]
  unfold Model.inc
  split
  · subst c; exact (Nat.mod_eq_of_lt (by omega)).symm
  · split
    · subst c; exact (Nat.mod_eq_of_lt (by omega)).symm
    · rfl

def focal : Model := ⟨4, [.right, .right, .left, .left, .left, .left]⟩
def pose (x y : Int) (h : Side) (b : Board) : State := ⟨(x,y), h, b⟩
def put (b : Board) (x y : Int) (v : Nat) : Board :=
  fun q => if q = (x,y) then v else b q

def run (M : Model) (s : State) : Nat → State
  | 0 => s
  | k+1 => step M.ant (run M s k)

variable (M : Model)

theorem run_add (s : State) (i j : Nat) : run M s (i+j) = run M (run M s i) j := by
  induction j with
  | zero => rfl
  | succ _ ih => exact congrArg (step M.ant) ih

def Inside (n : Int) (q : Cell) : Prop :=
  -n-1 ≤ q.1 ∧ q.1 ≤ n-1 ∧ -n ≤ q.2 ∧ q.2 ≤ n

structure Segment (M : Model) (n : Int) (k : Nat) (a b : State) : Prop where
  finish : run M a k = b
  bounded : ∀ i, i < k → Inside n (run M a i).cell
  frame : ∀ q, ¬ Inside n q → b.symbols q = a.symbols q

variable {n x y : Int} {a b c : State} {i j : Nat}

theorem Segment.join {M : Model} (u : Segment M n i a b) (v : Segment M n j b c) :
    Segment M n (i+j) a c where
  finish := by rw [run_add, u.finish, v.finish]
  bounded k hk := by
    by_cases h : k < i
    · exact u.bounded k h
    · rw [show k = i + (k-i) by omega, run_add, u.finish]
      exact v.bounded _ (by omega)
  frame q h := (v.frame q h).trans (u.frame q h)

theorem single {b : Board} {h : Side} {d : Nat} {p : Cell} {g : Side}
    (safe : Inside n (x,y)) (rd : b (x,y) = d)
    (hd : Parity.turn (M.ant.turns[d]?.getD .left) h = g)
    (dest : neighbour (x,y) g = p) :
    Segment M n 1 (pose x y h b) (pose p.1 p.2 g (put b x y (M.inc d))) := by
  constructor
  · simp only [run, step, pose, State.read, rd, hd, dest, Model.inc_eq]
    rfl
  · intro k hk
    have : k = 0 := by omega
    subst k
    exact safe
  · intro q hq
    have he : q ≠ (x,y) := by rintro rfl; exact hq safe
    simp [pose, put, he]

-- The entry field is specified only on cells read on the crossing.
structure Ready (M : Model) (n : Int) (b : Board) : Prop where
  top : ∀ z, -n-1 ≤ z → z ≤ n-2*M.d → b (z,n) = 0
  below : ∀ z, -n ≤ z → z ≤ n-2*M.d-1 → b (z,n-1) = if z = n-2*M.d-1 then 2 else 1
  edge : ∀ z, -n ≤ z → z ≤ n-1 → b (-n-1,z) = 0
  inner : ∀ z, -n ≤ z → z ≤ n-2 → b (-n,z) = 1

structure Across (M : Model) (n x : Int) (b : Board) : Prop where
  top : ∀ z, -n-1 ≤ z → z ≤ n-2*M.d → b (z,n) = if z ≤ x then 0 else 1
  below : ∀ z, -n ≤ z → z < x → b (z,n-1) = if z = n-2*M.d-1 then 2 else 1
  corner : x = -n → b (-n,n-1) = 2
  edge : ∀ z, -n ≤ z → z ≤ n-1 → b (-n-1,z) = 0
  inner : ∀ z, -n ≤ z → z ≤ n-2 → b (-n,z) = 1

structure Down (M : Model) (n y : Int) (b : Board) : Prop where
  top : ∀ z, -n-1 ≤ z → z ≤ n-2*M.d → b (z,n) = 1
  edge : ∀ z, -n ≤ z → z ≤ n-1 → b (-n-1,z) = if z ≤ y then 0 else 1
  inner : ∀ z, -n ≤ z → z ≤ y → b (-n,z) = 1

macro "box" : tactic => `(tactic| (unfold Inside; dsimp; omega))
macro "point" : tactic => `(tactic| (apply Prod.ext <;> simp [neighbour] <;> omega))
macro "cell" e:ident : tactic => `(tactic| (
  simp only [put, Prod.mk.injEq, and_true, true_and]
  rw [$e:term]
  repeat' first | rfl | omega | split))

theorem across_block {b : Board} (hn : 1 ≤ M.d ∧ M.d < n ∧ n ≥ 10) (lo : -n+2 ≤ x) (hi : x ≤ n-2*M.d)
    (a : Across M n x b) :
    ∃ b', Segment M n 4 (pose x n .north b) (pose (x-2) n .north b') ∧ Across M n (x-2) b' := by
  have first := a.top x (by omega) hi
  rw [ite_eq_left (by omega)] at first
  have u := single M (n:=n) (h:=.north) (g:=.west) (p:=(x-1,n)) (by box) first rfl rfl
  let b1 := put b x n 1
  have second : b1 (x-1,n) = 0 := by
    have e := a.top (x-1) (by omega) (by omega)
    unfold b1
    cell e
  have v := single M (n:=n) (h:=.west) (g:=.south) (p:=(x-1,n-1)) (by box) second rfl rfl
  let b2 := put b1 (x-1) n 1
  have third : b2 (x-1,n-1) = if x-1 = n-2*M.d-1 then 2 else 1 := by
    have e := a.below (x-1) (by omega) (by omega)
    unfold b2 b1
    cell e
  have tr : ∃ d, b2 (x-1,n-1) = d ∧ (d=1 ∨ d=2) := by
    rw [third]; split <;> simp
  obtain ⟨d,rd,hd⟩ := tr
  have w := single M (n:=n) (h:=.south) (g:=.west) (p:=(x-2,n-1)) (by box) rd
    (by rcases hd with rfl|rfl <;> rfl) (by point)
  let b3 := put b2 (x-1) (n-1) (M.inc d)
  have fourth : b3 (x-2,n-1) = 1 := by
    have e := a.below (x-2) (by omega) (by omega)
    rw [ite_eq_right (by omega)] at e
    unfold b3 b2 b1
    cell e
  have z := single M (n:=n) (h:=.west) (g:=.north) (p:=(x-2,n)) (by box) fourth rfl (by point)
  refine ⟨put b3 (x-2) (n-1) 2, ((u.join v).join w).join z, ?_⟩
  constructor
  · intro q l r
    have e := a.top q l r
    unfold b3 b2 b1
    cell e
  · intro q l r
    have e := a.below q l (by omega)
    unfold b3 b2 b1
    cell e
  · intro he; rw [he]; simp [put]
  · intro q l r
    have e := a.edge q l r
    unfold b3 b2 b1
    cell e
  · intro q l r
    have e := a.inner q l r
    unfold b3 b2 b1
    cell e

theorem emptySegment (n : Int) (a : State) : Segment M n 0 a a :=
  ⟨rfl, by intro i h; omega, by intro q _; rfl⟩

theorem across (hn : 1 ≤ M.d ∧ M.d < n ∧ n ≥ 10) (k : Nat) {x : Int} {b : Board}
    (fromLeft : x = -n + 2*k) (hi : x ≤ n-2*M.d) (a : Across M n x b) :
    ∃ b', Segment M n (4*k) (pose x n .north b) (pose (-n) n .north b') ∧ Across M n (-n) b' := by
  induction k generalizing x b with
  | zero =>
    have hx : x = -n := by omega
    rw [hx] at a ⊢
    exact ⟨b,emptySegment M ..,a⟩
  | succ k ih =>
    obtain ⟨m,u,h⟩ := across_block M hn (by omega : -n+2 ≤ x) hi a
    obtain ⟨z,v,hz⟩ := ih (x:=x-2) (by omega) (by omega) h
    rw [show 4*(k+1) = 4+4*k by omega]
    exact ⟨z,u.join v,hz⟩

theorem corner {b : Board} (hn : 1 ≤ M.d ∧ M.d < n ∧ n ≥ 10) (a : Across M n (-n) b) :
    ∃ b', Segment M n 4 (pose (-n) n .north b) (pose (-n) (n-2) .south b') ∧
      Down M n (n-2) b' := by
  have first := a.top (-n) (by omega) (by omega)
  rw [ite_eq_left (by omega)] at first
  have u := single M (n:=n) (h:=.north) (g:=.west) (p:=(-n-1,n)) (by box) first rfl rfl
  let b1 := put b (-n) n 1
  have second : b1 (-n-1,n) = 0 := by
    have e := a.top (-n-1) (by omega) (by omega)
    unfold b1
    cell e
  have v := single M (n:=n) (h:=.west) (g:=.south) (p:=(-n-1,n-1)) (by box) second rfl rfl
  let b2 := put b1 (-n-1) n 1
  have third : b2 (-n-1,n-1) = 0 := by
    have e := a.edge (n-1) (by omega) (by omega)
    unfold b2 b1
    cell e
  have w := single M (n:=n) (h:=.south) (g:=.east) (p:=(-n,n-1)) (by box) third rfl (by point)
  let b3 := put b2 (-n-1) (n-1) 1
  have fourth : b3 (-n,n-1) = 2 := by
    have e := a.corner rfl
    unfold b3 b2 b1
    cell e
  have z := single M (n:=n) (h:=.east) (g:=.south) (p:=(-n,n-2)) (by box) fourth rfl (by point)
  refine ⟨put b3 (-n) (n-1) (M.inc 2), ((u.join v).join w).join z, ?_⟩
  constructor
  · intro q l r
    have e := a.top q l r
    unfold b3 b2 b1
    cell e
  · intro q l r
    have e := a.edge q l r
    unfold b3 b2 b1
    cell e
  · intro q l r
    have e := a.inner q l r
    unfold b3 b2 b1
    cell e

theorem down_block {b : Board} (hn : 1 ≤ M.d ∧ M.d < n ∧ n ≥ 10) (lo : -n+2 ≤ y) (hi : y ≤ n-2)
    (a : Down M n y b) :
    ∃ b', Segment M n 4 (pose (-n) y .south b) (pose (-n) (y-2) .south b') ∧ Down M n (y-2) b' := by
  have first := a.inner y (by omega) (by omega)
  have u := single M (n:=n) (h:=.south) (g:=.west) (p:=(-n-1,y)) (by box) first rfl rfl
  let b1 := put b (-n) y 2
  have second : b1 (-n-1,y) = 0 := by
    have e := a.edge y (by omega) (by omega)
    unfold b1
    cell e
  have v := single M (n:=n) (h:=.west) (g:=.south) (p:=(-n-1,y-1)) (by box) second rfl rfl
  let b2 := put b1 (-n-1) y 1
  have third : b2 (-n-1,y-1) = 0 := by
    have e := a.edge (y-1) (by omega) (by omega)
    unfold b2 b1
    cell e
  have w := single M (n:=n) (h:=.south) (g:=.east) (p:=(-n,y-1)) (by box) third rfl (by point)
  let b3 := put b2 (-n-1) (y-1) 1
  have fourth : b3 (-n,y-1) = 1 := by
    have e := a.inner (y-1) (by omega) (by omega)
    unfold b3 b2 b1
    cell e
  have z := single M (n:=n) (h:=.east) (g:=.south) (p:=(-n,y-2)) (by box) fourth rfl (by point)
  refine ⟨put b3 (-n) (y-1) 2, ((u.join v).join w).join z, ?_⟩
  constructor
  · intro q l r
    have e := a.top q l r
    unfold b3 b2 b1
    cell e
  · intro q l r
    have e := a.edge q l r
    unfold b3 b2 b1
    cell e
  · intro q l r
    have e := a.inner q l (by omega)
    unfold b3 b2 b1
    cell e

theorem down (hn : 1 ≤ M.d ∧ M.d < n ∧ n ≥ 10) (k : Nat) {y : Int} {b : Board}
    (fromBottom : y = -n + 2*k) (hi : y ≤ n-2) (a : Down M n y b) :
    ∃ b', Segment M n (4*k) (pose (-n) y .south b) (pose (-n) (-n) .south b') ∧ Down M n (-n) b' := by
  induction k generalizing y b with
  | zero =>
    have hy : y = -n := by omega
    rw [hy] at a ⊢
    exact ⟨b,emptySegment M ..,a⟩
  | succ k ih =>
    obtain ⟨m,u,h⟩ := down_block M hn (by omega : -n+2 ≤ y) hi a
    obtain ⟨z,v,hz⟩ := ih (y:=y-2) (by omega) (by omega) h
    rw [show 4*(k+1) = 4+4*k by omega]
    exact ⟨z,u.join v,hz⟩

/-- The two sides of the next crossing laid down by this one. -/
structure Rim (M : Model) (n : Int) (b : Board) : Prop where
  top : ∀ z, -n-1 ≤ z → z ≤ n-2*M.d → b (z,n) = 1
  edge : ∀ z, -n ≤ z → z ≤ n → b (-n-1,z) = 1

theorem last_two {b : Board} (hn : 1 ≤ M.d ∧ M.d < n ∧ n ≥ 10) (a : Down M n (-n) b) :
    ∃ b', Segment M n 2 (pose (-n) (-n) .south b) (pose (-n-1) (-n-1) .south b') ∧
      Rim M n b' := by
  have first := a.inner (-n) (by omega) (by omega)
  have u := single M (n:=n) (h:=.south) (g:=.west) (p:=(-n-1,-n)) (by box) first rfl rfl
  let b1 := put b (-n) (-n) 2
  have second : b1 (-n-1,-n) = 0 := by
    have e := a.edge (-n) (by omega) (by omega)
    unfold b1
    cell e
  have v := single M (n:=n) (h:=.west) (g:=.south) (p:=(-n-1,-n-1)) (by box) second rfl rfl
  refine ⟨put b1 (-n-1) (-n) 1, u.join v, ?_⟩
  constructor
  · intro q l r
    have e := a.top q l r
    unfold b1
    cell e
  · intro q l r
    by_cases eq : q = n
    · subst q
      have e := a.top (-n-1) (by omega) (by omega)
      unfold b1
      cell e
    · have e := a.edge q l (by omega)
      unfold b1
      cell e

def duration (M : Model) (n : Int) := (4*(2*n+1)-4*M.d-2).toNat

/-- Late entry is a hypothesis. Every subsequent read and move follows from the four field intervals. -/
theorem crossing {b : Board} (hn : 1 ≤ M.d ∧ M.d < n ∧ n ≥ 10) (hb : Ready M n b) :
    ∃ z, Segment M n (duration M n) (pose (n-2*M.d) n .north b)
      (pose (-n-1) (-n-1) .south z) ∧ Rim M n z := by
  have init : Across M n (n-2*M.d) b := by
    refine ⟨?_,?_,?_,hb.edge,hb.inner⟩
    · intro q l r
      rw [hb.top q l r, ite_eq_left r]
    · intro q l r
      exact hb.below q l (by omega)
    · intro impossible
      omega
  obtain ⟨m,A,hm⟩ := across M hn (n-M.d).toNat (x:=n-2*M.d) (by omega) (by omega) init
  obtain ⟨v,B,hv⟩ := corner M hn hm
  obtain ⟨p,C,hp⟩ := down M hn (n-1).toNat (y:=n-2) (by omega) (by omega) hv
  obtain ⟨z,D,hz⟩ := last_two M hn hp
  have len : duration M n = 4*(n-M.d).toNat + 4 + 4*(n-1).toNat + 2 := by
    unfold duration
    omega
  rw [len]
  exact ⟨z,((A.join B).join C).join D,hz⟩

/-- Span at most k cells on both axes, using inclusive cell counts. -/
def Fits (k : Int) (seen : Cell → Prop) : Prop :=
  ∀ p q, seen p → seen q → p.1-q.1 < k ∧ p.2-q.2 < k

def Through (M : Model) (seen : Cell → Prop) (a : State) (t : Nat) (p : Cell) : Prop :=
  seen p ∨ ∃ i, i ≤ t ∧ (run M a i).cell = p

/-- If the present visited set already spans from -n to n vertically, the first
growth beyond side 2n+1 occurs at the final landing, giving exactly 2n+2. -/
theorem first_growth {b : Board} (hn : 1 ≤ M.d ∧ M.d < n ∧ n ≥ 10) (hb : Ready M n b)
    (seen : Cell → Prop) (bound : ∀ q, seen q → Inside n q)
    (bottom : ∃ x, seen (x,-n)) :
    let a := pose (n-2*M.d) n .north b
    (∀ t, t < duration M n → Fits (2*n+1) (Through M seen a t) ∧
       ¬ Fits (2*n) (Through M seen a t)) ∧
    Fits (2*n+2) (Through M seen a (duration M n)) ∧
    ¬ Fits (2*n+1) (Through M seen a (duration M n)) := by
  obtain ⟨z,hz,_⟩ := crossing M hn hb
  let a := pose (n-2*M.d) n .north b
  have bounded : ∀ t, t < duration M n → ∀ q, Through M seen a t q → Inside n q := by
    intro t ht q h
    rcases h with h | ⟨i,hi,rfl⟩
    · exact bound q h
    · exact hz.bounded _ (by omega)
  have top : ∀ t, Through M seen a t (n-2*M.d,n) :=
    fun _ => Or.inr ⟨0,Nat.zero_le _,rfl⟩
  have landing : (run M a (duration M n)).cell = (-n-1,-n-1) :=
    congrArg State.cell hz.finish
  have full : ∀ q, Through M seen a (duration M n) q → Inside n q ∨ q = (-n-1,-n-1) := by
    intro q h
    rcases h with h | ⟨i,hi,rfl⟩
    · exact Or.inl (bound q h)
    · by_cases e : i = duration M n
      · exact Or.inr (by rw [e,landing])
      · exact Or.inl (hz.bounded _ (by omega))
  constructor
  · intro t ht
    constructor
    · intro p q hp hq
      have r := bounded t ht p hp
      have s := bounded t ht q hq
      unfold Inside at r s
      omega
    · intro small
      obtain ⟨x,hx⟩ := bottom
      have h := (small _ _ (top t) (Or.inl hx)).2
      dsimp at h
      omega
  · constructor
    · intro p q hp hq
      rcases full p hp with h|rfl <;> rcases full q hq with g|rfl <;>
        simp only [Inside] at * <;> omega
    · intro small
      have h := (small _ _ (top _) (Or.inr ⟨duration M n,Nat.le_refl _,landing⟩)).2
      dsimp at h
      omega

/-- A blank exterior is needed for transfer, but not for the movement theorem. -/
def Exterior (n : Int) (b : Board) := ∀ q, ¬ Inside n q → b q = 0

/-- Cells read in the next crossing. The waiting trajectory may also write anywhere
outside this set. Only the net changes on this set enter the theorem. -/
def Strip (M : Model) (n : Int) (p : Cell) : Prop :=
  (p.2 = n ∧ -n-1 ≤ p.1 ∧ p.1 ≤ n-2*M.d) ∨
  (p.2 = n-1 ∧ -n ≤ p.1 ∧ p.1 ≤ n-2*M.d-1) ∨
  (p.1 = -n-1 ∧ -n ≤ p.2 ∧ p.2 ≤ n-1) ∨
  (p.1 = -n ∧ -n ≤ p.2 ∧ p.2 ≤ n-2)

def key (M : Model) (n : Int) (q : Cell) : Prop :=
  q = (-n-1,-n-1) ∨ q = (n-2*M.d,n)

instance (M : Model) (n : Int) (q : Cell) : Decidable (key M n q) := by unfold key; infer_instance

def TwoIncrements (M : Model) (n : Int) (z w : Board) : Prop :=
  ∀ q, Strip M (n+1) q → w q = if key M n q then (z q+1)%M.ant.turns.length else z q

/-- The corner and top entry will each need exactly one increment. -/
structure Prepared (M : Model) (n : Int) (z : Board) : Prop where
  rim : Rim M n z
  free : Exterior n z
  bottom : z (-n-1,-n-1) = 0
  upper : z (n-2*M.d,n) = 1

theorem preparation {b : Board} (hn : 1 ≤ M.d ∧ M.d < n ∧ n ≥ 10) (hb : Ready M n b) (outside : Exterior n b) :
    ∃ z, Segment M n (duration M n) (pose (n-2*M.d) n .north b)
      (pose (-n-1) (-n-1) .south z) ∧ Prepared M n z := by
  obtain ⟨z,seg,rim⟩ := crossing M hn hb
  have ext : Exterior n z := by
    intro q hq
    exact (seg.frame q hq).trans (outside q hq)
  exact ⟨z,seg,rim,ext,ext _ (by simp [Inside]; omega),rim.top _ (by omega) (by omega)⟩

theorem transfer {z w : Board} (hn : 1 ≤ M.d ∧ M.d < n ∧ n ≥ 10) (hz : Prepared M n z)
    (waited : TwoIncrements M n z w) : Ready M (n+1) w := by
  constructor
  · intro q lo hi
    rw [waited _ (by unfold Strip; left; dsimp; omega),
        hz.free _ (by unfold Inside; dsimp; omega)]
    simp [key] <;> omega
  · intro q lo hi
    rw [waited _ (by unfold Strip; right; left; dsimp; omega)]
    rw [show n+1-1=n by omega, hz.rim.top q (by omega) (by omega)]
    simp [key]
    repeat' first | rfl | omega | split
  · intro q lo hi
    rw [waited _ (by unfold Strip; right; right; left; dsimp; omega),
        hz.free _ (by unfold Inside; dsimp; omega)]
    simp [key] <;> omega
  · intro q lo hi
    rw [waited _ (by unfold Strip; right; right; right; dsimp; omega)]
    rw [show -(n+1) = -n-1 by omega]
    by_cases e : q = -n-1
    · subst q
      rw [hz.bottom, ite_eq_left (by exact Or.inl rfl)]
      exact (M.inc_eq 0).symm
    · rw [hz.rim.edge q (by omega) (by omega), ite_eq_right (by simp [key]; omega)]

/-- The next actual crossing follows once the head returns to its prescribed
pose with the two net increments on the next strip. No bound on return time. -/
theorem next_crossing {b : Board} (hn : 1 ≤ M.d ∧ M.d < n ∧ n ≥ 10) (hb : Ready M n b)
    (outside : Exterior n b) :
    ∃ z, Segment M n (duration M n) (pose (n-2*M.d) n .north b)
      (pose (-n-1) (-n-1) .south z) ∧
      ∀ w, TwoIncrements M n z w →
      ∃ v, Segment M (n+1) (duration M (n+1)) (pose (n+1-2*M.d) (n+1) .north w)
        (pose (-(n+1)-1) (-(n+1)-1) .south v) ∧ Rim M (n+1) v := by
  obtain ⟨z,s,hz⟩ := preparation M hn hb outside
  exact ⟨z,s,fun _ hw => crossing M (by omega) (transfer M hn hz hw)⟩

/-- The waiting interval counts departures M at offsets 0 through k−1. -/
def departures (M : Model) (s : State) (q : Cell) : Nat → Nat
  | 0 => 0
  | k+1 => departures M s q k + if (run M s k).cell = q then 1 else 0

theorem wait_symbol (s : State) (q : Cell) (k : Nat) :
    (run M s k).symbols q =
    if departures M s q k = 0 then s.symbols q else (s.symbols q + departures M s q k) % M.ant.turns.length := by
  induction k with
  | zero => simp [run, departures]
  | succ k ih =>
    rw [run, departures]
    by_cases e : (run M s k).cell = q
    · simp only [step, State.read, e, ↓reduceIte, ih]
      change ((_ + 1) % M.ant.turns.length) = _
      rw [ite_eq_right (by omega : departures M s q k + 1 ≠ 0)]
      by_cases u : departures M s q k = 0
      · simp [u]
      · rw [ite_eq_right u, Nat.mod_add_mod, Nat.add_assoc]
    · have f : q ≠ (run M s k).cell := Ne.symm e
      simp only [step, e, f, ↓reduceIte, Nat.add_zero]
      exact ih

/-- A sufficient count condition on the actual waiting trajectory. -/
theorem actual_wait (s : State) (k : Nat) (n : Int)
    (counts : ∀ q, Strip M (n+1) q → departures M s q k = if key M n q then 1 else 0) :
    TwoIncrements M n s.symbols (run M s k).symbols := by
  intro q mem
  rw [wait_symbol, counts q mem]
  by_cases e : key M n q <;> simp [e]

theorem return_then_cross {z : Board} (hn : 1 ≤ M.d ∧ M.d < n ∧ n ≥ 10) (hz : Prepared M n z)
    (k : Nat)
    (counts : ∀ q, Strip M (n+1) q →
      departures M (pose (-n-1) (-n-1) .south z) q k = if key M n q then 1 else 0)
    (position : (run M (pose (-n-1) (-n-1) .south z) k).cell = (n+1-2*M.d,n+1))
    (heading : (run M (pose (-n-1) (-n-1) .south z) k).heading = .north) :
    ∃ v, Segment M (n+1) (duration M (n+1)) (run M (pose (-n-1) (-n-1) .south z) k)
      (pose (-(n+1)-1) (-(n+1)-1) .south v) ∧ Rim M (n+1) v := by
  let w := run M (pose (-n-1) (-n-1) .south z) k
  have ready : Ready M (n+1) w.symbols := transfer M hn hz (actual_wait M _ _ _ counts)
  have h : w = pose (n+1-2*M.d) (n+1) .north w.symbols := by
    change w.cell = _ at position
    change w.heading = _ at heading
    simp only [pose, ← position, ← heading]
  change ∃ v, Segment M (n+1) (duration M (n+1)) w _ ∧ Rim M (n+1) v
  rw [h]
  exact crossing M (by omega) ready


/-- The nine-colour case in the atlas coordinate convention. -/
theorem focal_crossing {b : Board} (hn : n ≥ 10) (hb : Ready focal n b) :
    ∃ z, Segment focal n (4*(2*n+1)-18).toNat (pose (n-8) n .north b)
      (pose (-n-1) (-n-1) .south z) ∧ Rim focal n z := by
  have hd : focal.d = 4 := rfl
  have hc := crossing focal (n:=n) (by omega) hb
  unfold duration at hc
  rw [hd, show 4*(2*n+1)-4*4-2 = 4*(2*n+1)-18 by omega] at hc
  exact hc

theorem test_127 {b : Board} (hb : Ready focal 63 b) :
    ∃ z, Segment focal 63 490 (pose 55 63 .north b)
      (pose (-64) (-64) .south z) ∧ Rim focal 63 z :=
  focal_crossing (by decide) hb

/-- The ten-colour LRRRRLLLLL in its observed later regime. -/
def longer : Model := ⟨10, [.right, .right, .left, .left, .left, .left, .left]⟩

theorem test_147 {b : Board} (hb : Ready longer 73 b) :
    ∃ z, Segment longer 73 546 (pose 53 73 .north b)
      (pose (-74) (-74) .south z) ∧ Rim longer 73 z :=
  crossing longer (by decide) hb

end PairedGrowth
