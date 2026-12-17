import Volume
/-! An occupancy identity for the physical 19-letter walk, and the
clock consequence of the observed four profiles. There is no claim
that the profiles hold at every column or beyond any tested scale. -/
namespace Inventory
open StripGeometry StripMotion

def literal : Word := ⟨19,by decide,fun c=>c==2 || c==4 || c==5 || c==9⟩
def origin : State Nat := ⟨⟨(0,0),(0,-1)⟩,fun _=>0⟩
def atTime (t : Nat) := run literal.physical origin t
def whereAt (t : Nat) := (atTime t).head.loc
def ink (t : Nat) := (atTime t).tape
def readAt (t : Nat) := ink t (whereAt t)

theorem update (t : Nat) (z : Cell) :
    ink (t+1) z = if z=whereAt t then (readAt t+1)%19 else ink t z := by
  unfold ink atTime
  rw [run_add]
  rfl

theorem valid (t : Nat) (z : Cell) : ink t z < 19 := by
  induction t with
  | zero => exact Nat.zero_lt_succ _
  | succ t ih => rw [update]; split <;> omega

def hit (a i : Nat) : Int := if a=i then 1 else 0
def seen : Nat → Nat → Int
  | 0,_ => 0
  | t+1,i => seen t i + hit (readAt t) i

def pop (t i : Nat) : Int := seen t (i-1)-seen t i

/-- For positive colours pop is the actual number of sites in that
colour. Only departures before t are included. -/
theorem census (i : Nat) (hi : 0<i) (lim : i<19) (t : Nat) :
    ∃ zs : List Cell, zs.Nodup ∧ (zs.length:Int)=pop t i ∧
      ∀ z, z∈zs ↔ ink t z=i := by
  induction t with
  | zero =>
    refine ⟨[],by simp,rfl,?_⟩
    intro z
    simp [ink,atTime,origin,run]
    omega
  | succ t ih =>
    obtain ⟨zs,nd,len,mem⟩:=ih
    have hv : readAt t < 19 := valid _ _
    have next : pop (t+1) i = pop t i + hit (readAt t) (i-1) - hit (readAt t) i := by
      unfold pop; rw [seen,seen];omega
    by_cases h : readAt t=i
    · have inList : whereAt t ∈ zs := (mem _).mpr h
      have nz:= List.length_pos_of_mem inList
      refine ⟨zs.erase (whereAt t),nd.sublist List.erase_sublist,?_,?_⟩
      · rw [List.length_erase_of_mem inList,next]
        simp [hit,h];omega
      · intro z
        rw [nd.mem_erase_iff,mem,update,h]
        by_cases e : z=whereAt t
        · simp [e];omega
        · simp [e]
    by_cases add : readAt t=i-1
    · have out : whereAt t ∉ zs := fun e=>h ((mem _).mp e)
      refine ⟨whereAt t::zs,List.nodup_cons.mpr ⟨out,nd⟩,?_,?_⟩
      · rw [List.length_cons,next]
        simp [hit,add];omega
      · intro z
        rw [List.mem_cons,mem,update,add]
        by_cases e : z=whereAt t
        · simp [e];omega
        · simp [e]
    · refine ⟨zs,nd,?_,?_⟩
      · rw [next];simp [hit,add,h,len]
      · intro z
        rw [mem,update]
        split
        · rename_i e
          rw [e]
          change readAt t = i ↔ _
          omega
        · rfl

def mass (f : Nat → Int) : Nat → Int
  | 0 => 0
  | n+1 => mass f n+f n

theorem hitOnce (i n : Nat) : mass (hit i) n=if i<n then 1 else 0 := by
  induction n with
  | zero => simp [mass]
  | succ n ih =>
    rw [mass,ih]
    unfold hit
    split <;> split <;> split <;> omega

theorem plus (f g : Nat → Int) (n : Nat) :
    mass (fun i => f i+g i) n=mass f n+mass g n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [mass,ih];omega

theorem total (t : Nat) : mass (seen t) 19=t := by
  induction t with
  | zero => rfl
  | succ t ih =>
    have h : readAt t < 19 := valid _ _
    have e : seen (t+1)=fun i=>seen t i+hit (readAt t) i := by funext i; rfl
    rw [e,plus,ih,hitOnce,ite_eq_left h];omega

