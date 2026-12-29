import Init
/- A block of two adjacent rows. true denotes the upper row, E the outward
direction. Only the outgoing turns used below are included. The rule reads
0 as left and 1,2 as right. All writes represented are increments by one
before any possible wrap. For an LRR word of length three read tape counts
modulo three. No site with three writes is queried by these proofs. -/
namespace Wave
abbrev Grid := Int → Bool → Nat
inductive Pose where
  | halt
  | enter (x : Int) | out (x : Int) | upper (x : Int) | east (x : Int)
  | down (x : Int) | west (x : Int) | inward (x : Int) | leave (x : Int)
open Pose

def put (g : Grid) (x : Int) (r : Bool) : Grid :=
  fun y s => if x=y ∧ r=s then g y s+1 else g y s

/-- enter is north on lower row, upper is north on upper row, leave is north
one row beyond. out and west are on the lower row, east and inward on the
upper. down is south on the lower row. -/
def tick (g : Grid) (p : Pose) : Grid × Pose :=
  let turn (x : Int) (r : Bool) (l k : Pose) :=
    (put g x r, match g x r with | 0 => l | 1 | 2 => k | _ => halt)
  match p with
  | enter x => turn x false halt (out (x+1))
  | out x => turn x false (upper x) halt
  | upper x => turn x true (inward (x-1)) (east (x+1))
  | east x => turn x true halt (down x)
  | down x => turn x false (out (x+1)) (west (x-1))
  | west x => turn x false halt (upper x)
  | inward x => turn x true (down x) (leave x)
  | halt | leave _ => (g,p)

def run : Nat → Grid → Pose → Grid × Pose
 | 0,g,p => (g,p)
 | n+1,g,p => let u := tick g p; run n u.1 u.2

def Goes (g : Grid) (p : Pose) (n : Nat) (f : Grid) (q : Pose) :=
  run n g p = (f,q)

theorem cat {g f k : Grid} {p q s : Pose} {m n : Nat}
    (a : Goes g p m f q) (b : Goes f q n k s) : Goes g p (m+n) k s := by
  induction m generalizing g p with
  | zero =>
    simp [Goes,run] at a
    obtain ⟨rfl,rfl⟩ := a
    simpa using b
  | succ m ih =>
    unfold Goes at *
    rw [Nat.succ_add,run]
    apply ih
    exact a

def both (g : Grid) (x : Int) : Grid := put (put g x false) x true

theorem first (g : Grid) (x : Int) (h : g x false = 1) :
    Goes g (enter x) 1 (put g x false) (out (x+1)) := by
  simp [Goes, run, tick, h]

theorem last (g : Grid) (x : Int) (h : g x true = 1 ∨ g x true = 2) :
    Goes g (inward x) 1 (put g x true) (leave x) := by
  rcases h with h | h <;> simp [Goes, run, tick, h]

theorem cap (g : Grid) (x : Int) (lo : g (x+1) false = 0)
    (hi : g (x+1) true = 0) :
    Goes g (out (x+1)) 2 (both g (x+1)) (inward x) := by
  simp [Goes, run, tick, lo, hi, both, put]

theorem up2 (g : Grid) (x : Int) (h : ∀ i, x < i → i ≤ x+2 →
      g i false = 0 ∧ g i true = 1) :
    Goes g (out (x+1)) 4 (both (both g (x+1)) (x+2)) (out (x+2+1)) := by
  obtain ⟨a,b⟩ := h (x+1) (by omega) (by omega)
  obtain ⟨c,d⟩ := h (x+2) (by omega) (by omega)
  have ne : x+1 ≠ x+2 := by omega
  simp [Goes,run,tick,put,a,b,c,d, ne, show x+1+1=x+2 by omega]
  funext i r
  by_cases h1 : x+1=i <;> by_cases h2 : x+2=i <;> cases r <;>
    simp [both,put,h1,h2]

theorem down2 (g : Grid) (x : Int) (h : ∀ i, x < i → i ≤ x+2 →
      (g i false = 1 ∨ g i false = 2) ∧ g i true = 0) :
    Goes g (inward (x+2)) 4 (both (both g (x+2)) (x+1)) (inward x) := by
  obtain ⟨a,b⟩ := h (x+1) (by omega) (by omega)
  obtain ⟨c,d⟩ := h (x+2) (by omega) (by omega)
  have ne : x+2 ≠ x+1 := by omega
  rcases a with a|a <;> rcases c with c|c <;>
    simp [Goes,run,tick,put,a,b,c,d, ne, show x+2-1=x+1 by omega] <;>
    funext i r <;> cases r <;> simp [both,put]


def Inc (g f : Grid) (x y : Int) :=
  ∀ i r, f i r = if x<i ∧ i≤y then g i r + 1 else g i r

