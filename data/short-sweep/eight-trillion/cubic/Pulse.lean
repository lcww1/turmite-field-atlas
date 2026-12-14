import Checkpoints
/-!
One event consists of whole all-left loops, at most three other left
turns and an optional concluding right turn. The dependence on the
number of loops is verified by induction.
-/
namespace Cubic
open StripMotion StripGeometry

def below (z : Cell) := z.2 < 10
def beginPose : Pose := ⟨(0,0),(0,1)⟩
def topPose : Pose := ⟨(-6,10),(0,1)⟩
def blank : State Nat := ⟨beginPose,fun _ => 0⟩

def rights (v : Table) (s : State Nat) : Nat → Nat
  | 0 => 0
  | n+1 => (v (s.tape s.head.loc)).toNat + rights v (step (raw v) s) n

theorem rights_add (v : Table) (s : State Nat) (i j : Nat) :
    rights v s (i+j)=rights v s i + rights v (run (raw v) s i) j := by
  induction i generalizing s with
  | zero => simp [run,rights]
  | succ i ih => rw [Nat.succ_add,run,rights,rights,ih,Nat.add_assoc]

structure Trip (v : Table) (s : State Nat) (d : Nat) (t : State Nat) (r : Nat) : Prop where
  path : run (raw v) s d=t
  bound : Within (raw v) below s d
  count : rights v s d=r

variable {v : Table} {b c : Nat} {s t u : State Nat}

theorem Trip.thenDo {i j} (a : Trip v s b t i) (h : Trip v t c u j) : Trip v s (b+c) u (i+j) := by
  exact ⟨by rw [run_add,a.path,h.path],a.bound.concat (a.path.symm ▸ h.bound),
    by rw [rights_add,a.path,a.count,h.count]⟩

theorem Trip.empty (s : State Nat) : Trip v s 0 s 0 := ⟨rfl,fun _ e => by omega,rfl⟩

def go (p : Pose) (r : Bool) : Pose := ⟨add p.loc (turn r p.dir),turn r p.dir⟩
def L (p : Pose) := go p false
def charge (g : Board Nat) (z : Cell) (n : Nat) : Board Nat :=
  fun y => g y + if y=z then n else 0

@[simp] theorem charge_self (g : Board Nat) (z : Cell) (n : Nat) :
    charge g z n z=g z+n := by simp [charge]

@[simp] theorem charge_other (g : Board Nat) {y z : Cell} (n : Nat) (h : y≠z) :
    charge g z n y=g y := by simp [charge,h]

@[simp] theorem charge_empty (g : Board Nat) (z : Cell) : charge g z 0=g := by
  funext
  simp [charge]

theorem Trip.one (g : Board Nat) (p : Pose) (r : Bool)
    (e : v (g p.loc)=r) (h : below p.loc) :
    Trip v ⟨p,g⟩ 1 ⟨go p r,charge g p.loc 1⟩ r.toNat := by
  refine ⟨?_,?_,by simp [rights,e]⟩
  · simp only [run,step,go,raw,e]
    congr 1
    funext y
    unfold write charge
    split <;> simp_all
  · intro i hi
    have : i=0 := by omega
    subst i
    exact h

def Reads (v : Table) (z : Cell) (n m : Nat) (r : Bool) : Prop :=
  (0<m ∨ r=true → below z) ∧ (∀ i,i<m → v (n+i)=false) ∧ (r=true → v (n+m)=true)

variable {z : Cell} {m a : Nat} {r : Bool}
theorem Reads.next (h : Reads v z a (m+1) r) : Reads v z (a+1) m r := by
  refine ⟨fun _ => h.1 (Or.inl (by omega)),?_,?_⟩
  · intro i hi
    rw [show a+1+i=a+(i+1) by omega]
    exact h.2.1 _ (by omega)
  · intro e
    rw [show a+1+m=a+(m+1) by omega]
    exact h.2.2 e

theorem Reads.left {p : Pose} {g : Board Nat} (h : Reads v p.loc (g p.loc) (m+1) r) :
    Trip v ⟨p,g⟩ 1 ⟨L p,charge g p.loc 1⟩ 0 :=
  Trip.one _ _ _ (h.2.1 0 (by omega)) (h.1 (Or.inl (by omega)))

theorem Reads.finish {p : Pose} {g : Board Nat} (h : Reads v p.loc (g p.loc) 0 r) :
    Trip v ⟨p,g⟩ r.toNat
      ⟨if r then go p true else p,charge g p.loc r.toNat⟩ r.toNat := by
  cases r
  · simpa using (Trip.empty (v:=v) (State.mk p g))
  · exact Trip.one _ _ _ (h.2.2 rfl) (h.1 (Or.inr rfl))

def four (g : Board Nat) (p : Pose) (a b c d : Nat) : Board Nat :=
  charge (charge (charge (charge g p.loc a) (L p).loc b)
    (L (L p)).loc c) (L (L (L p))).loc d

def Distinct (p : Pose) : Prop :=
  p.loc≠(L p).loc ∧ p.loc≠(L (L p)).loc ∧ p.loc≠(L (L (L p))).loc ∧
  (L p).loc≠(L (L p)).loc ∧ (L p).loc≠(L (L (L p))).loc ∧
  (L (L p)).loc≠(L (L (L p))).loc

instance (p : Pose) : Decidable (Distinct p) := by unfold Distinct;infer_instance

theorem loop (p : Pose) : L (L (L (L p)))=p := by
  rcases p with ⟨⟨x,y⟩,a,b⟩
  simp [L,go,add,turn]
  all_goals omega

