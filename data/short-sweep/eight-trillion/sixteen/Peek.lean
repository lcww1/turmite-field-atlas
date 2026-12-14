import Corners
/-!
Exact observations strictly inside a lifted section. Full copies of
the section are followed by a prefix of the next one. All counts use
the old label at the terminal head.
-/
namespace Blank16
open StripGeometry StripMotion
open Cubic (Meter discoveries discoveries_add newAt)
open Cubic.Tape (admits check)

def Found (v : Table) (s : State Nat) (k : Nat) (p : Pose) (old gain : Nat) :=
  (run (raw v) s k).head=p ∧
  (run (raw v) s k).tape p.loc=old ∧ discoveries v s k=gain

def look (b : Band) (q : Section) (i : Int) (s : Packed)
    (r : Nat) (p : Pose) (old gain : Nat) :=
  match Packed.replay b.frame b.v b.high (admits b q i) r s with
  | none => false
  | some t =>
    decide (t.head=p) && decide ((t.inflate b.frame).tape p.loc=old) &&
      decide (Cubic.fresh b.frame b.v r s=gain)

theorem read {b : Band} {q : Section} {i : Int} {s : Packed} {r : Nat} {p : Pose}
    {old gain : Nat} {v : Table}
    (compatible : ∀ n,n≤b.high → v n=b.v n)
    (ok : look b q i s r p old gain=true) :
    Found v (s.inflate b.frame) r p old gain := by
  unfold look at ok
  split at ok <;> try contradiction
  rename_i t valid
  have e:=(Packed.sound b.low compatible valid).1
  simp only [Bool.and_eq_true,decide_eq_true_eq] at ok
  unfold Found
  rw [e,Cubic.fresh_sound b.low compatible valid]
  exact ⟨ok.1.1,ok.1.2,ok.2⟩

theorem local_read {b : Band} {q : Section} {i : Int} {s t : Packed}
    {k g j l r old a : Nat} {p : Pose} {v : Table}
    (compatible : ∀ n,n≤b.high → v n=b.v n)
    (meter : check b q i s t k g=true)
    (copy : l≤q.extra j j) (short : r<k)
    (obs : look b q i s r p old a=true)
    {u : State Nat}
    (aligned : Aligned b.plan b.P j j q.first (s.inflate b.frame) u) :
    Found v u (l*k+r) (p.shift (q.delta b.plan j j l)) old (l*g+a) := by
  have f:=read compatible obs
  simp only [check,Bool.and_eq_true,decide_eq_true_eq] at meter
  obtain ⟨⟨valid,join⟩,value⟩:=meter
  have ⟨step0,inside⟩:=Packed.sound b.low compatible valid
  let A:=fun z=>admits b q i z=true
  have foot : ∀ z,A z→q.Foot b.plan z :=
    fun _ h=>by simp [A,admits,Band.valid] at h;exact h.1.2
  have sub : ∀ z,A z→b.P z :=
    fun _ h=>by simp [A,admits,Band.valid] at h;exact h.1.1
  have out : ∀ z,b.P z→b.plan.Exterior 0 z := fun _ h=>(b.bounded h).2.1
  let cp:=Section.copies foot j j
  have start : u.head=(s.inflate b.frame).head.shift (cp.offset 0) := by
    change u.head=(s.inflate b.frame).head.shift (q.delta b.plan j j 0)
    rw [q.start_delta,aligned.1]
  have chain : ∀ m,m<cp.last→
      (run (raw v) (s.inflate b.frame) k).head.shift (cp.offset m)=
        (s.inflate b.frame).head.shift (cp.offset (m+1)) := by
    intro m hm
    rw [step0]
    exact Section.joined join hm
  have measured:=Cubic.multiply cp out sub inside aligned.2 start chain l
    (Nat.le_succ_of_le copy)
  rw [Cubic.fresh_sound b.low compatible valid,value] at measured
  obtain ⟨before,head,_⟩:=cp.prefix_copies _ _ _ k out sub inside aligned.2 start chain l copy
  have together:=cp.aligned _ _ _ k sub copy before head
  have shorter : Within (raw v) A (s.inflate b.frame) r :=
    fun m hm=>inside m (Nat.lt_trans hm short)
  have pos:=(together.move shorter).1
  rw [f.1] at pos
  have atEnd:=(together.move shorter).2 p.loc (by rw [←f.1];exact inside r short)
  rw [f.2.1] at atEnd
  unfold Found
  rw [run_add,discoveries_add,measured,Cubic.mirror together shorter,f.2.2]
  exact ⟨pos,atEnd,rfl⟩

def Part (s : Packed) (c : Corner) (length gain : Nat→Nat) :=
  ∀ j u,Aligned Sixteen.layout Sixteen.band.P j j NW (Sixteen.s0.inflate frame) u →
    Aligned Sixteen.layout Sixteen.band.P j j c (s.inflate frame)
      (run (raw rule.cyclic) u (length j)) ∧
    discoveries rule.cyclic u (length j)=gain j

theorem firstPart : Part Sixteen.s0 NW (fun _=>0) (fun _=>0) :=
  fun _ _ h=>⟨h,rfl⟩

theorem Part.thenDo {s t : Packed} {c d : Corner} {length gain l g : Nat→Nat}
    {i : Int} (f : Part s c length gain)
    (e : Meter Sixteen.layout Sixteen.band.P rule.cyclic i c (s.inflate frame)
      d (t.inflate frame) l g) :
    Part t d (fun j=>length j+l j) (fun j=>gain j+g j) := by
  intro j u h
  obtain ⟨a,b⟩:=f j u h
  obtain ⟨p,_,q⟩:=e j _ a
  rw [run_add,discoveries_add,b,q]
  exact ⟨p,rfl⟩

def Sample (t total : Nat) (p : Pose) (old : Nat) :=
  (physical t).head=p ∧ (actual t).tape p.loc=old ∧ area t=total

theorem Input.sample (h : Input) {q : Section} {i : Int} {s t : Packed}
    {length gain : Nat→Nat} {k g j l r old a time cells : Nat} {p y : Pose}
    (part : Part s q.first length gain)
    (meter : check Sixteen.band q i s t k g=true)
    (copy : l≤q.extra j j) (short : r<k)
    (obs : look Sixteen.band q i s r p old a=true)
    (clock : time=((arrival+evenTime j)+length j)+(l*k+r))
    (total : cells=evenSize j+gain j+(l*g+a)+(if old=0 then 1 else 0))
    (pose : y=p.shift (q.delta Sixteen.band.plan j j l)) :
    Sample time cells y old := by
  obtain ⟨b,c⟩:=part j _ (h.aligned j)
  obtain ⟨e,f,u⟩:=local_read compatible meter copy short obs b
  rw [←actual_add,←actual_add] at e f
  rw [←clock,←pose] at e f
  have gainEq : departed time=evenSize j+gain j+(l*g+a) := by
    have low:=(h.both j).1.count
    rw [clock]
    unfold departed
    rw [discoveries_add,discoveries_add]
    rw [←actual_add] at u
    change departed (arrival+evenTime j) + discoveries rule.cyclic (actual _) _ +
      discoveries rule.cyclic (actual _) _ = _
    rw [low,c,u]
  refine ⟨by rw [heads];exact e,f,?_⟩
  rw [area,gainEq,newAt,e,f,total]

end Blank16
#print axioms Blank16.Input.sample