theorem both_eq (g : Grid) (i j : Int) (r : Bool) :
    both g i j r = if i=j then g j r+1 else g j r := by
  cases r <;> simp [both,put]

theorem up (g : Grid) (x : Int) (n : Nat)
    (h : ∀ i, x<i → i≤x+2*n → g i false=0 ∧ g i true=1) :
    ∃ f, Goes g (out (x+1)) (4*n) f (out (x+2*n+1)) ∧ Inc g f x (x+2*n) := by
  induction n with
  | zero =>
    refine ⟨g,by simp [Goes,run],?_⟩
    intro i r
    rw [ite_eq_right (by omega)]
  | succ n ih =>
    obtain ⟨f,hf,u⟩ := ih (fun i a b => h i a (by omega))
    let y := x+2*(n:Int)
    have k := up2 f y (by
      intro i a b
      have nn : ¬(x<i ∧ i≤x+2*n) := by dsimp [y] at *;omega
      rw [u,u,ite_eq_right nn,ite_eq_right nn]
      exact h i (by dsimp [y] at *;omega) (by dsimp [y] at *;omega))
    have e : x+2*(↑(n+1 : Nat) : Int)=y+2 := by dsimp [y];omega
    rw [e,Nat.mul_succ]
    refine ⟨_,cat hf k,?_⟩
    intro i r
    rw [both_eq,both_eq,u]
    dsimp [y]
    split <;> split <;> split <;> split <;> omega

theorem downRun (g : Grid) (x : Int) (n : Nat)
    (h : ∀ i, x<i → i≤x+2*n → (g i false=1 ∨ g i false=2) ∧ g i true=0) :
    ∃ f, Goes g (inward (x+2*n)) (4*n) f (inward x) ∧ Inc g f x (x+2*n) := by
  induction n generalizing g with
  | zero =>
    refine ⟨g,by simp [Goes,run],?_⟩
    intro i r
    rw [ite_eq_right (by omega)]
  | succ n ih =>
    let y := x+2*(n:Int)
    have e : x+2*(↑(n+1 : Nat) : Int)=y+2 := by dsimp [y];omega
    rw [e, Nat.mul_succ, Nat.add_comm (4*n)]
    have k := down2 g y (fun i a b => h i (by dsimp [y] at *;omega) (by omega))
    obtain ⟨f,hf,u⟩ := ih (both (both g (y+2)) (y+1)) (by
      intro i a b
      have a1 : y+1 ≠ i := by dsimp [y];omega
      have a2 : y+2 ≠ i := by dsimp [y];omega
      simpa [both_eq,a1,a2] using h i a (by omega))
    refine ⟨_,cat k hf,?_⟩
    intro i r
    rw [u,both_eq,both_eq]
    dsimp [y]
    split <;> split <;> split <;> split <;> omega


/-- The two old tips and the vertical wall between them are on colour 1.
All sites ahead in the two rows are 0. -/
structure Ready (g : Grid) (a b : Int) : Prop where
  lo : g a false = 1
  hi : g b true = 1
  bot : ∀ i, b<i → i≤a → g i false=1
  top : ∀ i, a<i → i≤b → g i true=1
  vacant : ∀ i, a<i → g i false=0
  blank : ∀ i, b<i → g i true=0

def Fresh (f : Grid) (r : Bool) (a m : Int) :=
  ∀ i, a<i → f i r = if i ≤ m then 1 else 0

