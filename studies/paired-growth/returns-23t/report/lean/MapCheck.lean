import Nested
/- Finite certificate for a selected field. Cells are packed as four guard
   bits, four upper-search bits, and the digit at guarded sites. All claims
   use the kernel, with no invocation of native_decide. -/
namespace MapCheck
open West Flow Paint Axis Passage Nested
abbrev Table := Nat → Nat
variable {a : Board} {t : Table} {p q : Pose}

def box (p : Pose) := -44 ≤ p.1 ∧ p.1 ≤ 48 ∧ -50 ≤ p.2.1 ∧ p.2.1 ≤ 49 ∧ p.2.2 < 4
def word (t : Table) (x y : Int) : Nat :=
  (t (y+50).toNat >>> (12*(x+44).toNat)) % 4096
def digit (t : Table) (x y : Int) : Nat := word t x y / 256
def guard (t : Table) (p : Pose) := box p ∧ (word t p.1 p.2.1 >>> p.2.2)%2=1
def area (t : Table) (p : Pose) := box p ∧ (word t p.1 p.2.1 >>> (4+p.2.2))%2=1
def here (t : Table) (x y : Int) := ∃ h ∈ [0,1,2,3], guard t (x,y,h)
def sourceXY (p : Pose) : Int × Int :=
  (p.1-(if p.2.2=1 then 1 else if p.2.2=3 then -1 else 0),
   p.2.1-(if p.2.2=0 then 1 else if p.2.2=2 then -1 else 0))
def pred (t : Table) (p : Pose) : Pose :=
  let (x,y) := sourceXY p
  let d := digit t x y
  (x,y,(p.2.2 + if 1 ≤ d ∧ d ≤ 4 then 1 else 3)%4)
def allowed (t : Table) (p : Pose) := p.2.1 < 0 ∨ guard t p ∨ area t p
def lockOK (t : Table) (p : Pose) := guard t p →
  legal p ∧ guard t (pred t p) ∧ F (digit t) (pred t p)=p ∧ here t p.1 (-1-p.2.1)
def accessOK (t : Table) (p : Pose) := area t p →
  allowed t (nextPose p 0) ∧ allowed t (nextPose p 1) ∧
  (here t p.1 p.2.1 → 5≤val (digit t) p ∧ val (digit t) p<10)
def safe (t : Table) (p : Pose) := lockOK t p ∧ accessOK t p
def fits (t : Table) (a : Board) := ∀ p, guard t p → val a p = val (digit t) p

instance (p : Pose) : Decidable (box p) := by unfold box;infer_instance
instance (t : Table) (p : Pose) : Decidable (guard t p) := by unfold guard;infer_instance
instance (t : Table) (p : Pose) : Decidable (area t p) := by unfold area;infer_instance
instance (t : Table) (x y : Int) : Decidable (here t x y) := by unfold here;infer_instance
instance (t : Table) (p : Pose) : Decidable (allowed t p) := by unfold allowed;infer_instance
instance (t : Table) (p : Pose) : Decidable (lockOK t p) := by unfold lockOK legal;infer_instance
instance (t : Table) (p : Pose) : Decidable (accessOK t p) := by unfold accessOK;infer_instance
instance (t : Table) (p : Pose) : Decidable (safe t p) := by unfold safe;infer_instance

def line (t : Table) (j : Nat) := ∀ i ∈ List.range 93, ∀ h ∈ [0,1,2,3],
  safe t ((i:Int)-44,(j:Int)-50,h)
instance (t : Table) (j : Nat) : Decidable (line t j) := by unfold line;infer_instance

structure Verified (t : Table) : Prop where
  lines : ∀ j<100, line t j
  init : area t H
  blank : ¬here t 0 0

theorem Verified.check (s : Verified t) (h : box p) : safe t p := by
  rcases p with ⟨x,y,d⟩
  simp only [box] at h
  have v := s.lines (y+50).toNat (by omega) (x+44).toNat
    (by rw [List.mem_range];omega) d (by simp;omega)
  rwa [show ((x+44).toNat:Int)-44=x by omega,show ((y+50).toNat:Int)-50=y by omega] at v

theorem sameSite (v : site (guard t) p) : here t p.1 p.2.1 := by
  obtain ⟨q,g,e⟩ := v
  refine ⟨q.2.2,by have := g.1.2.2.2.2;simp;omega,?_⟩
  rw [←e.1,←e.2]
  exact g

theorem closed (s : Verified t) (fit : fits t a) : Closed a (guard t) := by
  refine ⟨fun e => s.blank ⟨0,by simp,e⟩,fun z g => ((s.check g.1).1 g).1,?_⟩
  intro z g
  obtain ⟨_,v,w,_⟩ := (s.check g.1).1 g
  refine ⟨_,v,?_⟩
  unfold F at *
  rw [fit _ v,w]

theorem mirrored (s : Verified t) : paired (guard t) := by
  intro z g
  obtain ⟨i,_,e⟩ := ((s.check g.1).1 g).2.2.2
  exact ⟨_,e,rfl,rfl⟩

theorem upperCheck (s : Verified t) : Upper (guard t) (area t) := by
  refine ⟨s.init,?_⟩
  intro z mem _ d north ext
  obtain ⟨l,r,_⟩ := (s.check mem.1).2 mem
  have good : allowed t (nextPose z d) := by
    by_cases turn : left d
    · rw [keep z (c:=1) (by unfold left at *;omega)]
      exact r
    · rw [keep z (c:=0) (by unfold left at *;omega)]
      exact l
  exact (good.resolve_left (by omega)).resolve_left ext

theorem bounded (s : Verified t) (fit : fits t a)
    (c : candidate (guard t) (area t) p) : 5≤val a p ∧ val a p<10 := by
  have mem := c.2.2.1
  have v := ((s.check mem.1).2 mem).2.2 (sameSite c.2.2.2.2)
  obtain ⟨q,g,e⟩ := c.2.2.2.2
  rw [←atCell e,fit _ g,atCell e]
  exact v

theorem distinctTrips (s : Verified t) (fit : fits t a) (r : Reach a H)
    {n : Nat} (f : first a (guard t) n) :
    ∃ i m, i<m ∧ m<n ∧ (atMove a i).2=(atMove a n).2 ∧ (atMove a m).2=H := by
  apply twoTrips r (closed s fit) (mirrored s) (upperCheck s) (fun h => s.blank (sameSite h)) _ f
  intro z v
  have := bounded s fit v
  unfold instant
  omega
end MapCheck