/-- End minus start, less the change on the reference interval. -/
structure Pair where
  a : Nat
  b : Nat
  c : Nat
  d : Nat

def Pair.eval (q : Pair) (f : Nat → Int) := f q.b-f q.a-f q.d+f q.c
def Pair.hist (q : Pair) (i : Nat) := q.eval (fun t=>seen t i)
def Pair.stock (q : Pair) (i : Nat) := q.eval (fun t=>pop t i)
def Pair.time (q : Pair) := q.eval (fun t=>t)
def Pair.R (q : Pair) := q.hist 2+q.hist 4+q.hist 5+q.hist 9
def Pair.skip (q : Pair) := q.time-q.hist 8-q.hist 10
def Pair.adjust (q : Pair) := q.time-2*(q.stock 9+q.stock 12)

theorem stockCount (q : Pair) (i : Nat) : q.stock i=q.hist (i-1)-q.hist i := by
  simp only [Pair.stock,pop,Pair.hist,Pair.eval];omega

theorem bracket (q : Pair) (n : Nat) :
    mass q.hist n=q.eval (fun t=>mass (seen t) n) := by
  induction n with
  | zero => simp [mass,Pair.eval]
  | succ n ih =>
    rw [mass,ih]
    simp only [Pair.hist,Pair.eval,mass]
    omega

theorem elapsed (q : Pair) : q.time=mass q.hist 19 := by
  rw [bracket];simp only [total,Pair.time]

inductive Profile where | A | B | C | H deriving DecidableEq

/-- Counts are indexed by physical old colour, with the two sources
of zero added together. An optional transfer e from 5 to 4 covers
the small pre-break exceptions. Both colours turn right. -/
def shape (p : Profile) (D e : Int) : Nat → Int
  | 0 | 1 | 2 | 3 => 2*D
  | 4 => (if p=.A then 2*D else D)+e
  | 5 => (if p=.B then 2*D else D)-e
  | 6 => if p=.A then 2*D else D
  | 7 => if p=.B then 2*D else D
  | 8 => if p=.H then 3*D else D
  | 9 => if p=.A ∨ p=.B then D else 2*D
  | 10 => if p=.H then 2*D else 0
  | 11 => if p=.A ∨ p=.B then 0 else D
  | _ => 0

variable {p : Profile} {D e : Int} {q : Pair}

theorem profile_time (s : q.hist=shape p D e) :
    q.time=(if p=.H then 20*D else 16*D) := by
  rw [elapsed,s]
  cases p <;> simp [mass,shape] <;> omega

theorem clocks (s : q.hist=shape p D e) :
    q.R=6*D ∧ q.skip=15*D ∧ q.adjust=16*D := by
  have t:=profile_time s
  unfold Pair.R Pair.skip Pair.adjust
  rw [stockCount,stockCount,s,t]
  cases p <;> simp [shape] <;> omega

theorem movements (s : q.hist=shape p D e) :
    q.stock 5=q.stock 7+2*e ∧ q.stock 11=q.stock 9 ∧
    (q.stock 7,q.stock 9)=match p with
      | .A => (D,0) | .B => (-D,0) | .C => (0,-D) | .H => (0,D) := by
  cases p <;> simp [stockCount,s,shape] <;> omega

theorem long_iff (s : q.hist=shape p D e) (pos : 0<D) :
    q.time=20*D ↔ q.stock 9=D := by
  have m:=(movements s).2.2
  rw [profile_time s]
  cases p <;> simp at m ⊢ <;> omega

/-- The two occupancy coordinates stay on the square only if the
selected profiles flip their respective bits. -/
theorem switches (s : q.hist=shape p D e) (pos : 0<D) (u v : Int)
    (a : u=0 ∨ u=D) (b : v=0 ∨ v=D)
    (c : u+q.stock 7=0 ∨ u+q.stock 7=D)
    (d : v+q.stock 9=0 ∨ v+q.stock 9=D) :
    (u+q.stock 7=D-u ∧ q.stock 9=0) ∨ (q.stock 7=0 ∧ v+q.stock 9=D-v) := by
  have h:=(movements s).2.2
  cases p <;> simp at h <;> omega

#print axioms census
#print axioms elapsed
#print axioms profile_time
#print axioms clocks
#print axioms movements
#print axioms long_iff
#print axioms switches
end Inventory