theorem tile (g : Grid) (a b : Int) (n : Nat)
    (par : max a b - min a b = 2*n) (h : Ready g a b) :
    ∃ f, Goes g (enter a) (4*n+4) f (leave b) ∧
         Fresh f false a (max a b+1) ∧ Fresh f true b (max a b+1) := by
  have f0 := first g a h.lo
  rcases (show a≤b ∨ b≤a by omega) with ab|ba
  · rw [Int.max_eq_right ab, Int.min_eq_left ab] at par
    rw [Int.max_eq_right ab]
    obtain ⟨k,hk,ik⟩ := up (put g a false) a n (by
      intro i s t
      simp [put,show a≠i by omega,h.vacant i s,h.top i s (by omega)])
    have en : a+2*(n:Int)=b := by omega
    rw [en] at hk ik
    have cp := cap k b (by
      rw [ik,ite_eq_right (by omega)]
      simp [put,show a≠b+1 by omega,h.vacant (b+1) (by omega)])
      (by rw [ik,ite_eq_right (by omega)];simp [put,h.blank (b+1) (by omega)])
    have fin := last (both k (b+1)) b (by
      rw [both_eq,ite_eq_right (by omega),ik]
      simp [put,h.hi]
      omega)
    have u := cat (cat (cat f0 hk) cp) fin
    rw [show 1+4*n+2+1 = 4*n+4 by omega] at u
    refine ⟨_,u,?_,?_⟩
    · intro i p
      simp only [put,Bool.true_eq_false,and_false,ite_false]
      rw [both_eq,ik]
      simp [put,show a≠i by omega,h.vacant i p,p]
      split <;> split <;> split <;> omega
    · intro i p
      rw [show put (both k (b+1)) b true i true = both k (b+1) i true by
        simp [put,show b≠i by omega],both_eq,ik,ite_eq_right (by omega : ¬(a<i ∧ i≤b))]
      simp [put,h.blank i p]
      split <;> split <;> omega
  · rw [Int.max_eq_left ba, Int.min_eq_right ba] at par
    rw [Int.max_eq_left ba]
    have cp := cap (put g a false) a
      (by simp [put,show a≠a+1 by omega,h.vacant (a+1) (by omega)])
      (by simp [put,h.blank (a+1) (by omega)])
    obtain ⟨k,hk,ik⟩ := downRun (both (put g a false) (a+1)) b n (by
      intro i s t
      have p := h.bot i s (by omega)
      simp [both_eq,show a+1≠i by omega,put,p,h.blank i s]
      by_cases eq : a=i <;> simp [eq])
    rw [show b+2*(n:Int)=a by omega] at hk ik
    have fin := last k b (by
      left
      rw [ik,ite_eq_right (by omega),both_eq,ite_eq_right (by omega)]
      simp [put,h.hi])
    have u := cat (cat (cat f0 cp) hk) fin
    rw [show 1+2+4*n+1 = 4*n+4 by omega] at u
    refine ⟨_,u,?_,?_⟩
    · intro i p
      simp only [put,Bool.true_eq_false,and_false,ite_false]
      rw [ik,ite_eq_right (by omega),both_eq]
      simp [put,show a≠i by omega,h.vacant i p]
      split <;> split <;> omega
    · intro i p
      rw [show put k b true i true = k i true by simp [put,show b≠i by omega],ik,both_eq]
      simp [put,h.blank i p,p]
      split <;> split <;> split <;> omega


/-- After two adjacent tiles the old shared height b is the bottom
of both new walls. Take the upper row from the left tile and the lower
row from the right tile. -/
def join (g f : Grid) : Grid := fun i r => if r then f i false else g i true

def crest (a b : Int) := max a b + 1

theorem stitch {g f : Grid} {a b c : Int}
    (l : Fresh g true b (crest a b)) (r : Fresh f false b (crest b c)) :
    Ready (join g f) (crest a b) (crest b c) := by
  have u : b < crest a b := by unfold crest;omega
  have v : b < crest b c := by unfold crest;omega
  constructor
  · change g _ true = 1
    rw [l _ u,ite_eq_left (by omega)]
  · change f _ false = 1
    rw [r _ v,ite_eq_left (by omega)]
  · intro i h k
    exact (l i (by omega)).trans (ite_eq_left k)
  · intro i h k
    exact (r i (by omega)).trans (ite_eq_left k)
  · intro i h
    exact (l i (by omega)).trans (ite_eq_right (by omega))
  · intro i h
    exact (r i (by omega)).trans (ite_eq_right (by omega))

theorem commonParity {a b c : Int} (ab : a%2=b%2) (bc : b%2=c%2) :
    crest a b % 2 = crest b c % 2 := by unfold crest;omega

theorem gap {a b : Int} (ab : a%2=b%2) :
    ∃ n : Nat, max a b - min a b = 2*n := by
  refine ⟨((max a b - min a b).toNat / 2),?_⟩
  omega

theorem next {g f : Grid} {a b c : Int}
    (ab : a%2=b%2) (bc : b%2=c%2)
    (l : Fresh g true b (crest a b)) (r : Fresh f false b (crest b c)) :
    ∃ (n : Nat) (k : Grid),
      max (crest a b) (crest b c) - min (crest a b) (crest b c) = 2*n ∧
      Goes (join g f) (enter (crest a b)) (4*n+4) k (leave (crest b c)) ∧
      Fresh k false (crest a b) (crest (crest a b) (crest b c)) ∧
      Fresh k true (crest b c) (crest (crest a b) (crest b c)) := by
  obtain ⟨n,h⟩ := gap (commonParity ab bc)
  obtain ⟨k,p⟩ := tile _ _ _ n h (stitch l r)
  exact ⟨n,k,h,p⟩

