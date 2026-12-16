import DPeriod

/-!
# Canonical choice of the starting point

Two equal cyclic lists of turns differ by a cut. A cut of a translated
period changes its initial pose but leaves its displacement unchanged.
That forces the rotation between two realisations to be trivial. The
three ground-line departures then rule out any internal cut, using their
actual abscissas rather than absolute time or any seed convention.
-/
namespace Diagonal
open Dir

def turns (s : Trace) := s.map Prod.snd

def Cyclic (s t : List Bool) : Prop := ∃ a b, s=a++b ∧ t=b++a

structure Canonical (f : Policy) (p : Nat) (s : Trace) : Prop extends Witness f p s where
  nonneg : ∀ h<0, line h s=[]

theorem joins_split {s t : Trace} {a b : Pose} (h : joins a (s++t) b=true) :
    ∃ z, joins a s z=true ∧ joins z t b=true := by
  induction s generalizing a with
  | nil => exact ⟨a,by simp [joins],h⟩
  | cons e s ih =>
    simp only [List.cons_append,joins,Bool.and_eq_true] at h
    obtain ⟨z,u,v⟩ := ih h.2
    exact ⟨z,Bool.and_eq_true_iff.mpr ⟨h.1,u⟩,v⟩

theorem unique_path {s t : Trace} {a b c : Pose} (hs : joins a s b=true)
    (ht : joins a t c=true) (he : turns s=turns t) : s=t ∧ b=c := by
  induction s generalizing a t with
  | nil =>
    simp [turns] at he
    subst t
    simp [joins] at hs ht
    exact ⟨rfl,hs.symm.trans ht⟩
  | cons e s ih =>
    rcases e with ⟨v,d⟩
    cases t with
    | nil => simp [turns] at he
    | cons q t =>
      rcases q with ⟨w,u⟩
      simp only [turns,List.map_cons,List.cons.injEq] at he
      simp only [joins,Bool.and_eq_true,beq_iff_eq] at hs ht
      have h1 := hs.1
      have h2 := ht.1
      have h3 := he.1
      subst v w u
      obtain ⟨eq,fin⟩ := ih hs.2 ht.2 he.2
      exact ⟨by rw [eq],fin⟩

/-- Rotate and translate so that the south-facing origin is carried to z. -/
def facing (d : Dir) : Dir → Dir :=
  match d with
  | S => id
  | W => fun v => match v with | N => E | E => S | S => W | W => N
  | N => fun v => match v with | N => S | E => W | S => N | W => E
  | E => fun v => match v with | N => W | E => N | S => E | W => S

def placeAt (z a : Pose) : Pose :=
  match z.d with
  | S => a.shift z.h z.x
  | N => ⟨z.h-a.h,z.x-a.x,facing N a.d⟩
  | W => ⟨z.h+a.h-2*a.x,z.x+a.h-a.x,facing W a.d⟩
  | E => ⟨z.h+2*a.x-a.h,z.x+a.x-a.h,facing E a.d⟩

theorem starts (z : Pose) : placeAt z origin = z := by
  rcases z with ⟨h,x,d⟩
  cases d <;> simp [placeAt,origin,facing,Pose.shift]

theorem rotate_move (z a : Pose) (b : Bool) :
    advance (placeAt z a) b = placeAt z (advance a b) := by
  rcases z with ⟨h,x,d⟩
  rcases a with ⟨j,k,e⟩
  cases d <;> cases e <;> cases b <;> simp [advance,turn,placeAt,facing,Pose.shift] <;> omega

def placeTrace (z : Pose) (t : Trace) := t.map fun e => (placeAt z e.1,e.2)

theorem placed (z : Pose) {t : Trace} {a b : Pose} (ok : joins a t b=true) :
    joins (placeAt z a) (placeTrace z t) (placeAt z b)=true := by
  induction t generalizing a with
  | nil =>
    simp [joins] at ok
    simp [placeTrace,joins,ok]
  | cons e t ih =>
    simp only [joins,Bool.and_eq_true,beq_iff_eq] at ok
    simp only [placeTrace,List.map_cons,joins,Bool.and_eq_true,beq_iff_eq,rotate_move]
    exact ⟨congrArg _ ok.1,ih ok.2⟩

