import Laps
/-!
An integer comparison against one visited site per four moves. Fresh
departures are counted through and including the current site, so the
numerator is always four times the actual area minus the physical clock.
-/
namespace Blank16
open StripGeometry StripMotion
open Cubic (discoveries discoveries_add newAt)

def drift (v : Table) (s : State Nat) (n : Nat) : Int :=
  4*(discoveries v s n:Int)-(n:Int)
def testPoint (v : Table) (s : State Nat) (n : Nat) : Int :=
  4*(discoveries v s (n+1):Int)-(n:Int)
def score (t : Nat) : Int := 4*(area t:Int)-(t:Int)
def prior (t : Nat) : Int := 4*(departed t:Int)-(t:Int)

theorem split_drift (v : Table) (s : State Nat) (n m : Nat) :
    drift v s (n+m)=drift v s n+drift v (run (raw v) s n) m := by
  unfold drift
  rw [discoveries_add]
  omega

theorem split_point (v : Table) (s : State Nat) (n m : Nat) :
    testPoint v s (n+m)=drift v s n+testPoint v (run (raw v) s n) m := by
  unfold testPoint drift
  rw [Nat.add_assoc,discoveries_add]
  omega

theorem score_eq (i : Nat) : score i=testPoint rule.cyclic blank i := by
  unfold score testPoint
  rw [←extra]
  rfl

def sweep (v : Table) (lo hi : Int) : Nat → Packed → Int → Bool
  | 0,_,_ => true
  | n+1,s,c =>
    let q:=c+4*(newAt (s.inflate frame):Int)
    decide (lo≤q ∧ q≤hi) && sweep v lo hi n (Cubic.bump frame v s) (q-1)

theorem sweep_sound {s t : Packed} {n : Nat} {accept : Cell→Bool} {c lo hi : Int}
    (valid : Packed.replay frame Sixteen.band.v Sixteen.band.high accept n s=some t)
    (ok : sweep Sixteen.band.v lo hi n s c=true) :
    ∀ j,j<n→
      lo≤c+testPoint rule.cyclic (s.inflate frame) j ∧
      c+testPoint rule.cyclic (s.inflate frame) j≤hi := by
  induction n generalizing s c with
  | zero => intro j lt;omega
  | succ n ih =>
    simp only [Packed.replay] at valid
    split at valid <;> try contradiction
    rename_i guard
    simp only [Bool.and_eq_true,decide_eq_true_eq] at guard
    obtain ⟨⟨_,inside⟩,limit⟩:=guard
    have hs : step (raw rule.cyclic) (s.inflate frame) =
        (Cubic.bump frame Sixteen.band.v s).inflate frame := by
      have old : frame.decode s.code s.head.loc=Panel.digit s.code (frame.slot s.head.loc) := by
        simp [Panel.decode,inside]
      simp only [step,Packed.inflate,raw,Cubic.bump,old,compatible _ limit,
        frame.decode_bump s.code inside (by have:=Sixteen.band.low;omega)]
    simp only [sweep,Bool.and_eq_true,decide_eq_true_eq] at ok
    intro j lt
    cases j with
    | zero =>
      simp only [testPoint,discoveries]
      omega
    | succ j =>
      have q:=ih valid ok.2 j (by omega)
      have p:=split_point rule.cyclic (s.inflate frame) 1 j
      rw [Nat.add_comm,show run (raw rule.cyclic) (s.inflate frame) 1=
        (Cubic.bump frame Sixteen.band.v s).inflate frame from hs] at p
      unfold Cubic.bump at p
      unfold drift at p
      simp only [discoveries] at p
      omega

def Street (c d lo hi : Int) (k : Corner) (s : Packed)
    (w : Corner) (t : Packed) (len : Nat→Nat) :=
  ∀ (j : Nat) u, Aligned Sixteen.layout Sixteen.band.P j j k (s.inflate frame) u →
    Aligned Sixteen.layout Sixteen.band.P j j w (t.inflate frame)
      (run (raw rule.cyclic) u (len j)) ∧
    c+drift rule.cyclic u (len j)=d ∧
    ∀ i,i<len j→lo≤c+testPoint rule.cyclic u i ∧ c+testPoint rule.cyclic u i≤hi

theorem Street.seq {c d e lo hi : Int} {k w y : Corner} {s t r : Packed}
    {l m : Nat→Nat} (a : Street c d lo hi k s w t l) (b : Street d e lo hi w t y r m) :
    Street c e lo hi k s y r (fun j=>l j+m j) := by
  intro j u h
  obtain ⟨x,p,q⟩:=a j u h
  obtain ⟨z,f,g⟩:=b j _ x
  rw [run_add,split_drift]
  refine ⟨z,by omega,?_⟩
  intro i lt
  dsimp only at lt
  by_cases l1:i<l j
  · exact q i l1
  have right:=g (i-l j) (by omega)
  rw [←Nat.add_sub_of_le (Nat.le_of_not_gt l1),split_point]
  omega

def inspect (q : Section) (s t : Packed) (k g : Nat) (c d lo hi : Int) :=
  Cubic.Tape.check Sixteen.band q 100 s t k g &&
  sweep Sixteen.band.v lo hi k s c &&
  decide (0<k ∧ c+4*(g:Int)-(k:Int)=d ∧ (q.extra 1 1=0 ∨ 4*g=k))

