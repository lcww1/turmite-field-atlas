import Routes35
import North35
/- Three-column contraction and the first possible recovery.
   Geometry, port numbering and weights are in notes/geometry.md. -/
namespace Repair35
open Routes35 Pairing

def ten := [[0,1,2,3,4],[0,2,1,3,4],[0,4,1,3,2],[1,0,3,2,4],[3,0,1,2,4],
            [3,1,2,0,4],[3,2,1,0,4],[4,0,1,2,3],[4,1,2,0,3],[4,2,1,0,3]]
def readPort (p : List Nat) (i : Nat) := p[i]?.getD 9

/-- Before the switches, inlet 3 feeds outlet 4 and inlet 4 feeds outlet 0.
    After the switches, inlet 1 feeds outlet 2. The sentinel 9 marks failure. -/
def followPort (p : List Nat) (post : Bool) (i : Nat) : Nat → Nat
  | 0 => 9
  | n+1 =>
    let j := readPort p i
    if post then
      if j=1 then followPort p true 2 n else [0,9,3,2,1][j]?.getD 9
    else if j<3 then j else followPort p false (if j=3 then 4 else 0) n

def before (p : List Nat) := 3 :: [1,2,3].map fun j => followPort p false j 5
def after (p : List Nat) := [1,0,4,3].map fun j => followPort p true j 5

/-- The failed target is on old arc b. That arc runs directly by port 1
    with no inner detour. The new first exterior arc uses this same port. -/
theorem retain {p : List Nat} (hp : p∈ten)
    (hf : before p = pairs p3120 ∨ before p = pairs p3210) :
    (readPort p 1=1 ∨ readPort p 1=2) ∧
    (after p=pairs p3012 ∨ after p=pairs p3120 ∨ after p=pairs p3210) ∧
    (after p=pairs p3012 ↔ readPort p 0=0) := by
  simp [ten] at hp
  rcases hp with h|h|h|h|h|h|h|h|h|h <;> subst p <;> revert hf <;> decide +kernel

def twice (g : Pairing) (s m : Nat) :=
  (route g s (m%2) == []) && (route g s (m%4) != []) &&
    (route g s (m%8) != []) && (route g s m == [])
theorem failures {g : Pairing} (hg : g∈mirrored) {s m : Nat}
    (hs : s<5) (hu : upper g s) (hm : m∈masks) (hf : twice g s m) :
    (g=p3120 ∨ g=p3210) ∧ s=1 ∧ m=15 := by
  have h : (mirrored.all fun j => (List.range 5).all fun i =>
      masks.all fun k => !(upper j i && twice j i k) ||
        ((pairs j==pairs p3120 || pairs j==pairs p3210) && i==1 && k==15)) = true :=
    by decide +kernel
  have a := List.all_eq_true.mp (List.all_eq_true.mp (List.all_eq_true.mp h g hg)
    s (List.mem_range.mpr hs)) m hm
  simp only [hu,hf,Bool.and_self,Bool.not_true,Bool.false_or,Bool.and_eq_true,
    beq_iff_eq,Bool.or_eq_true] at a
  refine ⟨?_,a.1.2,a.2⟩
  have b := a.1.1
  cases g <;> simp [pairs] at b <;> simp

/-- With a switched home and a compatible new flank, the next square
    repeats up to the earlier deadline. Lists of arcs are reversed. -/
theorem recovery {g : Pairing} (hg : g=p3012 ∨ g=p3120 ∨ g=p3210) :
    route g 0 0=[] ∧
    route g 0 15=[4] ∧ route g 0 1=[4] ∧
    ((g=p3012 ∧ route g 0 6=[4,5,0] ∧ route g 0 2=[4,5,0]) ∨
     (g≠p3012 ∧ route g 0 6=[] ∧ route g 0 2=[])) := by
  rcases hg with rfl|rfl|rfl <;> simp <;> decide +kernel

def waitFor (c : Nat) := if c=0 then 1 else if c<5 then 5-c else 11-c
def switch (c : Nat) := c=0 ∨ c=4

theorem deadline {u w : Nat} (hu : switch u) (hw : w<10)
    (agree : Paint.left w ↔ Paint.left (u+1)) :
    1 ≤ waitFor w ∧ waitFor w ≤ waitFor (u+1) ∧
    (waitFor w = waitFor (u+1) ↔ w=u+1) ∧
    ∀ k, k<waitFor w →
      (Paint.left ((w+k)%10) ↔ Paint.left w) ∧
      (Paint.left ((u+1+k)%10) ↔ Paint.left w) ∧
      (switch ((w+k)%10) ↔ k+1=waitFor w) ∧
      (switch ((u+1+k)%10) ↔ k+1=waitFor (u+1)) := by
  unfold switch at hu
  unfold Paint.left at agree
  have ww : w=0 ∨ w=1 ∨ w=2 ∨ w=3 ∨ w=4 ∨ w=5 ∨ w=6 ∨ w=7 ∨ w=8 ∨ w=9 := by omega
  rcases hu with rfl|rfl <;>
    rcases ww with rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl|rfl <;>
    simp [waitFor, switch, Paint.left] at agree ⊢ <;> intro k hk <;> omega

#print axioms retain
#print axioms failures
#print axioms recovery
#print axioms deadline
end Repair35
