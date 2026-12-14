import Boxes
/-! Transport an entire segment's bounding rectangle, terminal excluded. -/
namespace Blank16
open StripGeometry StripMotion

theorem lifted {j : Nat} {z y : Cell} {b : Box} (h : b.has z)
    (f : Sixteen.layout.Stretch j j z y) : (b.grow j).has y := by
  have near {c x v : Int} (a : Axis Sixteen.layout.step c j x v) :
      x-2*j≤v ∧ v≤x+2*j := by
    change Axis 2 c j x v at a
    rcases a with q|q|⟨_,_,i,le,e⟩ <;> simp only [span] at * <;> omega
  have l:=near f.1
  have u:=near f.2
  simp only [Box.grow,Box.has] at *
  omega

def Track (b : Box) (c : Corner) (s : Packed) (d : Corner) (t : Packed)
    (length : Nat→Nat) :=
  ∀ (j : Nat) (u : State Nat),
    Aligned Sixteen.layout Sixteen.band.P j j c (s.inflate frame) u →
    Aligned Sixteen.layout Sixteen.band.P j j d (t.inflate frame)
      (run (raw rule.cyclic) u (length j)) ∧
    Within (raw rule.cyclic) (b.grow j).has u (length j)

def accepts (b : Box) (q : Section) (z : Cell) :=
  Sixteen.band.valid q z && decide (b.has z)

def test (b : Box) (q : Section) (s t : Packed) (n : Nat) :=
  decide (Packed.replay frame Sixteen.band.v Sixteen.band.high (accepts b q) n s=some t) &&
  decide (q.Join Sixteen.layout s.head t.head)

theorem track {q : Section} {b : Box} {s t : Packed} {n : Nat}
    (ok : test b q s t n=true) :
    Track b q.first s q.last t (fun j=>(q.extra j j+1)*n) := by
  simp only [test,Bool.and_eq_true,decide_eq_true_eq] at ok
  obtain ⟨step0,pass⟩:=Packed.sound Sixteen.band.low compatible ok.1
  let A:=fun z=>accepts b q z=true
  have foot : ∀ z,A z→q.Foot Sixteen.layout z :=
    fun _ h=>by simp [A,accepts,Band.valid] at h;exact h.1.2
  have sub : ∀ z,A z→Sixteen.band.P z :=
    fun _ h=>by simp [A,accepts,Band.valid] at h;exact h.1.1
  have edge : ∀ z,A z→b.has z :=
    fun _ h=>by simp [A,accepts] at h;exact h.2
  have out : ∀ z,Sixteen.band.P z→Sixteen.layout.Exterior 0 z :=
    fun _ h=>(Sixteen.band.bounded h).2.1
  have join : q.Join Sixteen.layout (s.inflate frame).head
      (run (raw rule.cyclic) (s.inflate frame) n).head := by
    rw [step0];exact ok.2
  intro j u h
  let cp:=Section.copies foot j j
  have start : u.head=(s.inflate frame).head.shift (cp.offset 0) := by
    change u.head=(s.inflate frame).head.shift (q.delta Sixteen.layout j j 0)
    rw [q.start_delta,h.1]
  have chain : ∀ i,i<cp.last→
      (run (raw rule.cyclic) (s.inflate frame) n).head.shift (cp.offset i)=
        (s.inflate frame).head.shift (cp.offset (i+1)) :=
    fun _ hi=>Section.joined join hi
  have align:=(Checked.leg q _ n A sub foot pass join).transport out h
  rw [step0] at align
  refine ⟨align.1,?_⟩
  obtain ⟨partial0,hd,seg⟩:=cp.prefix_copies _ _ _ n out sub pass h.2 start chain cp.last
    (Nat.le_refl _)
  have sync:=cp.aligned _ _ _ n sub (Nat.le_refl _) partial0 hd
  have all : Within (raw rule.cyclic) (StripMotion.Image Sixteen.layout j j A)
      u ((cp.last+1)*n) := by
    rw [Nat.succ_mul]
    apply seg.concat
    refine (sync.passage pass).weaken ?_
    rintro y ⟨z,hz,e⟩
    exact ⟨z,hz,(cp.cover z hz y).mpr ⟨cp.last,Nat.le_refl _,e⟩⟩
  refine all.weaken ?_
  rintro z ⟨w,hw,e⟩
  exact lifted (edge w hw) e

theorem Track.seq {b : Box} {s t u : Packed} {c d e : Corner} {l m : Nat→Nat}
    (f : Track b c s d t l) (g : Track b d t e u m) :
    Track b c s e u (fun j=>l j+m j) := by
  intro j v h
  obtain ⟨a,p⟩:=f j v h
  obtain ⟨b,q⟩:=g j _ a
  rw [run_add]
  exact ⟨b,p.concat q⟩

theorem Track.advance {b next : Box} {s t : Packed} {c d : Corner} {l : Nat→Nat}
    {j i r : Nat} (f : Track b c s d t l)
    (a : Aligned Sixteen.layout Sixteen.band.P j j c (s.inflate frame) (actual i))
    (bound : Exact i (b.grow j))
    (time : i+l j=r)
    (shift : (b.grow j).includeOne
      (t.head.shift (d.shift Sixteen.layout j j)).loc=next.grow j) :
    Aligned Sixteen.layout Sixteen.band.P j j d (t.inflate frame) (actual r) ∧
    Exact r (next.grow j) ∧ ∀ k,i≤k→k<r→Exact k (b.grow j) := by
  obtain ⟨after,pass⟩:=f j _ a
  rw [←actual_add,time] at after
  have all:=bound.through pass
  rw [time,position,after.1] at all
  change Exact r ((b.grow j).includeOne (t.head.shift (d.shift Sixteen.layout j j)).loc) at all
  rw [shift] at all
  exact ⟨after,all,fun k low high=>bound.along pass low (by omega)⟩

end Blank16
#print axioms Blank16.track
