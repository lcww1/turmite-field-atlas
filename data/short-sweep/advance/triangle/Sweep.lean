import Fill
/-!
A wall is a proven limit on positions until the next record, excluding
the final arrival. A sighting keeps the head alignment and accumulated
first departures together at a named physical clock.
-/
namespace StripMotion.Triangle
open StripGeometry

structure Walls where
  right : Int
  low : Int
  high : Int

namespace Walls

def holds (a : Walls) (n : Nat) (z : Cell) :=
  -43≤z.1 ∧ z.1≤a.right+6*n ∧ a.low-6*n≤z.2 ∧ z.2≤a.high+6*n
instance (a : Walls) (n : Nat) (z : Cell) : Decidable (holds a n z) :=
  by unfold holds;infer_instance

def exactAt (a : Walls) (n t : Nat) :=
  BoxAt t (-43) (a.right+6*n) (a.low-6*n) (a.high+6*n)

variable {a : Walls} {c : Cut} {q : Part} {s u : State Nat} {n d : Nat}

theorem translated {i : Nat} {z : Cell} (f : a.holds 0 z) (hi : i≤q.last n) :
    a.holds n (add z (q.delta n i)) := by
  cases q <;> simp only [holds,Part.last,Part.delta,add] at f hi ⊢ <;> omega

theorem safe (h : Aligned c n q.fromCorner s u)
    (pass : Within w (tile c q) s d) (size : Within w (a.holds 0) s d)
    (link : q.fits s.head (run w s d).head) {j : Nat} (hj : j≤q.last n+1) :
    Within w (a.holds n) u (j*d) := by
  induction j with
  | zero => simp [Within]
  | succ i ih =>
    obtain ⟨part,pose,_⟩:= firstTiles pass h link (show i≤q.last n by omega)
    have sync:=synced part (by omega) pose
    rw [Nat.succ_mul]
    apply (ih (by omega)).concat
    intro k hk
    have pre : Within w (tile c q) s k := fun j hj=>pass _ (by omega)
    rw [(sync.move pre).1]
    exact translated (q:=q) (i:=i) (size _ hk) (by omega)

theorem steady {t : Nat} (box : a.exactAt n t)
    (locked : Within w (a.holds n) (run w blankWalk t) d) (j : Nat) (hj : j<d) :
    a.exactAt n (t+j) := by
  constructor
  · rintro _ ⟨i,hi,rfl⟩
    by_cases early : i≤t
    · exact box.all _ ⟨i,early,rfl⟩
    have here := locked (i-t) (by omega)
    rw [←run_add,Nat.add_sub_of_le (by omega),physical] at here
    exact here
  · obtain ⟨_,k⟩:=box.left
    exact ⟨_,enlarge (by omega) k⟩
  · obtain ⟨_,k⟩:=box.right
    exact ⟨_,enlarge (by omega) k⟩
  · obtain ⟨_,k⟩:=box.south
    exact ⟨_,enlarge (by omega) k⟩
  · obtain ⟨_,k⟩:=box.north
    exact ⟨_,enlarge (by omega) k⟩

theorem landing {t : Nat} (box : a.exactAt n t)
    (locked : Within w (a.holds n) (run w blankWalk t) d) (pos : 0<d) :
    let z:=pathOf literal (t+d)
    BoxAt (t+d) (min (-43) z.1) (max (a.right+6*n) z.1)
      (min (a.low-6*n) z.2) (max (a.high+6*n) z.2) := by
  have e:=extendBox (steady box locked (d-1) (by omega))
  rw [show t+(d-1)+1=t+d by omega] at e
  exact e
end Walls

structure Crossing (a : Walls) (c : Cut) (q : Part) (s t : Point) (d g : Nat) : Prop where
  landed : run w (inflate s) d=inflate t
  count : fresh w (inflate s) d=g
  pass : Within w (tile c q) (inflate s) d
  limit : Within w (a.holds 0) (inflate s) d
  fit : q.fits (inflate s).head (run w (inflate s) d).head

theorem Crossing.check (a : Walls) (c : Cut) (q : Part) (s t : Point) (d g : Nat)
    (ok : replay (fun z=>decide (tile c q z ∧ a.holds 0 z)) d s.i s.d s.u s.gain = some t)
    (ready : q.fits (inflate s).head (inflate t).head)
    (cost : t.gain=s.gain+g) : Crossing a c q s t d g := by
  obtain ⟨eq,b,within⟩:=valid ok
  change run w (inflate s) d = inflate t at eq
  change fresh w (inflate s) d + s.gain=t.gain at b
  change Within w (fun z=>decide (tile c q z ∧ a.holds 0 z)=true) (inflate s) d at within
  simp only [decide_eq_true_eq] at within
  exact ⟨eq,by omega,within.weaken (fun _ h=>h.1),within.weaken (fun _ h=>h.2),by rw [eq];exact ready⟩

