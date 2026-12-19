import Bounds

namespace TurmiteLean.Highways.Memory.Square

/-- Independent ranges for the base offset, the accumulated repeat lengths,
    the copy length and the two base coordinates, followed by two shifts.
    A compressed envelope can contain many extra positions. -/
structure Box where
  lo : Nat
  hi : Nat
  base : Nat
  top : Nat
  span : Nat
  west : Int
  east : Int
  south : Int
  north : Int
  rx : Int
  ry : Int
  sx : Int
  sy : Int

variable (a : Shape)

abbrev signed (r : Int) : Prop := r = (a.q:Int) ∨ r = -(a.q:Int)

abbrev boundary (b : Box) : Prop :=
  signed a b.rx ∧ signed a b.ry ∧ signed a b.sx ∧ signed a b.sy ∧
  (b.rx = b.sx ∨ b.ry = b.sy)

abbrev focus (b : Box) : Prop :=
  b.west = a.X ∧ b.east = a.X ∧ b.south = a.Y ∧ b.north = a.Y ∧
  b.rx = (a.q:Int) ∧ b.ry = -(a.q:Int) ∧ b.sx = b.rx ∧ b.sy = b.ry ∧
  b.lo = b.hi ∧ b.base = b.top ∧ b.span = 0 ∧
  (((b.lo = 0 ∨ b.lo = 4) ∧ b.base = 0) ∨ (b.lo = a.C ∧ b.base = a.A))

abbrev before (b : Box) : Prop :=
  (b.east < a.X ∨ a.Y < b.south) ∧
  ((0 < b.lo ∧ b.hi < 4 ∧ b.top + b.span = 0) ∨
   (4 < b.lo ∧ b.hi < a.C ∧ b.top + b.span ≤ a.A))

abbrev valid (b : Box) : Prop :=
  -(a.B:Int) ≤ b.west ∧ b.east ≤ (a.B:Int) ∧
  -(a.B:Int) ≤ b.south ∧ b.north ≤ (a.B:Int) ∧
  b.east < a.X + (a.q:Int) ∧ boundary a b ∧
  (focus a b ∨ before a b ∨ (a.C < b.lo ∧ a.A ≤ b.base))

def check (b : Box) : Bool := decide (valid a b)

def blend (n k : Nat) (r s : Int) := ((n:Int)-k)*r + (k:Int)*s

def InBox (b : Box) (n j : Nat) (z : Cell) : Prop :=
  ∃ f d p k : Nat, ∃ x y : Int,
    b.lo ≤ f ∧ f ≤ b.hi ∧ b.base ≤ d ∧ d ≤ b.top ∧
    p ≤ b.span ∧ k ≤ n ∧ b.west ≤ x ∧ x ≤ b.east ∧ b.south ≤ y ∧ y ≤ b.north ∧
    j = f + d*n + p*k ∧
    z = physical a x y (blend n k b.rx b.sx) (blend n k b.ry b.sy)

def Covered (boxes : List Box) (w : Word) (s : State) : Prop :=
  ∀ n j, j < length a n →
    ∃ b ∈ boxes, InBox a b n j (pos w s (clock a n+j))

theorem flat (n k : Nat) (r : Int) : blend n k r r = r*(n:Int) := by
  unfold blend
  grind

theorem between {r s : Int} {n k : Nat} (hk : k ≤ n)
    (hr : signed a r) (hs : signed a s) :
    -↑(a.q*n) ≤ blend n k r s ∧ blend n k r s ≤ ↑(a.q*n) := by
  have hc : 0 ≤ (n:Int)-k := by omega
  have hd := Int.natCast_nonneg k
  have left := Int.mul_le_mul_of_nonneg_left
    (show -(a.q:Int) ≤ r by rcases hr with h|h <;> omega) hc
  have right := Int.mul_le_mul_of_nonneg_left
    (show r ≤ (a.q:Int) by rcases hr with h|h <;> omega) hc
  have down := Int.mul_le_mul_of_nonneg_left
    (show -(a.q:Int) ≤ s by rcases hs with h|h <;> omega) hd
  have up := Int.mul_le_mul_of_nonneg_left
    (show s ≤ (a.q:Int) by rcases hs with h|h <;> omega) hd
  rw [Int.natCast_mul]
  have l := Int.add_le_add left down
  have u := Int.add_le_add right up
  change blend n k (-(a.q:Int)) (-(a.q:Int)) ≤ blend n k r s at l
  change blend n k r s ≤ blend n k a.q a.q at u
  rw [flat] at l u
  rw [Int.neg_mul] at l
  exact ⟨l,u⟩

