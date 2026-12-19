import TurmiteLean.Highways.Memory.Criterion

/-!
Square-root lookback from a block shape in the physical walker.
The shape hypotheses specify positions and the initial ink along one ray.
The colour of the long read and absence of intervening visits follow below.
-/

namespace TurmiteLean.Highways.Memory.Square

structure Shape where
  F : Nat          -- block 0 length
  H : Nat          -- half the length increment
  A : Nat          -- slope of the distinguished return time within a block
  C : Nat          -- intercept of that time
  q : Nat          -- outward shift per block
  B : Nat          -- base coordinate bound
  X : Int          -- first base coordinate
  Y : Int          -- second base coordinate
  K : Nat          -- bound on the gap of two block indices
  D : Nat          -- requested lower coefficient for squared lookback
  hH : 0 < H
  hF : H ≤ F
  hC : 4 < C
  hCF : C < F
  hA : A ≤ 2*H
  hK : 2*B < q*(K+1)
  leading : D*H ≤ A*A
  linear : D*(F + 3*H) ≤ 2*A*(C-4)
  constant : D*(2*F + 2*H) ≤ (C-4)*(C-4)

def s16 : Shape :=
  ⟨34944,432,144,5776,6,282,191,-258,94,45,
    by decide, by decide, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide⟩
def s18 : Shape :=
  ⟨841248,9216,768,34984,24,1115,1080,-957,92,61,
    by decide, by decide, by decide, by decide, by decide, by decide,
    by decide, by decide, by decide⟩

variable (a : Shape)

def length (n : Nat) := a.F + 2*a.H*n
def ret (n : Nat) := a.C + a.A*n
def clock (n : Nat) := a.H*n*n + (a.F-a.H)*n
def corner (n : Nat) : Cell := (↑(a.q*n), ↑(a.q*n))
def shiftBox (n : Nat) (u v : Int) : Prop :=
  let r : Int := ↑(a.q*n);
  -r ≤ u ∧ u ≤ r ∧ -r ≤ v ∧ v ≤ r ∧
  (u = r ∨ u = -r ∨ v = r ∨ v = -r)
def physical (x y u v : Int) : Cell := (a.Y - (y+v), (x+u)-a.X)

/-- A base point translated to the boundary of the square.
In the prefix through the designated marker, non-marker base points lie
strictly left of or strictly above the anchor. -/
def Slot (n j : Nat) (z : Cell) : Prop :=
  ∃ x y u v : Int,
    z = physical a x y u v ∧
    -(a.B:Int) ≤ x ∧ x ≤ (a.B:Int) ∧ -(a.B:Int) ≤ y ∧ y ≤ (a.B:Int) ∧
    x < a.X + (a.q:Int) ∧ shiftBox a n u v ∧
    ((j = 0 ∨ j = 4 ∨ j = ret a n) →
      x = a.X ∧ y = a.Y ∧ u = ↑(a.q*n) ∧ v = -↑(a.q*n)) ∧
    (j < ret a n → j ≠ 0 → j ≠ 4 → x < a.X ∨ a.Y < y)

structure Fits (w : Word) (s : State) : Prop where
  alphabet : 2 < w.turns.length
  ray : ∀ n, s.symbols (corner a n) = 0
  track : ∀ n j, j < length a n → Slot a n j (pos w s (clock a n+j))

theorem ret_lt (n : Nat) : 4 < ret a n ∧ ret a n < length a n := by
  have := Nat.mul_le_mul_right n a.hA
  have := a.hC
  have := a.hCF
  unfold ret length
  omega

theorem clock_next (n : Nat) : clock a (n+1) = clock a n + length a n := by
  have h : a.H + (a.F-a.H) = a.F := Nat.add_sub_of_le a.hF
  unfold clock length
  grind

theorem clock_mono {m n : Nat} (h : m ≤ n) : clock a m ≤ clock a n :=
  Nat.add_le_add (Nat.mul_le_mul (Nat.mul_le_mul_left _ h) h)
    (Nat.mul_le_mul_left _ h)

theorem locate (t : Nat) :
    ∃ n j, t = clock a n + j ∧ j < length a n := by
  induction t with
  | zero =>
    refine ⟨0,0,by simp [clock],?_⟩
    have := ret_lt a 0
    omega
  | succ t ih =>
    obtain ⟨n,j,e,h⟩ := ih
    by_cases b : j+1 < length a n
    · exact ⟨n,j+1,by omega,b⟩
    · refine ⟨n+1,0,?_,?_⟩
      · rw [clock_next]; omega
      · have := ret_lt a (n+1)
        omega

theorem reaches {m n i j : Nat} (hi : i < length a m)
    (e : clock a n+j ≤ clock a m+i) : n ≤ m := by
  apply Classical.byContradiction
  intro h
  have z := clock_mono a (show m+1 ≤ n by omega)
  rw [clock_next] at z
  omega

theorem radial {m n i j : Nat} {z : Cell}
    (e : Slot a m i z) (f : Slot a n j z) : n ≤ m + a.K := by
  obtain ⟨x,y,u,v,p,xl,xh,yl,yh,_,⟨ul,uh,vl,vh,_⟩,_⟩ := e
  obtain ⟨X,Y,U,V,P,Xl,Xh,Yl,Yh,_,⟨_,_,_,_,edge⟩,_⟩ := f
  have xy := p.symm.trans P
  simp only [physical, Prod.mk.injEq] at xy
  have d : a.q*n ≤ a.q*m + 2*a.B := by rcases edge with k | k | k | k <;> omega
  apply Classical.byContradiction; intro hh
  have z := Nat.mul_le_mul_left a.q (show m+(a.K+1) ≤ n by omega)
  rw [Nat.mul_add] at z
  have := a.hK
  omega

variable {w : Word} {s : State}

theorem marker (fit : Fits a w s) (n j : Nat) (h : j=0 ∨ j=4 ∨ j=ret a n) :
    pos w s (clock a n+j) = corner a n := by
  have := ret_lt a n
  obtain ⟨x,y,u,v,p,_,_,_,_,_,_,g,_⟩ := fit.track n j (by omega)
  obtain ⟨rfl,rfl,rfl,rfl⟩ := g h
  rw [p]
  simp only [physical, corner, Prod.mk.injEq]
  omega

theorem avoid (fit : Fits a w s) (n j : Nat)
    (h : j < ret a n) (h₀ : j ≠ 0) (h₄ : j ≠ 4) :
    pos w s (clock a n+j) ≠ corner a n := by
  have := ret_lt a n
  obtain ⟨x,y,u,v,p,_,_,_,_,_,box,_,g⟩ := fit.track n j (by omega)
  rw [p]
  intro he; simp only [physical, corner, Prod.mk.injEq] at he
  obtain ⟨_,uh,vl,_,_⟩ := box
  rcases g h h₀ h₄ with k|k <;> omega

theorem fresh (fit : Fits a w s) (n t : Nat) (ht : t < clock a n) :
    pos w s t ≠ corner a n := by
  obtain ⟨m,j,rfl,jl⟩ := locate a t
  have mn : m+1 ≤ n := by
    apply Classical.byContradiction; intro e
    have := clock_mono a (show n ≤ m by omega)
    omega
  have bound := Nat.mul_le_mul_left a.q mn
  rw [Nat.mul_succ] at bound
  obtain ⟨x,y,u,v,p,_,_,_,_,hx,box,_⟩ := fit.track m j jl
  obtain ⟨_,uh,_⟩ := box
  rw [p]
  intro he; simp only [physical, corner, Prod.mk.injEq] at he
  omega

end TurmiteLean.Highways.Memory.Square