structure Sweep (a : Walls) (c : Cut) (p : Part) (s t : Point) (f j b k : Nat) (r : Part) : Prop where
  route : Route c p s t f j b k r
  safe : ∀ n u, Aligned c n p (inflate s) u → Within w (a.holds n) u (f+j*n)

variable {a : Walls} {c : Cut} {p r q : Part} {s t u : Point} {d g f j b k : Nat}

theorem Crossing.sweep (h : Crossing a c q s t d g) :
    Sweep a c q.fromCorner s t d (q.last 1*d) g (q.last 1*g) q.toCorner := by
  have linear (i n : Nat) : (q.last n+1)*i=i+q.last 1*i*n := by
    cases q <;> simp only [Part.last,Nat.add_mul,Nat.one_mul,Nat.zero_mul]
    all_goals grind
  constructor
  · intro n u start
    have leg:=travel h.pass h.fit n u start
    dsimp only at leg ⊢
    rw [h.landed,h.count,linear,linear] at leg
    exact leg
  · intro n u start
    rw [←linear]
    exact Walls.safe start h.pass h.limit h.fit (Nat.le_refl _)

theorem Sweep.join {y z l m : Nat} (h : Sweep a c p s t f j b k q) (e : Sweep a c q t u y z l m r) :
    Sweep a c p s u (f+y) (j+z) (b+l) (k+m) r := by
  refine ⟨Route.join h.route e.route,?_⟩
  intro n v start
  rw [show f+y+(j+z)*n=f+j*n+(y+z*n) by rw [Nat.add_mul];omega]
  exact (h.safe n v start).concat (e.safe n _ (h.route n v start).1)

structure Sight (c : Cut) (q : Part) (s : Point) (n time gain : Nat) : Prop where
  sync : Aligned c n q (inflate s) (run w blankWalk time)
  count : fresh w blankWalk time=gain

variable {n time gain : Nat}

theorem Sight.go (h : Sight c p s n time gain) (sw : Sweep a c p s t f j b k r) :
    Sight c r t n (time+(f+j*n)) (gain+(b+k*n)) := by
  obtain ⟨sync,count⟩:=sw.route n _ h.sync
  constructor
  · rw [run_add];exact sync
  · rw [fresh_append,h.count,count]

theorem Sight.land (h : Sight c p s n time gain) (sw : Sweep a c p s t f j b k r)
    (box : a.exactAt n time) (pos : 0<f) :
    let z:=((inflate t).head.shift (r.delta n 0)).loc
    BoxAt (time+(f+j*n)) (min (-43) z.1) (max (a.right+6*n) z.1)
      (min (a.low-6*n) z.2) (max (a.high+6*n) z.2) := by
  have e:=Walls.landing box (sw.safe n _ h.sync) (by omega)
  have head:= (h.go sw).sync.1
  rw [←physical,head] at e
  exact e

theorem Sight.exact {i : Nat} (h : Sight c p s n time gain)
    (sw : Sweep a c p s t f j b k r) (box : a.exactAt n time) (lt : i<f+j*n) :
    a.exactAt n (time+i) :=
  Walls.steady box (sw.safe n _ h.sync) i lt

theorem Sight.change {c' : Cut} (h : Sight c p s n time gain) (seam : Periodic (inflate s)) :
    Sight c' p s n time gain := ⟨⟨h.sync.1,recut seam h.sync.2⟩,h.count⟩

structure Reading (time area : Nat) (head : Pose) : Prop where
  pose : (run literal.physical blankWalk time).head=head
  seen : Area literal time=area

theorem Sight.find {i j e : Nat}
    (look : Sight c q.fromCorner s n time gain) (crossing : Crossing a c q s t d g)
    (idx : i≤q.last n) (pos : j<d) (v : Point)
    (confirm : replay (fun _=>true) j s.i s.d s.u s.gain=some v)
    (chargeCheck : v.gain + charge (inflate v)=s.gain+e) :
    Reading (time+(i*d+j)) (gain+(i*g+e)) ((inflate v).head.shift (q.delta n i)) := by
  obtain ⟨m,h,b⟩:=firstTiles crossing.pass look.sync crossing.fit idx
  have sync:=synced m idx h
  obtain ⟨equal,cost,_⟩:=valid confirm
  change run w (inflate s) j=inflate v at equal
  change fresh w (inflate s) j+s.gain=v.gain at cost
  constructor
  · have p:=literal.run_project blankWalk (time+(i*d+j))
    rw [project_blankWalk] at p
    rw [←p]
    change (run w blankWalk (time+(i*d+j))).head=_
    rw [run_add,run_add,(sync.move (show Within w (tile c q) (inflate s) j from
      fun i hi=>crossing.pass _ (by omega))).1,equal]
  · change fresh w blankWalk (time+(i*d+j)+1)=_
    rw [Nat.add_assoc,Nat.add_assoc,fresh_append,look.count,fresh_append,b,crossing.count]
    have short : Within w (tile c q) (inflate s) (j+1) := fun i hi=>crossing.pass _ (by omega)
    rw [sync.gain short,fresh_next,equal]
    omega
end StripMotion.Triangle