theorem orientation {z : Pose} (h : z.shift 0 (-2) = placeAt z endpoint) : z.d=S := by
  rcases z with ⟨y,x,d⟩
  cases d <;> simp [placeAt,Pose.shift,endpoint,facing] at h ⊢ <;> omega

theorem at_start {s : Trace} {a b : Pose} (h : joins a s b=true) (e : a.h=0)
    (empty : line 0 s=[]) : s=[] := by
  cases s with
  | nil => rfl
  | cons q s =>
    simp only [joins,Bool.and_eq_true,beq_iff_eq] at h
    simp [line,h.1,e] at empty

theorem floor_cut {u v : Row} {x : Int}
    (e : u++v=[(0,false),(0,false),(1,false)])
    (r : v ++ u.map (fun z => (z.1+(-2),z.2)) =
      [(x,false),(x,false),(1+x,false)]) : u=[] ∨ v=[] := by
  cases u with
  | nil => exact .inl rfl
  | cons a u =>
    cases u with
    | nil =>
      simp at e
      obtain ⟨rfl,rfl⟩ := e
      simp at r
      omega
    | cons b u =>
      cases u with
      | nil =>
        simp at e
        obtain ⟨rfl,rfl,rfl⟩ := e
        simp at r
        omega
      | cons c u =>
        simp at e
        exact .inr e.2.2.2.2

theorem ground_eq {a b t : Trace} {z : Pose} {p : Nat} {f : Policy}
    (s1 : Canonical f p (a++b)) (s2 : Canonical f p t)
    (matchTrace : b++shift a 0 (-2)=shift t z.h z.x) :
    z.h=0 ∧ (line 0 a=[] ∨ line 0 b=[]) := by
  have e := s1.floor
  rw [line_append] at e
  have eq (j : Int) := congrArg (line j) matchTrace
  simp only [line_append,line_shift,Int.sub_zero] at eq
  have pos : z.h≥0 := by
    by_cases neg : z.h<0
    · have m := s1.nonneg _ neg
      rw [line_append,List.append_eq_nil_iff] at m
      have a0 := eq z.h
      simp [m.1,m.2,s2.floor] at a0
    · omega
  have height : z.h=0 := by
    by_cases high : z.h>0
    · have m := s2.nonneg (0-z.h) (by omega)
      have a0 := eq 0
      rw [m] at a0
      simp at a0
      simp [a0.1,a0.2] at e
    · omega
  have a0 := eq 0
  rw [height,Int.sub_zero,s2.floor] at a0
  refine ⟨height,floor_cut (x:=z.x) e ?_⟩
  simpa using a0

theorem canonical_unique {s t : Trace} {p : Nat} {f : Policy}
    (s1 : Canonical f p s) (s2 : Canonical f p t)
    (cy : Cyclic (turns s) (turns t)) : s=t := by
  obtain ⟨a,b,ha,hb⟩ := cy
  obtain ⟨l,r,rfl,ea,eb⟩ := List.map_eq_append_iff.mp ha
  obtain ⟨z,left,right⟩ := joins_split s1.path
  have back := joins_shift 0 (-2) left
  have path := joins_append right back
  have placed' := placed z s2.path
  rw [starts] at placed'
  have same : turns (r++shift l 0 (-2)) = turns (placeTrace z t) := by
    rw [← ea,← eb] at hb
    simpa [turns,shift,placeTrace,List.map_map,Function.comp_def] using hb.symm
  obtain ⟨equal,ending⟩ := unique_path path placed' same
  have hz := orientation ending
  have rotated : placeTrace z t = shift t z.h z.x := by
    simp [placeTrace,shift,placeAt,hz]
  rw [rotated] at equal
  obtain ⟨zero,options⟩ := ground_eq (z:=z) s1 s2 equal
  apply (unique_path s1.path s2.path _).1
  rw [← ea,← eb] at hb
  rcases options with el|er
  · have hl := at_start left rfl el
    simpa [turns,hl] using hb.symm
  · have hr := at_start right zero er
    simpa [turns,hr] using hb.symm

end Diagonal
