import Threshold
/-!
A crossing is a change of truth value of 4A(t)>t since t−1. Equality
belongs to the nonpositive side. This also detects short reversals that
would disappear from a plot of sampled times.
-/
namespace Blank16
open StripGeometry StripMotion
open Cubic (newAt discoveries discoveries_add)

def switchAt (t : Nat) : Bool :=
  decide (4*area (t-1)>t-1) != decide (4*area t>t)

def change (c : Int) (x : Nat) : Nat :=
  (decide (c+1>0) != decide (c+4*x>0)).toNat

def flips (v : Table) (s : State Nat) (c : Int) : Nat → Nat
  | 0 => 0
  | n+1 => change c (newAt s)+flips v (step (raw v) s) (c+4*newAt s-1) n

theorem flips_add (v : Table) (s : State Nat) (c : Int) (k l : Nat) :
    flips v s c (k+l)=flips v s c k+flips v (run (raw v) s k) (c+drift v s k) l := by
  induction k generalizing s c with
  | zero => simp [flips,drift,discoveries,run]
  | succ k ih =>
    rw [Nat.succ_add,flips,flips,ih,run,Nat.add_assoc]
    have q : c+drift v s (k+1)=c+4*newAt s-1+drift v (step (raw v) s) k := by
      unfold drift
      rw [discoveries]
      omega
    rw [q]

theorem flips_same {v : Table} {s t : State Nat} {c : Int} {k : Nat}
    {A : Cell→Prop} {o : Cell} (e : Same A o s t) (stay : Within (raw v) A s k) :
    flips v t c k=flips v s c k := by
  induction k generalizing s t c with
  | zero => rfl
  | succ k ih =>
    have old : t.tape t.head.loc=s.tape s.head.loc := by
      rw [e.1];exact e.2 _ (stay 0 (by omega))
    have now : newAt t=newAt s := by simp [newAt,old]
    rw [flips,flips,now,ih (e.next (stay 0 (by omega))) stay.tail]

def crossingCount (t n : Nat) := ((List.range' t n).filter switchAt).length

theorem count_eq {t : Nat} (positive : 0<t) (n : Nat) :
    crossingCount t n=flips rule.cyclic (actual t) (prior t) n := by
  induction n generalizing t with
  | zero => simp [crossingCount,flips]
  | succ n ih =>
    have add : prior t+4*newAt (actual t)-1=prior (t+1) := by
      unfold prior
      rw [extra,area];omega
    have movement : change (prior t) (newAt (actual t))=(switchAt t).toNat := by
      have prev : departed t=area (t-1) := by
        rw [←extra,Nat.sub_add_cancel positive]
      have old : decide (prior t+1>0)=decide (4*area (t-1)>t-1) := by
        unfold prior
        rw [prev]
        exact decide_eq_decide.mpr (by omega)
      have now : decide (prior t+4*newAt (actual t)>0)=decide (4*area t>t) := by
        unfold prior area
        exact decide_eq_decide.mpr (by omega)
      unfold change switchAt
      rw [old,now]
    rw [flips,add,←advance,←ih (by omega),movement]
    unfold crossingCount
    rw [List.range'_succ,List.filter_cons]
    cases switchAt t <;> simp [Nat.add_comm]

def changes (v : Table) : Nat → Packed → Int → Nat
  | 0,_,_ => 0
  | n+1,s,c =>
    let x:=newAt (s.inflate frame)
    change c x + changes v n (Cubic.bump frame v s) (c+4*x-1)

theorem changes_sound {s t : Packed} {n : Nat} {accept : Cell → Bool}
    (valid : Packed.replay frame Sixteen.band.v Sixteen.band.high accept n s=some t)
    (c : Int) :
    flips rule.cyclic (s.inflate frame) c n=changes Sixteen.band.v n s c := by
  induction n generalizing s c with
  | zero => rfl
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
    rw [flips,changes,hs]
    exact congrArg (change c (newAt (s.inflate frame))+·) (ih valid _)



def Tally (c d : Int) (k : Corner) (s : Packed) (w : Corner) (t : Packed) (len tot : Nat→Nat) :=
  ∀ j u, Aligned Sixteen.layout Sixteen.band.P j j k (s.inflate frame) u →
    Aligned Sixteen.layout Sixteen.band.P j j w (t.inflate frame)
      (run (raw rule.cyclic) u (len j)) ∧
    c+drift rule.cyclic u (len j)=d ∧ flips rule.cyclic u c (len j)=tot j

theorem Tally.seq {c d e : Int} {k w y : Corner} {s t r : Packed} {l m p q : Nat→Nat}
    (a : Tally c d k s w t l p) (b : Tally d e w t y r m q) :
    Tally c e k s y r (fun j=>l j+m j) (fun j=>p j+q j) := by
  intro j u h
  obtain ⟨x,t0,d0⟩:=a j u h
  obtain ⟨z,f,g⟩:=b j _ x
  rw [run_add,split_drift,flips_add,d0,t0,g]
  exact ⟨z,by omega,rfl⟩

theorem tally {q : Section} {s t : Packed} {k g : Nat} {c d lo hi : Int} {total : Nat}
    (ok : inspect q s t k g c d lo hi=true) {base : Int}
    (cert : changes Sixteen.band.v k s (base+c)=total) :
    Tally (base+c) (base+d) q.first s q.last t
      (fun j=>(q.extra j j+1)*k) (fun j=>(q.extra j j+1)*total) := by
  intro j u h
  obtain ⟨last,gain,_⟩:=street ok j u h
  refine ⟨last,by omega,?_⟩
  simp only [inspect,Bool.and_eq_true,decide_eq_true_eq] at ok
  obtain ⟨⟨meter,_⟩,_,_,repeats⟩:=ok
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
  have count (l : Nat) (le : l≤q.extra j j+1) :
      flips rule.cyclic u (base+c) (l*k)=l*total := by
    induction l with
    | zero => simp [flips]
    | succ m ih =>
      have bound:m≤q.extra j j:=by omega
      have copyValue : 4*(m*g)=m*k := by
        rcases repeats with f|f
        · have e : q.extra j j=0 := by cases q <;> simp [Section.extra] at *
          rw [show m=0 by omega];simp
        · rw [←f];grind
      have seen:=Cubic.multiply cp witness.outside sub inside h.2 start glue m
        (Nat.le_succ_of_le bound)
      rw [Cubic.fresh_sound Sixteen.band.low compatible valid,value] at seen
      obtain ⟨partial0,hd,_⟩:=cp.prefix_copies _ _ _ k witness.outside sub inside h.2 start glue m bound
      have sync:=cp.aligned _ _ _ k sub bound partial0 hd
      have zero : drift rule.cyclic u (m*k)=0 := by unfold drift;rw [seen];omega
      rw [Nat.succ_mul,Nat.succ_mul,flips_add,ih (by omega),zero,Int.add_zero,
        flips_same sync inside]
      exact congrArg (m*total+·) ((changes_sound valid _).trans cert)
  exact count _ (Nat.le_refl _)

end Blank16
#print axioms Blank16.tally
