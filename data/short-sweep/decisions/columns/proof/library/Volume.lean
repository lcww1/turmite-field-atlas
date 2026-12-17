import Motion
/- Adapted from the reflected-square proof. -/
namespace StripMotion
open StripGeometry
def turn (r : Bool) (d : Cell) : Cell := if r then (d.2,-d.1) else (-d.2,d.1)

abbrev Table := Nat → Bool

def raw (v : Table) : Rule Nat := fun n d => (n+1,turn (v n) d)

/-- A nonempty word. The total function bit is consulted only inside
the finite set of colours. True means right. -/
structure Word where
  length : Nat
  pos : 0<length
  bit : Nat → Bool

namespace Word
variable (w : Word)
def cyclic (n : Nat) := w.bit (n%w.length)
def physical : Rule Nat := fun n d => ((n+1)%w.length,turn (w.bit n) d)

def project (s : State Nat) : State Nat := ⟨s.head,fun z=>s.tape z%w.length⟩

theorem next (s : State Nat) :
    w.project (step (raw w.cyclic) s)=step w.physical (w.project s) := by
  unfold project step
  dsimp [physical,raw,cyclic]
  congr 1
  funext z
  unfold write
  split
  · rw [Nat.mod_add_mod]
  · rfl

theorem run_project (s : State Nat) (t : Nat) :
    w.project (run (raw w.cyclic) s t)=run w.physical (w.project s) t := by
  induction t generalizing s with
  | zero => rfl
  | succ t ih => rw [run,run,ih,next]

end Word
def blankWalk : State Nat := ⟨⟨(0,0),(0,1)⟩,fun _ => 0⟩
def pathOf (w : Word) (t : Nat) := (run w.physical blankWalk t).head.loc

theorem project_blankWalk (w : Word) : w.project blankWalk = blankWalk := by
  simp [Word.project,blankWalk]

def charge (s : State Nat) : Nat := if s.tape s.head.loc=0 then 1 else 0

def fresh (w : Rule Nat) (s : State Nat) : Nat → Nat
  | 0 => 0
  | n+1 => charge s + fresh w (step w s) n

theorem fresh_append (w : Rule Nat) (s : State Nat) (n m : Nat) :
    fresh w s (n+m) = fresh w s n + fresh w (run w s n) m := by
  induction n generalizing s with
  | zero => simp [fresh,run]
  | succ n ih =>
    rw [Nat.succ_add,fresh,ih,fresh,run,Nat.add_assoc]

theorem fresh_next (w : Rule Nat) (s : State Nat) (n : Nat) :
    fresh w s (n+1) = fresh w s n + charge (run w s n) := by
  rw [fresh_append]
  simp [fresh]

def Area (w : Word) (t : Nat) := fresh (raw w.cyclic) blankWalk (t+1)

def Territory (w : Word) (t : Nat) (z : Cell) :=
  ∃ i, i≤t ∧ pathOf w i=z

def HasSize (P : Cell → Prop) (n : Nat) :=
  ∃ xs : List Cell, xs.Nodup ∧ xs.length=n ∧ ∀ z,z∈xs ↔ P z

theorem seen_step (v : Table) (s : State Nat) (z : Cell) :
    (step (raw v) s).tape z ≠ 0 ↔ z=s.head.loc ∨ s.tape z≠0 := by
  simp only [step,write,raw]
  split <;> simp_all

theorem support_step (v : Table) (s : State Nat) (n : Nat)
    (sz : HasSize (fun z => s.tape z≠0) n) :
    HasSize (fun z => (step (raw v) s).tape z≠0) (n+charge s) := by
  obtain ⟨xs,nd,ln,h⟩ := sz
  by_cases fresh : s.tape s.head.loc=0
  · refine ⟨s.head.loc::xs,List.nodup_cons.mpr ⟨?_,nd⟩,?_,?_⟩
    · simp [h,fresh]
    · simp [charge,ln,fresh]
    · intro z
      simp only [List.mem_cons,h,seen_step]
  · refine ⟨xs,nd,?_,?_⟩
    · simp [charge,ln,fresh]
    · intro z
      simp only [h,seen_step]
      constructor
      · exact Or.inr
      · rintro (rfl|hz)
        · exact fresh
        · exact hz

theorem support_run (v : Table) (n : Nat) :
    HasSize (fun z => (run (raw v) blankWalk n).tape z≠0)
      (fresh (raw v) blankWalk n) := by
  induction n with
  | zero => exact ⟨[],by simp,rfl,by simp [run,blankWalk]⟩
  | succ n ih =>
    rw [fresh_next]
    have eq : run (raw v) blankWalk (n+1)=step (raw v) (run (raw v) blankWalk n) := by
      rw [run_add];rfl
    rw [eq]
    exact support_step _ _ _ ih

theorem raw_seen (v : Table) (n : Nat) (z : Cell) :
    (run (raw v) blankWalk n).tape z≠0 ↔
    ∃ i, i<n ∧ (run (raw v) blankWalk i).head.loc=z := by
  induction n with
  | zero => simp [run,blankWalk]
  | succ n ih =>
    have eq : run (raw v) blankWalk (n+1)=step (raw v) (run (raw v) blankWalk n) := by
      rw [run_add];rfl
    rw [eq,seen_step,ih]
    constructor
    · rintro (e|⟨i,hi,he⟩)
      · exact ⟨n,by omega,e.symm⟩
      · exact ⟨i,by omega,he⟩
    · rintro ⟨i,hi,he⟩
      by_cases e : i=n
      · exact Or.inl (by rw [←e,he])
      · exact Or.inr ⟨i,by omega,he⟩

theorem area_cardinality (w : Word) (t : Nat) : HasSize (Territory w t) (Area w t) := by
  obtain ⟨xs,hd,len,seen⟩ := support_run w.cyclic (t+1)
  refine ⟨xs,hd,len,?_⟩
  intro z
  simp only [seen,raw_seen]
  have eq (i : Nat) : pathOf w i=(run (raw w.cyclic) blankWalk i).head.loc := by
    have a := w.run_project blankWalk i
    rw [project_blankWalk] at a
    unfold pathOf
    rw [←a]
    rfl
  simp [Territory,eq,Nat.lt_succ_iff]

theorem area_mono (w : Word) {s t : Nat} (le : s≤t) : Area w s ≤ Area w t := by
  unfold Area
  have h := fresh_append (raw w.cyclic) blankWalk (s+1) (t-s)
  rw [show s+1+(t-s)=t+1 by omega] at h
  omega

variable {w : Rule Nat} {p : Plan} {a b n : Nat} {s u : State Nat} {A P : Cell → Prop}

theorem Same.gain {v : Cell} (sync : Same A v s u) (pass : Within w A s n) :
    fresh w u n=fresh w s n := by
  induction n generalizing s u with
  | zero => rfl
  | succ n ih =>
    have inside : A s.head.loc := pass 0 (by omega)
    have k : u.head.loc=add s.head.loc v := congrArg Pose.loc sync.1
    have eq : charge u=charge s := by
      simp only [charge,k,sync.2 _ inside]
    rw [fresh,fresh,eq,ih (sync.next inside) pass.tail]

end StripMotion
