import Copies
/-! Finite checks of corners and passages supply the geometric copy lists. -/
namespace StripMotion
open StripGeometry

structure Corner where
  east : Bool
  north : Bool
deriving DecidableEq, Repr

inductive Section where
  | fixed (vertex : Corner)
  | horizontal (north rightward : Bool)
  | vertical (east upward : Bool)
deriving DecidableEq, Repr

def signed (positive : Bool) (i : Int) := if positive then i else -i

def Corner.shift (c : Corner) (p : Plan) (a b : Nat) : Cell :=
  (signed c.east (span p.step a), signed c.north (span p.step b))

theorem Corner.next (c : Corner) (p : Plan) (a b : Nat) (h : Pose) :
    (h.shift (c.shift p 1 1)).shift (c.shift p a b)=h.shift (c.shift p (a+1) (b+1)) := by
  simp only [Pose.shift,add,Corner.shift,span_next,span_zero,signed]
  split <;> split <;> simp [Pose.mk.injEq,Prod.mk.injEq] <;> omega

def Side (s c : Int) (right : Bool) (x : Int) :=
  if right then c+2*s≤x else x<c

def Middle (s c x : Int) := c≤x ∧ x<c+2*s

def progress (s : Int) (f : Bool) (a i : Nat) :=
  signed f (2*span s i-span s a)

theorem progress_first (s : Int) (f : Bool) (a : Nat) :
    progress s f a 0 = signed (!f) (span s a) := by
  cases f <;> simp [progress,signed]

theorem progress_last (s : Int) (f : Bool) (a : Nat) :
    progress s f a a = signed f (span s a) := by
  unfold progress
  congr 1
  omega

theorem progress_distinct {s : Int} (hs : 0<s) (f : Bool) {a i j : Nat}
    (e : progress s f a i = progress s f a j) : i=j := by
  apply span_inj hs
  cases f <;> simp [progress,signed] at e <;> omega

theorem progress_step (s : Int) (f : Bool) (a i : Nat) :
    progress s f a (i+1) = progress s f a i + signed f (2*s) := by
  cases f <;> simp only [progress,signed,span_next] <;> simp <;> omega

theorem span_sub (s : Int) {a i : Nat} (h : i≤a) : span s (a-i)=span s a-span s i := by
  unfold span
  rw [Int.ofNat_sub h, Int.sub_mul]

theorem outer {s c x y : Int} {n : Nat} (hs : 0<s) {f : Bool} (h : Side s c f x) :
    Axis s c n x y ↔ y=x+signed f (span s n) := by
  cases f
  · rw [axis_before (show x<c from h) hs]
    simp [signed,Int.sub_eq_add_neg]
  · rw [axis_after (show c+2*s≤x from h) hs]
    simp [signed]

theorem mid {s c x y : Int} {n : Nat} (f : Bool) (h : Middle s c x) :
    Axis s c n x y ↔ ∃ i,i≤n ∧ y=x+progress s f n i := by
  obtain ⟨l,r⟩:=h
  unfold Axis
  constructor
  · rintro (a|b|⟨_,_,i,hi,e⟩)
    · omega
    · omega
    · cases f
      · refine ⟨n-i,by omega,?_⟩
        rw [progress,span_sub s hi]
        simp [signed]
        omega
      · exact ⟨i,hi,by simp [progress,signed]; omega⟩
  · rintro ⟨i,hi,e⟩
    right; right
    refine ⟨l,r,?_⟩
    cases f
    · refine ⟨n-i,by omega,?_⟩
      rw [span_sub s hi]
      simp [progress,signed] at e
      omega
    · exact ⟨i,hi,by simp [progress,signed] at e; omega⟩

namespace Section
def first : Section → Corner
  | fixed c => c
  | horizontal t f => ⟨!f,t⟩
  | vertical r f => ⟨r,!f⟩
def last : Section → Corner
  | fixed c => c
  | horizontal t f => ⟨f,t⟩
  | vertical r f => ⟨r,f⟩

