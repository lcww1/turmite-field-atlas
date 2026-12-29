import Init

/- A finite propagation law for the seven-letter rule. Coordinates u,v
   increase west and north. Headings N,E,S,W have numbers 0,1,2,3.
   A path lists the departure sites, including repeated visits. -/
namespace Diagonal
abbrev Cell := Int × Int
abbrev Tape := Cell → Nat
abbrev Pose := Cell × Nat

def step (p : Pose) (c : Nat) : Pose :=
  let h := (p.2 + if c=1 ∨ c=2 ∨ c=3 ∨ c=6 then 1 else 3) % 4
  let x := p.1.1
  let y := p.1.2
  (match h with
   | 0 => (x,y+1)
   | 1 => (x-1,y)
   | 2 => (x,y-1)
   | _ => (x+1,y),h)

def put (g : Tape) (z : Cell) : Tape :=
  fun w => if w=z then (g z+1)%7 else g w

def input : Pose := ((0,0),3)
def target : Pose := ((1,1),3)

def follows (g : Tape) (p : Pose) : List Cell → Bool
  | [] => decide (p=target)
  | z::zs => decide (p.1=z) && follows (put g z) (step p (g z)) zs

def finish (g : Tape) : List Cell → Tape
  | [] => g
  | z::zs => finish (put g z) zs

def walk (g : Tape) (p : Pose) : Nat → Tape × Pose
  | 0 => (g,p)
  | n+1 => walk (put g p.1) (step p (g p.1)) n

theorem sound {g : Tape} {p : Pose} {xs : List Cell} (h : follows g p xs = true) :
    walk g p xs.length = (finish g xs,target) := by
  induction xs generalizing g p with
  | nil => simp [follows] at h;rw [h];rfl
  | cons z xs ih =>
    simp only [follows, Bool.and_eq_true,decide_eq_true_eq] at h
    rw [List.length_cons,walk,h.1,finish]
    exact ih h.2

theorem transport {g f : Tape} {p : Pose} {xs : List Cell}
    (eq : ∀ z, z∈xs → g z=f z) (h : follows f p xs = true) : follows g p xs = true := by
  induction xs generalizing g f p with
  | nil => exact h
  | cons z xs ih =>
    simp only [follows,Bool.and_eq_true] at h ⊢
    have atZ := eq z (by simp)
    rw [atZ]
    exact ⟨h.1,ih (by intro w hw;simp only [put,atZ,eq w (by simp [hw])]) h.2⟩

theorem local_write (xs : List Cell) (g f : Tape) (z : Cell) (h : g z=f z) :
    finish g xs z = finish f xs z := by
  induction xs generalizing g f with
  | nil => exact h
  | cons w xs ih =>
    apply ih
    by_cases e : z=w
    · subst w;simp [put,h]
    · simp [put,e,h]

theorem untouched (xs : List Cell) (g : Tape) (z : Cell) (h : z∉xs) :
    finish g xs z = g z := by
  induction xs generalizing g with
  | nil => rfl
  | cons w xs ih =>
    simp only [List.mem_cons,not_or] at h
    rw [finish,ih _ h.2];simp [put,h.1]

def path : List Cell := [(0,0),(0,1),(-1,1),(-1,2),(0,2),(0,3),(-1,3),(-1,4),(0,4),(0,5),(-1,5),(-1,4),(-2,4),(-2,5),(-3,5),(-3,4),(-2,4),(-2,3),(-1,3),(-1,4),(-2,4),(-2,3),(-1,3),(-1,2),(0,2),(0,3),(-1,3),(-1,2),(-2,2),(-2,3),(-1,3),(-1,4),(0,4),(0,5),(-1,5),(-1,4),(0,4),(0,3),(-1,3),(-1,2),(0,2),(0,1)]
def edge : List Cell := [(0,0),(0,1),(0,2),(0,3),(0,4),(0,5),(-1,5),(-2,5),(-3,5)]
def core : List Cell := [(-3,4),(-2,2),(-2,3),(-2,4),(-1,1),(-1,2),(-1,3),(-1,4)]
def band : List Cell := edge ++ core
def model (z : Cell) : Nat :=
  if z=(-3,4) then 3 else
  if z=(-2,2) then 4 else
  if z=(-2,4) then 4 else
  if z=(-1,1) then 5 else
  if z=(-1,2) then 5 else
  if z=(-1,3) then 5 else
  if z=(-1,4) then 4 else
  2