theorem edge_box {b : Box} {n k : Nat} (hb : boundary a b) (hk : k ≤ n) :
    shiftBox a n (blend n k b.rx b.sx) (blend n k b.ry b.sy) := by
  obtain ⟨x,y,x',y',edge⟩ := hb
  have i := between a hk x x'
  have j := between a hk y y'
  refine ⟨i.1,i.2,j.1,j.2,?_⟩
  rcases edge with e|e
  · rw [← e, flat, Int.natCast_mul]
    rcases x with h|h
    · exact Or.inl (by rw [h])
    · exact Or.inr (Or.inl (by rw [h,Int.neg_mul]))
  · rw [← e, flat, Int.natCast_mul]
    rcases y with h|h
    · exact Or.inr (Or.inr (Or.inl (by rw [h])))
    · exact Or.inr (Or.inr (Or.inr (by rw [h,Int.neg_mul])))

theorem in_box {b : Box} {n j : Nat} {z : Cell}
    (good : valid a b) (e : InBox a b n j z) : Slot a n j z := by
  obtain ⟨f,d,p,k,x,y,f₁,f₂,d₁,d₂,hp,hk,x₁,x₂,y₁,y₂,t,zp⟩ := e
  obtain ⟨w,e,s,h,l,bnd,region⟩ := good
  refine ⟨x,y,_,_,zp,by omega,by omega,by omega,by omega,by omega,edge_box a bnd hk,?_⟩
  have limit := a.hC
  unfold ret
  rcases region with m|m|m
  · obtain ⟨m₁,m₂,m₃,m₄,rx,ry,sx,sy,g,h,i,l⟩ := m
    have fp : f = b.lo := by omega
    have dd : d = b.base := by omega
    have pp : p = 0 := by omega
    have mark : j = 0 ∨ j = 4 ∨ j = a.C+a.A*n := by
      rw [t,fp,dd,pp,Nat.zero_mul,Nat.add_zero]
      rcases l with ⟨hl,hl'⟩|⟨hl,hl'⟩
      · rw [hl', Nat.zero_mul, Nat.add_zero]; omega
      · rw [hl,hl']; omega
    constructor
    · intro _
      refine ⟨by omega,by omega,?_,?_⟩
      · rw [sx, flat, rx, Int.natCast_mul]
      · rw [sy, flat, ry, Int.neg_mul, Int.natCast_mul]
    · omega
  · obtain ⟨box,time⟩ := m
    have top : d*n+p*k ≤ (b.top+b.span)*n := by
      rw [Nat.add_mul]
      exact Nat.add_le_add (Nat.mul_le_mul_right n d₂) (Nat.mul_le_mul hp hk)
    have before_mark : 0 < j ∧ j ≠ 4 ∧ j < a.C+a.A*n := by
      rcases time with ⟨_,_,e⟩ | ⟨_,_,e⟩
      · rw [e,Nat.zero_mul] at top; omega
      · have := Nat.mul_le_mul_right n e
        omega
    omega
  · have := Nat.mul_le_mul_right n (Nat.le_trans m.2 d₁)
    omega

theorem fits_of_cover {boxes : List Box} {w : Word} {s : State}
    (good : boxes.all (check a) = true)
    (alphabet : 2 < w.turns.length)
    (blank : ∀ x : Nat, s.symbols (x,x) = 0)
    (cover : Covered a boxes w s) : Fits a w s := by
  refine ⟨alphabet,fun n => blank (a.q*n),?_⟩
  intro n j h
  obtain ⟨b,hb,e⟩ := cover n j h
  have g : check a b = true := List.all_eq_true.mp good b hb
  exact in_box a (of_decide_eq_true g) e

end TurmiteLean.Highways.Memory.Square
