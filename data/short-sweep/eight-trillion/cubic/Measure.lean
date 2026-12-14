import Area
/-!
A finite reference segment supplies discovery counts and height bounds
on every translated copy. Count first departures in each segment, so
the two checkpoints can be joined without double-counting.
-/
namespace Cubic
open StripGeometry StripMotion

variable {v : Table} {A P : Cell → Prop} {s t : State Nat} {k : Nat}

theorem mirror {o : Cell} (e : Same A o s t) (stay : Within (raw v) A s k) :
    discoveries v t k=discoveries v s k := by
  induction k generalizing s t with
  | zero => rfl
  | succ k ih =>
    have old : t.tape t.head.loc=s.tape s.head.loc := by
      rw [e.1];exact e.2 _ (stay 0 (by omega))
    rw [discoveries,discoveries,ih (e.next (stay 0 (by omega))) stay.tail]
    simp [newAt,old]

variable {p : Plan} {a b : Nat}

theorem multiply (c : Copies p a b A)
    (out : ∀z,P z → p.Exterior 0 z) (sub : ∀z,A z → P z) (pass : Within (raw v) A s k)
    (h : StripMotion.Matches p a b P s.tape t.tape)
    (startHead : t.head = s.head.shift (c.offset 0))
    (chain : ∀ i,i<c.last → (run (raw v) s k).head.shift (c.offset i) = s.head.shift (c.offset (i+1)))
    (j : Nat) (hj : j≤c.last+1) :
    discoveries v t (j*k)=j*discoveries v s k := by
  induction j with
  | zero => simp [discoveries]
  | succ j ih =>
    obtain ⟨prefix0,hd,_⟩:=c.prefix_copies _ _ _ k out sub pass h startHead chain j (by omega)
    have sync:=c.aligned _ _ _ k sub (by omega) prefix0 hd
    rw [Nat.succ_mul,Nat.succ_mul,discoveries_add,ih (by omega),mirror sync pass]

theorem shift_ceiling {z y : Cell} (e : p.Stretch a b z y) :
    y.2 ≤ z.2 + span p.step b := by
  have d:=span_pos p.pos b
  rcases e.2 with h|h|⟨_,_,j,hj,q⟩
  · omega
  · omega
  · have := span_le p.pos hj
    omega

def ceiling (i : Int) (z : Cell) := z.2<i

def Meter (p : Plan) (P : Cell→Prop) (v : Table) (i : Int)
    (c : Corner) (s : State Nat) (d : Corner) (t : State Nat)
    (length gain : Nat→Nat) :=
  ∀ (j : Nat) (u : State Nat),Aligned p P j j c s u →
    Aligned p P j j d t (run (raw v) u (length j)) ∧
    Within (raw v) (ceiling (i+span p.step j)) u (length j) ∧
    discoveries v u (length j)=gain j

theorem Meter.leg {q : Section} {i : Int} (out : ∀z,P z → p.Exterior 0 z)
    (sub : ∀z,A z→P z) (foot : ∀ z,A z→q.Foot p z) (edge : ∀ z,A z→z.2<i)
    (pass : Within (raw v) A s k) (join : q.Join p s.head (run (raw v) s k).head) :
    Meter p P v i q.first s q.last (run (raw v) s k)
      (fun j=>(q.extra j j+1)*k) (fun j=>(q.extra j j+1)*discoveries v s k) := by
  intro j u h
  let cp:=Section.copies foot j j
  have start : u.head=s.head.shift (cp.offset 0) := by
    change u.head=s.head.shift (q.delta p j j 0)
    rw [q.start_delta,h.1]
  have chain : ∀ a,a<cp.last→
      (run (raw v) s k).head.shift (cp.offset a)=s.head.shift (cp.offset (a+1)) :=
    fun _ hi=>Section.joined join hi
  have value:=multiply cp out sub pass h.2 start chain (cp.last+1) (Nat.le_refl _)
  have align:=(Checked.leg q s k A sub foot pass join).transport out h
  refine ⟨align.1,?_,value⟩
  intro a ha
  have partial0:=(cp.prefix_copies _ _ _ k out sub pass h.2 start chain cp.last
    (Nat.le_refl _))
  have aligned:=cp.aligned _ _ _ k sub (Nat.le_refl _) partial0.1 partial0.2.1
  have all : Within (raw v) (Image p j j A) u ((cp.last+1)*k) := by
    rw [Nat.succ_mul]
    apply partial0.2.2.concat
    refine (aligned.passage pass).weaken ?_
    rintro y ⟨z,hz,e⟩
    exact ⟨z,hz,(cp.cover z hz y).mpr ⟨cp.last,Nat.le_refl _,e⟩⟩
  obtain ⟨z,hz,y⟩:=all a ha
  unfold ceiling
  exact Int.lt_of_le_of_lt (shift_ceiling y) (Int.add_lt_add_right (edge z hz) _)

theorem Meter.seq {i : Int} {c d e : Corner} {w : State Nat} {l m q r : Nat→Nat}
    (f : Meter p P v i c s d t l q) (g : Meter p P v i d t e w m r) :
    Meter p P v i c s e w (fun j=>l j+m j) (fun j=>q j+r j) := by
  intro j u h
  obtain ⟨head,a,b⟩:=f j u h
  obtain ⟨last,y,z⟩:=g j _ head
  rw [run_add,discoveries_add,b,z]
  exact ⟨last,a.concat y,rfl⟩

end Cubic
#print axioms Cubic.Meter.leg