def left (q j i : Nat) := q + (decide (i<j)).toNat
def right (j i : Nat) (r : Bool) := decide (i=j) && r
def gain (q j i : Nat) (r : Bool) := left q j i + (right j i r).toNat
def target (p : Pose) (j : Nat) (r : Bool) : Pose :=
  let t := match j with
    | 0 => p
    | 1 => L p
    | 2 => L (L p)
    | _ => L (L (L p))
  if r then go t true else t

def fourGain (g : Board Nat) (p : Pose) (q j : Nat) (r : Bool) :=
  four g p (gain q j 0 r) (gain q j 1 r) (gain q j 2 r) (gain q j 3 r)

theorem four_after (g : Board Nat) (p : Pose) (q j : Nat) (r : Bool) :
    fourGain (four g p 1 1 1 1) p q j r=fourGain g p (q+1) j r := by
  funext z
  simp only [fourGain,four,charge,gain,left]
  grind

set_option maxHeartbeats 2000000

theorem event {p : Pose} {q j : Nat} (hj : j<4) (hd : Distinct p) (g : Board Nat)
    (h0 : Reads v p.loc (g p.loc) (left q j 0) (right j 0 r))
    (h1 : Reads v (L p).loc (g (L p).loc) (left q j 1) (right j 1 r))
    (h2 : Reads v (L (L p)).loc (g (L (L p)).loc) (left q j 2) (right j 2 r))
    (h3 : Reads v (L (L (L p))).loc (g (L (L (L p))).loc) (left q j 3) (right j 3 r)) :
    Trip v ⟨p,g⟩ (4*q+j+r.toNat) ⟨target p j r,fourGain g p q j r⟩ r.toNat := by
  obtain ⟨ab,ac,ad,bc,bd,cd⟩:=hd
  induction q generalizing g with
  | zero =>
    have cases : j=0 ∨ j=1 ∨ j=2 ∨ j=3 := by omega
    rcases cases with e|e|e|e <;> subst j
    · simpa [target,fourGain,four,gain,right,left] using h0.finish (g:=g) (p:=p)
    · have one:=h0.left (g:=g) (p:=p)
      have two:=Reads.finish (g:=charge g p.loc 1) (p:=L p) (v:=v) (r:=r)
        (by simpa [ab.symm,right,left] using h1)
      simpa [target,fourGain,four,gain,right,left] using one.thenDo two
    · have one:=h0.left (g:=g) (p:=p)
      have two:=Reads.left (g:=charge g p.loc 1) (p:=L p) (v:=v) (m:=0) (r:=false)
        (by simpa [ab.symm,right,left] using h1)
      have three:=Reads.finish (g:=charge (charge g p.loc 1) (L p).loc 1) (p:=L (L p))
        (v:=v) (r:=r) (by simpa [bc.symm,ac.symm,right,left] using h2)
      simpa [target,fourGain,four,gain,right,left] using (one.thenDo two).thenDo three
    · have one:=h0.left (g:=g) (p:=p)
      have two:=Reads.left (g:=charge g p.loc 1) (p:=L p) (v:=v) (m:=0) (r:=false)
        (by simpa [ab.symm,right,left] using h1)
      have three:=Reads.left (g:=charge (charge g p.loc 1) (L p).loc 1) (p:=L (L p))
        (v:=v) (r:=false) (m:=0) (by simpa [bc.symm,ac.symm,right,left] using h2)
      have last:=Reads.finish (g:=charge (charge (charge g p.loc 1) (L p).loc 1)
        (L (L p)).loc 1) (p:=L (L (L p))) (v:=v) (r:=r)
        (by simpa [cd.symm,bd.symm,ad.symm,right,left] using h3)
      simpa [target,fourGain,four,gain,right,left] using
        ((one.thenDo two).thenDo three).thenDo last
  | succ q ih =>
    have grow (i) : left (q+1) j i=left q j i+1 := by unfold left;omega
    rw [grow] at h0 h1 h2 h3
    have one:=h0.left (g:=g) (p:=p)
    have two:=Reads.left (g:=charge g p.loc 1) (p:=L p) (v:=v)
      (m:=left q j 1) (r:=right j 1 r) (by simpa [ab.symm] using h1)
    have three:=Reads.left (g:=charge (charge g p.loc 1) (L p).loc 1) (p:=L (L p))
      (v:=v) (m:=left q j 2) (r:=right j 2 r) (by simpa [bc.symm,ac.symm] using h2)
    have last:=Reads.left (g:=charge (charge (charge g p.loc 1) (L p).loc 1)
      (L (L p)).loc 1) (p:=L (L (L p))) (v:=v) (m:=left q j 3) (r:=right j 3 r)
      (by simpa [cd.symm,bd.symm,ad.symm] using h3)
    have lap:=((one.thenDo two).thenDo three).thenDo last
    rw [loop] at lap
    have rest:= ih (four g p 1 1 1 1)
      (by simpa [four,ad,ac,ab] using h0.next)
      (by simpa [four,bd,bc,ab.symm] using h1.next)
      (by simpa [four,cd,bc.symm,ac.symm] using h2.next)
      (by simpa [four,cd.symm,bd.symm,ad.symm] using h3.next)
    rw [four_after] at rest
    rw [show 4*(q+1)+j+r.toNat=(1+1+1+1)+(4*q+j+r.toNat) by omega]
    simpa only [Nat.zero_add] using lap.thenDo rest
end Cubic
#print axioms Cubic.event