def diag (i : Nat) (z : Cell) : Cell := (z.1+i,z.2+i)
def after (g : Tape) (z : Cell) := finish g path (diag 1 z)
def Ready (g : Tape) := ∀ z, z∈core → g z=model z
def Supply (g : Tape) (n : Nat) := ∀ i, i<n → ∀ z, z∈edge → g (diag i z)=2

set_option maxRecDepth 6000
set_option maxHeartbeats 6000000

theorem match_path {g : Tape} {n : Nat} (a : Ready g) (b : Supply g (n+1)) :
    ∀ z, z∈band → g z=model z := by
  intro z h
  rcases List.mem_append.mp h with h|h
  · have ident : ∀ w ∈ edge, model w=2 := by decide +kernel
    rw [ident z h]
    simpa [diag] using b 0 (by omega) z h
  · exact a z h

theorem propagate {g : Tape} {n : Nat} (a : Ready g) (b : Supply g (n+1)) :
    walk g input 42 = (finish g path,target) ∧ finish g path (0,0) = 3 ∧
    Ready (after g) ∧ Supply (after g) n := by
  have eq := match_path a b
  have subset : ∀ z ∈ path, z∈band := by decide +kernel
  have cert : follows model input path = true := by decide +kernel
  have overlap : ∀ z ∈ core, diag 1 z ∈ band ∧ after model z=model z := by decide +kernel
  have route : follows g input path = true := transport (fun z h => eq z (subset z h)) cert
  have journey := sound route
  rw [show path.length=42 by rfl] at journey
  refine ⟨journey,?_,?_,?_⟩
  · rw [local_write path g model (0,0) (eq (0,0) (by decide))]
    decide +kernel
  · intro z hz
    unfold after
    rw [local_write path g model (diag 1 z) (eq (diag 1 z) (overlap z hz).1)]
    exact (overlap z hz).2
  · intro i hi z hz
    have edgePos : ∀ w ∈ edge, w.1=0 ∨ w.2=5 := by decide +kernel
    have inside : ∀ w ∈ path, w.1≤0 ∧ w.2≤5 := by decide +kernel
    have next : diag 1 (diag i z)=diag (i+1) z := by
      simp [diag,Int.add_assoc]
    unfold after
    rw [next,untouched path g (diag (i+1) z)]
    · exact b _ (by omega) _ hz
    · intro miss
      have k := inside _ miss
      have j := edgePos _ hz
      unfold diag at k
      omega

def tapeAt (g : Tape) : Nat → Tape
 | 0 => g
 | k+1 => after (tapeAt g k)

/-- Every block is an actual physical walk. Recentring after each block
    puts the translated head back at input with its original heading. -/
theorem chain {g : Tape} {n : Nat} (a : Ready g) (b : Supply g n) :
    ∀ i, i<n → walk (tapeAt g i) input 42 = (finish (tapeAt g i) path,target) ∧
      finish (tapeAt g i) path (0,0) = 3 := by
  have maintain (i : Nat) (hi : i≤n) : Ready (tapeAt g i) ∧ Supply (tapeAt g i) (n-i) := by
    induction i with
    | zero => exact ⟨a,b⟩
    | succ k ih =>
      obtain ⟨u,v⟩ := ih (by omega)
      rw [show n-k=n-(k+1)+1 by omega] at v
      exact (propagate u v).2.2
  intro i hi
  obtain ⟨u,v⟩ := maintain i (by omega)
  rw [show n-i=n-(i+1)+1 by omega] at v
  have r := propagate u v
  exact ⟨r.1,r.2.1⟩

#print axioms chain
end Diagonal
