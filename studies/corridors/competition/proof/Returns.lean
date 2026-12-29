import Bridge
/- Alternate contacts with the protected launch patch, in (u,v) coordinates.
   Absolute headings here are N=0, E=1, S=2, W=3. -/
namespace Launch
open Diagonal
set_option maxRecDepth 8000
set_option maxHeartbeats 6000000
abbrev Side := List (Cell × List Nat)
def Matches (g : Tape) (side : Side) := ∀ a ∈ side, g a.1 ∈ a.2
def shape (p : Pose) : List Event → Bool
 | [] => decide (p=input)
 | (z,b)::qs => decide (p.1=z) && shape (step p (if b then 1 else 0)) qs

theorem realize (xs : List Event) {p : Pose} {g : Tape}
    (a : reads g xs = true) (b : shape p xs = true) :
    walk g p xs.length = (finish g (xs.map Prod.fst),input) := by
  induction xs generalizing g p with
  | nil => simp [shape] at b; rw [b];rfl
  | cons e xs ih =>
    obtain ⟨z,c⟩ := e
    simp only [shape,reads,Bool.and_eq_true,beq_iff_eq,decide_eq_true_eq] at a b
    have h : right (g z) = right (if c then 1 else 0) := by rw [a.1];cases c <;> rfl
    rw [List.length_cons,List.map_cons,walk,b.1,finish,sameStep p _ _ h]
    exact ih a.2 b.2

structure Certified (xs : List Event) (side : Side) (p : Pose) (n : Nat) : Prop where
  len : xs.length=n
  geom : shape p xs = true
  cover : ∀ z ∈ xs.map Prod.fst, z ∈ seed ∨ z ∈ side.map Prod.fst
  src : ∀ z ∈ seed, atSite z (stencil z) xs = true
  masks : ∀ a ∈ side, ∀ c ∈ List.range 7, atSite a.1 c xs = decide (c ∈ a.2)
  write : ∀ z ∈ core, z ∈ seed ∧ (stencil z + (xs.map Prod.fst).count z)%7 = model z
  no : ∀ z ∈ xs.map Prod.fst, z.2<5 ∧ (z.1<0 ∨ z.2<0)

def Result (xs : List Event) (side : Side) (p : Pose) (n : Nat) :=
  ∀ g, valid g → Protected g →
    (reads g xs = true ↔ Matches g side) ∧
    (Matches g side → ∃ f, walk g p n = (f,input) ∧ Ready f ∧
        ∀ i, ∀ z ∈ edge, shift f i z = shift g i z)

theorem useRoute {xs side p n} (c : Certified xs side p n) : Result xs side p n := by
  intro g v a
  have agree (z : Cell) (hz : z ∈ seed) : g z = stencil z := by
    have sub : ∀ w ∈ seed, w ∈ entry := by decide +kernel
    exact a z (sub z hz)
  have cond : reads g xs = true ↔ Matches g side := by
    rw [factor]
    constructor
    · intro h e he
      have k := h e.1
      rw [c.masks e he _ (small v _),decide_eq_true_eq] at k
      exact k
    · intro h z
      by_cases t : z ∈ xs.map Prod.fst
      · rcases c.cover z t with u|u
        · rw [agree z u];exact c.src z u
        obtain ⟨e,he,rfl⟩ := List.mem_map.mp u
        rw [c.masks e he _ (small v _),decide_eq_true_eq]
        exact h e he
      exact away _ _ _ t
  refine ⟨cond,?_⟩
  intro m
  have route := realize xs (cond.mpr m) c.geom
  rw [c.len] at route
  refine ⟨_,route,?_,?_⟩
  · intro z hz
    rw [counted v,agree z (c.write z hz).1]
    exact (c.write z hz).2
  · intro i z hz
    have edgePos : ∀ w ∈ edge, 0≤w.2 ∧ (w.1=0 ∨ w.2=5) := by decide +kernel
    unfold shift
    apply untouched
    intro bad
    have k := c.no _ bad
    have e := edgePos z hz
    unfold diag at k
    omega

def road53a : List Event := [((-1,0),true),((-2,0),true),((-2,-1),true),((-1,-1),false),((-1,-2),true),((0,-2),true),((0,-1),true),((-1,-1),false),((-1,0),true),((-2,0),false),((-2,1),false),((-1,1),true),((-1,2),true),((-2,2),false),((-2,3),false),((-1,3),true),((-1,4),true),((-2,4),true),((-2,3),false),((-3,3),false),((-3,4),true),((-4,4),true),((-4,3),true),((-3,3),false),((-3,2),true),((-2,2),true),((-2,3),true),((-3,3),true),((-3,2),true),((-2,2),false),((-2,1),true),((-1,1),true),((-1,2),true),((-2,2),true),((-2,1),false),((-3,1),false),((-3,2),false),((-2,2),true),((-2,3),false),((-1,3),true),((-1,4),true),((-2,4),true),((-2,3),true),((-1,3),false),((-1,2),false),((-2,2),true),((-2,1),true),((-1,1),false),((-1,0),false),((-2,0),true),((-2,-1),true),((-1,-1),true),((-1,0),false)]
def road53aMask : Side := [((-2, -1), [1, 2]), ((-2, 0), [6]), ((-1, -2), [1, 2, 3, 6]), ((-1, -1), [4]), ((0, -2), [1, 2, 3, 6]), ((0, -1), [1, 2, 3, 6])]