/-- The tallest initial cell in a window sets the exact output height.
Only updates whose two parents are inside that window are assumed. -/
theorem cone (H : Nat → Int → Int) (n : Nat) (i j : Int)
    (left : i ≤ j) (right : j ≤ i+n)
    (peak : ∀ k, i ≤ k → k ≤ i+n → H 0 k ≤ H 0 j)
    (ok : ∀ t : Nat, t<n → ∀ k, i≤k → k+t<i+n →
      H (t+1) k = crest (H t k) (H t (k+1))) :
    H n i = H 0 j + n := by
  have range (t : Nat) (u : t≤n) (k : Int) (l : i≤k) (r : k+t≤i+n) :
      H t k ≤ H 0 j + t ∧ (k≤j → j≤k+t → H t k = H 0 j+t) := by
    induction t generalizing k with
    | zero =>
      have h := peak k l (by omega)
      simp only [Int.natCast_zero, Int.add_zero]
      exact ⟨h,fun a b => by rw [show k=j by omega]⟩
    | succ t ih =>
      obtain ⟨a,b⟩ := ih (by omega) k l (by omega)
      obtain ⟨c,d⟩ := ih (by omega) (k+1) (by omega) (by omega)
      rw [ok t (by omega) k l (by omega)]
      unfold crest
      refine ⟨by omega,?_⟩
      intro q z
      by_cases e : j≤k+t
      · have := b q e
        omega
      · have := d (by omega) (by omega)
        omega
  exact (range n (by omega) i (by omega) (by omega)).2 left right

theorem plateau (H : Nat → Int → Int) (n : Nat) (j : Int)
    (peak : ∀ k, j-n ≤ k → k ≤ j+n → H 0 k ≤ H 0 j)
    (ok : ∀ t : Nat, t<n → ∀ k, j-n≤k → k+t<j+n →
      H (t+1) k = crest (H t k) (H t (k+1))) :
    ∀ i, j-n ≤ i → i ≤ j → H n i = H 0 j+n := by
  intro i l r
  exact cone H n i j r (by omega) (fun k a b => peak k (by omega) (by omega))
    (fun t a k b e => ok t a k (by omega) (by omega))

#print axioms tile
#print axioms stitch
#print axioms next
#print axioms cone
#print axioms plateau

/-- The normalized entrance in coordinates with x outward and y tangent.
The head at (0,0) is heading east. -/
def K (x y : Int) : Nat :=
  if 0 ≤ x then 0 else
  if x = -1 then (if y < 0 then 0 else if y = 1 then 2 else 1) else
  if y < 0 then (if x = -2 then 1 else 2) else
  if x+y = -2 then 1 else if x+y = 0 then 3 else 2

def writes (x y : Int) : Nat :=
  if y < 0 then
    if x = -2 ∨ x = -1 ∨ (x = 0 ∧ y = -1) then 1 else 0
  else
    if x = 0 ∧ y = 0 then 2 else if x = -1 ∨ x = 0 then 1 else 0

set_option maxHeartbeats 4000000 in
theorem translation (x y : Int) :
    K x y + writes x y = K (x-1) (y+1) := by
  unfold K writes
  repeat' first | omega | split

/-- Growth requires only the old square and the two new lower rows
on its interior side. The region x≥0 is fresh at the current record. -/
theorem enlarge (seed visits : Int → Int → Nat) (r : Int) (_pr : 0 ≤ r)
    (old : ∀ x y, -r≤x → x<0 → -r≤y → y≤r → seed x y = K x y)
    (lower : ∀ x y, -r≤x → x<0 → -r-2≤y → y< -r → seed x y = K x y)
    (new : ∀ x y, 0≤x → seed x y = 0)
    (pass : ∀ x y, -r≤x → x≤r+2 → -r-2≤y → y≤r → visits x y = writes x y) :
    ∀ i j, -(r+1)≤i → i≤r+1 → -(r+1)≤j → j≤r+1 →
      seed (i+1) (j-1) + visits (i+1) (j-1) = K i j := by
  intro i j lo hi u v
  have e : seed (i+1) (j-1) = K (i+1) (j-1) := by
    by_cases a : 0≤i+1
    · simp [new _ _ a, K, a]
    by_cases b : -r≤j-1
    · exact old _ _ (by omega) (by omega) b (by omega)
    · exact lower _ _ (by omega) (by omega) (by omega) (by omega)
  rw [e,pass _ _ (by omega) (by omega) (by omega) (by omega),translation]
  simp

def sevenR (a : Nat) : Bool :=
  decide (a%7=1 ∨ a%7=2 ∨ a%7=3 ∨ a%7=6)

/-- Four consecutive visits to one site cannot request L,R,R,L. -/
theorem four_visits (a : Nat) (h : sevenR a = false) (i : sevenR (a+1) = true)
    (j : sevenR (a+2) = true) : sevenR (a+3) = true := by
  simp [sevenR] at *
  omega

#print axioms translation
#print axioms enlarge
#print axioms four_visits
end Wave
