import Sweep
/-! A marker denotes the same event in every block. Durations,
discovery increments and head positions are affine in the block index.
-/
namespace StripMotion.Triangle
open StripGeometry

def tick (n f j : Nat) := clock n+(f+j*n)
def total (n b k : Nat) := departed n+(b+k*n)
def Station (c : Cut) (p : Part) (s : Point) (f j b k : Nat) :=
  ∀ n, Sight c p s n (tick n f j) (total n b k)

structure Marker (a : Walls) (c : Cut) (p : Part) (s : Point) (f j b k : Nat) : Prop where
  sight : Station c p s f j b k
  box : ∀ n, 4≤n → a.exactAt n (tick n f j)

variable {a z : Walls} {c : Cut} {p q : Part} {s t : Point} {f j b k u v g h : Nat}

theorem stationTime (f j u v n : Nat) :
    tick n (f+u) (j+v)=tick n f j+(u+v*n) := by
  unfold tick
  rw [Nat.add_mul]
  omega

theorem Station.next (m : Station c p s f j b k) (sw : Sweep a c p s t u v g h q) :
    Station c q t (f+u) (j+v) (b+g) (k+h) := by
  intro n
  have sum : total n (b+g) (k+h)=total n b k+(g+h*n) := by
    unfold total
    rw [Nat.add_mul];omega
  rw [stationTime,sum]
  exact (m n).go sw

def Ends (a z : Walls) (q : Part) (x y : Int) :=
  ∀ n : Nat, let p := add (x,y) (q.delta n 0)
    min (-43) p.1= -43 ∧ max (a.right+6*n) p.1=z.right+6*n ∧
    min (a.low-6*n) p.2=z.low-6*n ∧ max (a.high+6*n) p.2=z.high+6*n

theorem Marker.after (m : Marker a c p s f j b k) (sw : Sweep a c p s t u v g h q)
    (pos : 0<u) (x y : Int) (loc : (inflate t).head.loc=(x,y)) (ends : Ends a z q x y) :
    Marker z c q t (f+u) (j+v) (b+g) (k+h) := by
  refine ⟨m.sight.next sw,?_⟩
  intro n hn
  have e := (m.sight n).land sw (m.box n hn) pos
  simp only [Pose.shift,loc] at e
  obtain ⟨l,r,d,u⟩:=ends n
  rw [l,r,d,u] at e
  rw [stationTime]
  exact e

theorem Marker.boxInterval (m : Marker a c p s f j b k) (sw : Sweep a c p s t u v g h q)
    {n i : Nat} (hn : 4≤n) (lo : tick n f j≤i) (hi : i<tick n (f+u) (j+v)) :
    a.exactAt n i := by
  rw [stationTime] at hi
  have v:=(m.sight n).exact sw (m.box n hn)
    (show i-tick n f j<u+v*n by omega)
  rw [Nat.add_sub_of_le lo] at v
  exact v

theorem Marker.change {other : Cut} (m : Marker a c p s f j b k)
    (r : Periodic (inflate s)) : Marker a other p s f j b k :=
  ⟨fun n=>(m.sight n).change r,m.box⟩

structure Query (T A : Nat) (x y : Int) (d : Nat) (l r low high : Int) : Prop where
  read : Reading T A ⟨(x,y),direction d⟩
  box : BoxAt T l r low high

end StripMotion.Triangle