theorem road53aReturn : Result road53a road53aMask ((-1,0),0) 53 := by
  apply useRoute
  constructor <;> decide +kernel
#print axioms road53aReturn

def road53b : List Event := [((-1,0),true),((-2,0),true),((-2,-1),true),((-1,-1),true),((-1,0),true),((-2,0),false),((-2,1),false),((-1,1),true),((-1,2),true),((-2,2),false),((-2,3),false),((-1,3),true),((-1,4),true),((-2,4),true),((-2,3),false),((-3,3),false),((-3,4),true),((-4,4),true),((-4,3),true),((-3,3),false),((-3,2),true),((-2,2),true),((-2,3),true),((-3,3),true),((-3,2),true),((-2,2),false),((-2,1),true),((-1,1),true),((-1,2),true),((-2,2),true),((-2,1),false),((-3,1),false),((-3,2),false),((-2,2),true),((-2,3),false),((-1,3),true),((-1,4),true),((-2,4),true),((-2,3),true),((-1,3),false),((-1,2),false),((-2,2),true),((-2,1),true),((-1,1),false),((-1,0),false),((-2,0),true),((-2,-1),true),((-1,-1),false),((-1,-2),true),((0,-2),true),((0,-1),true),((-1,-1),false),((-1,0),false)]
def road53bMask : Side := [((-2, -1), [1, 2]), ((-2, 0), [6]), ((-1, -2), [1, 2, 3, 6]), ((-1, -1), [3]), ((0, -2), [1, 2, 3, 6]), ((0, -1), [1, 2, 3, 6])]

theorem road53bReturn : Result road53b road53bMask ((-1,0),0) 53 := by
  apply useRoute
  constructor <;> decide +kernel
#print axioms road53bReturn

def road62a : List Event := [((-3,1),false),((-3,0),false),((-4,0),true),((-4,-1),true),((-3,-1),true),((-3,0),false),((-2,0),true),((-2,1),false),((-1,1),true),((-1,2),true),((-2,2),false),((-2,3),false),((-1,3),true),((-1,4),true),((-2,4),true),((-2,3),false),((-3,3),false),((-3,4),true),((-4,4),true),((-4,3),true),((-3,3),false),((-3,2),true),((-2,2),true),((-2,3),true),((-3,3),true),((-3,2),true),((-2,2),false),((-2,1),true),((-1,1),true),((-1,2),true),((-2,2),true),((-2,1),false),((-3,1),true),((-3,0),true),((-2,0),false),((-2,-1),true),((-1,-1),true),((-1,0),true),((-2,0),true),((-2,-1),false),((-3,-1),true),((-3,-2),true),((-2,-2),true),((-2,-1),true),((-3,-1),false),((-3,0),false),((-2,0),true),((-2,1),true),((-3,1),false),((-3,2),false),((-2,2),true),((-2,3),false),((-1,3),true),((-1,4),true),((-2,4),true),((-2,3),true),((-1,3),false),((-1,2),false),((-2,2),true),((-2,1),true),((-1,1),false),((-1,0),true)]
def road62aMask : Side := [((-4, -1), [1, 2, 3, 6]), ((-4, 0), [1, 2, 3, 6]), ((-3, -2), [1, 2, 3, 6]), ((-3, -1), [2]), ((-3, 0), [4]), ((-2, -2), [1, 2, 3, 6]), ((-2, -1), [6]), ((-2, 0), [6]), ((-1, -1), [1, 2, 3, 6])]

theorem road62aReturn : Result road62a road62aMask ((-3,1),3) 62 := by
  apply useRoute
  constructor <;> decide +kernel
#print axioms road62aReturn

def road62b : List Event := [((-3,1),false),((-3,0),false),((-4,0),true),((-4,-1),false),((-5,-1),true),((-5,-2),true),((-4,-2),true),((-4,-1),true),((-5,-1),true),((-5,-2),true),((-4,-2),true),((-4,-1),false),((-3,-1),true),((-3,0),false),((-2,0),true),((-2,1),false),((-1,1),true),((-1,2),true),((-2,2),false),((-2,3),false),((-1,3),true),((-1,4),true),((-2,4),true),((-2,3),false),((-3,3),false),((-3,4),true),((-4,4),true),((-4,3),true),((-3,3),false),((-3,2),true),((-2,2),true),((-2,3),true),((-3,3),true),((-3,2),true),((-2,2),false),((-2,1),true),((-1,1),true),((-1,2),true),((-2,2),true),((-2,1),false),((-3,1),true),((-3,0),true),((-2,0),false),((-2,-1),false),((-3,-1),false),((-3,0),false),((-2,0),true),((-2,1),true),((-3,1),false),((-3,2),false),((-2,2),true),((-2,3),false),((-1,3),true),((-1,4),true),((-2,4),true),((-2,3),true),((-1,3),false),((-1,2),false),((-2,2),true),((-2,1),true),((-1,1),false),((-1,0),true)]
def road62bMask : Side := [((-5, -2), [1, 2]), ((-5, -1), [1, 2]), ((-4, -2), [1, 2]), ((-4, -1), [5]), ((-4, 0), [1, 2, 3, 6]), ((-3, -1), [3, 6]), ((-3, 0), [4]), ((-2, -1), [0, 4, 5]), ((-2, 0), [6])]

theorem road62bReturn : Result road62b road62bMask ((-3,1),3) 62 := by
  apply useRoute
  constructor <;> decide +kernel
#print axioms road62bReturn

end Launch