def Foot (q : Section) (p : Plan) (z : Cell) : Prop :=
  match q with
  | fixed c => Side p.step (p.across z.2) c.east z.1 ∧ Side p.step (p.along z.1) c.north z.2
  | horizontal t _ => Middle p.step (p.across z.2) z.1 ∧ Side p.step (p.along z.1) t z.2
  | vertical r _ => Side p.step (p.across z.2) r z.1 ∧ Middle p.step (p.along z.1) z.2

def Join (q : Section) (p : Plan) (h k : Pose) : Prop :=
  match q with
  | fixed _ => True
  | horizontal _ f => k=h.shift (signed f (2*p.step),0)
  | vertical _ f => k=h.shift (0,signed f (2*p.step))

def extra (q : Section) (a b : Nat) := match q with
  | fixed _ => 0
  | horizontal _ _ => a
  | vertical _ _ => b

def delta (q : Section) (p : Plan) (a b i : Nat) : Cell := match q with
  | fixed c => c.shift p a b
  | horizontal t f => (progress p.step f a i,signed t (span p.step b))
  | vertical r f => (signed r (span p.step a),progress p.step f b i)

theorem start_delta (q : Section) (p : Plan) (a b : Nat) :
    q.delta p a b 0=q.first.shift p a b := by
  cases q <;> simp [delta,first,Corner.shift,progress_first]

theorem last_delta (q : Section) (p : Plan) (a b : Nat) :
    q.delta p a b (q.extra a b)=q.last.shift p a b := by
  cases q <;> simp [delta,extra,last,Corner.shift,progress_last]

theorem joined {q : Section} {p : Plan} {a b i : Nat} {h k : Pose}
    (j : q.Join p h k) (v : i<q.extra a b) :
    k.shift (q.delta p a b i)=h.shift (q.delta p a b (i+1)) := by
  cases q with
  | fixed c => simp [extra] at v
  | horizontal t f =>
    simp only [Join] at j
    simp [j,delta,progress_step,Pose.shift,add,Pose.mk.injEq,Prod.mk.injEq]
    omega
  | vertical r f =>
    simp only [Join] at j
    simp [j,delta,progress_step,Pose.shift,add,Pose.mk.injEq,Prod.mk.injEq]
    omega

theorem tiles {q : Section} {p : Plan} {z : Cell} (h : q.Foot p z) (a b : Nat) (y : Cell) :
    p.Stretch a b z y ↔ ∃ i,i≤q.extra a b ∧ y=add z (q.delta p a b i) := by
  unfold Plan.Stretch
  cases q with
  | fixed c =>
    simp only [Foot] at h
    rw [outer p.pos h.1,outer p.pos h.2]
    simp [extra,delta,Corner.shift,add,Prod.ext_iff]
  | horizontal t f =>
    simp only [Foot] at h
    rw [mid f h.1,outer p.pos h.2]
    simp [extra,delta,add,Prod.ext_iff]
    constructor
    · rintro ⟨⟨i,hi,hx⟩,hy⟩
      exact ⟨i,hi,hx,hy⟩
    · rintro ⟨i,hi,hx,hy⟩
      exact ⟨⟨i,hi,hx⟩,hy⟩
  | vertical r f =>
    simp only [Foot] at h
    rw [outer p.pos h.1,mid f h.2]
    simp [extra,delta,add,Prod.ext_iff]
    constructor
    · rintro ⟨hx,i,hi,hy⟩
      exact ⟨i,hi,hx,hy⟩
    · rintro ⟨i,hi,hx,hy⟩
      exact ⟨hx,i,hi,hy⟩

def copies {q : Section} {p : Plan} {A : Cell → Prop}
    (h : ∀ z,A z → q.Foot p z) (a b : Nat) : Copies p a b A where
  last := q.extra a b
  offset := q.delta p a b
  distinct := by
    intro i j hi hj e
    cases q with
    | fixed c => simp [extra] at hi hj; omega
    | horizontal t f => exact progress_distinct p.pos f (congrArg Prod.fst e)
    | vertical r f => exact progress_distinct p.pos f (congrArg Prod.snd e)
  cover := fun z hz => tiles (h z hz) a b

end Section
end StripMotion