theorem street {q : Section} {s t : Packed} {k g : Nat} {c d lo hi : Int}
    (ok : inspect q s t k g c d lo hi=true) :
    Street c d lo hi q.first s q.last t (fun j=>(q.extra j j+1)*k) := by
  simp only [inspect,Bool.and_eq_true,decide_eq_true_eq] at ok
  obtain ⟨⟨meter,win⟩,pos,length,repeats⟩:=ok
  intro j u h
  obtain ⟨last,_,gain⟩:=Cubic.Tape.checked compatible meter j u h
  have copyValue (m : Nat) (bound : m≤q.extra j j) : 4*(m*g)=m*k := by
    rcases repeats with f|f
    · have e : q.extra j j=0 := by cases q <;> simp [Section.extra] at *
      rw [show m=0 by omega];simp
    · rw [←f];grind
  refine ⟨last,?_,?_⟩
  · have z:=copyValue _ (Nat.le_refl _)
    unfold drift
    rw [gain]
    dsimp only
    rw [Nat.succ_mul,Nat.succ_mul]
    omega
  intro i lt
  dsimp only at lt
  simp only [Cubic.Tape.check,Bool.and_eq_true,decide_eq_true_eq] at meter
  obtain ⟨⟨valid,join⟩,value⟩:=meter
  have ⟨step0,inside⟩:=Packed.sound Sixteen.band.low compatible valid
  change run (raw rule.cyclic) (s.inflate frame) k=t.inflate frame at step0
  let A:=fun z=>Cubic.Tape.admits Sixteen.band q 100 z=true
  have foot : ∀ z,A z→q.Foot Sixteen.layout z :=
    fun _ h=>by simp [A,Cubic.Tape.admits,Band.valid] at h;exact h.1.2
  have sub : ∀ z,A z→Sixteen.band.P z :=
    fun _ h=>by simp [A,Cubic.Tape.admits,Band.valid] at h;exact h.1.1
  let cp:=Section.copies foot j j
  have start : u.head=(s.inflate frame).head.shift (cp.offset 0) := by
    change u.head=(s.inflate frame).head.shift (q.delta Sixteen.layout j j 0)
    rw [q.start_delta,h.1]
  have glue : ∀ m,m<cp.last→
      (run (raw rule.cyclic) (s.inflate frame) k).head.shift (cp.offset m)=
        (s.inflate frame).head.shift (cp.offset (m+1)) := by
    intro m hm
    rw [step0];exact Section.joined join hm
  let m:=i/k
  let r:=i%k
  have bound : m≤q.extra j j := by
    exact Nat.le_of_lt_succ ((Nat.div_lt_iff_lt_mul pos).mpr lt)
  have lt':r<k:=Nat.mod_lt i pos
  have seen:=Cubic.multiply cp witness.outside sub inside h.2 start glue m
    (Nat.le_succ_of_le bound)
  rw [Cubic.fresh_sound Sixteen.band.low compatible valid,value] at seen
  obtain ⟨partial0,hd,_⟩:=cp.prefix_copies _ _ _ k witness.outside sub inside h.2 start glue m bound
  have sync:=cp.aligned _ _ _ k sub bound partial0 hd
  have good : Within (raw rule.cyclic) A (s.inflate frame) (r+1) :=
    fun a ha=>inside a (by omega)
  have zero : drift rule.cyclic u (m*k)=0 := by
    unfold drift
    rw [seen]
    have:=copyValue m bound
    omega
  have same : testPoint rule.cyclic (run (raw rule.cyclic) u (m*k)) r =
      testPoint rule.cyclic (s.inflate frame) r := by
    unfold testPoint
    rw [Cubic.mirror sync good];rfl
  have z : m*k+r=i := by rw [Nat.mul_comm];exact Nat.div_add_mod _ _
  rw [←z,split_point,zero,same,Int.zero_add]
  exact sweep_sound valid win r lt'



def Window (a b : Nat) (lo hi : Int) : Prop :=
  ∀ i,a≤i→i<b→lo≤score i ∧ score i≤hi

theorem Street.launch {c d lo hi base : Int} {k w : Corner} {s t : Packed}
    {l : Nat→Nat} {i r j : Nat}
    (f : Street c d lo hi k s w t l)
    (h : Aligned Sixteen.layout Sixteen.band.P j j k (s.inflate frame) (actual i))
    (e : prior i=base+c)
    (time : i+l j=r) :
    Aligned Sixteen.layout Sixteen.band.P j j w (t.inflate frame) (actual r) ∧
    prior r=base+d ∧ Window i r (base+lo) (base+hi) := by
  obtain ⟨a,b,q⟩:=f j _ h
  rw [←actual_add,time] at a
  have count : prior (i+l j)=prior i+drift rule.cyclic (actual i) (l j) :=
    split_drift _ _ _ _
  rw [time] at count
  refine ⟨a,by omega,?_⟩
  intro m low high
  have s:=q (m-i) (by omega)
  have eq : score m=prior i+testPoint rule.cyclic (actual i) (m-i) := by
    rw [score_eq]
    have p:=split_point rule.cyclic blank i (m-i)
    rw [Nat.add_sub_of_le low] at p
    exact p
  omega

end Blank16
#print axioms Blank16.street
#print axioms Blank16.Street.launch
