import Packed
/-! Check a finite band and all its forward dependencies. -/
namespace StripMotion
open StripGeometry

instance (p : Plan) (m : Int) (z : Cell) : Decidable (p.Exterior m z) := by
  unfold Plan.Exterior
  infer_instance
instance (s c : Int) (d : Bool) (x : Int) : Decidable (Side s c d x) := by
  unfold Side
  split <;> infer_instance
instance (s c x : Int) : Decidable (Middle s c x) := by
  unfold Middle
  infer_instance
instance (p : Plan) (q : Section) (z : Cell) : Decidable (q.Foot p z) := by
  cases q <;> unfold Section.Foot <;> infer_instance
instance (p : Plan) (q : Section) (h k : Pose) : Decidable (q.Join p h k) := by
  cases q <;> unfold Section.Join <;> infer_instance

structure Band where
  plan : Plan
  frame : Panel
  margin : Int
  positive : 0 ≤ margin
  mask : Cell → Bool
  v : Table
  high : Nat
  low : high < 7

namespace Band
variable (b : Band)

def keep (z : Cell) : Bool :=
  decide (b.frame.Inside z) && decide (b.plan.Exterior 0 z) &&
    !decide (b.plan.Exterior b.margin z) && b.mask z
def P (z : Cell) := b.keep z=true

theorem bounded {z : Cell} (h : b.P z) :
    b.frame.Inside z ∧ b.plan.Exterior 0 z ∧ ¬ b.plan.Exterior b.margin z := by
  simp [P,keep] at h
  exact ⟨h.1.1.1,h.1.1.2,h.1.2⟩

def valid (q : Section) (z : Cell) := b.keep z && decide (q.Foot b.plan z)

def segment (q : Section) (s t : Packed) (n : Nat) : Bool :=
  decide (Packed.replay b.frame b.v b.high (b.valid q) n s=some t) &&
  decide (q.Join b.plan s.head t.head)

theorem checked {v : Table} (compatible : ∀ i,i≤b.high → v i=b.v i)
    {q : Section} {s t : Packed} {n : Nat} (ok : b.segment q s t n) :
    Checked b.plan b.P (raw v) q.first (Packed.inflate b.frame s)
      q.last (Packed.inflate b.frame t) (fun a c => (q.extra a c+1)*n) := by
  simp only [segment,Bool.and_eq_true,decide_eq_true_eq] at ok
  obtain ⟨e,within⟩:=Packed.sound b.low compatible ok.1
  rw [←e]
  refine Checked.leg q _ n _ ?_ ?_ within ?_
  · intro z h
    exact (Bool.and_eq_true _ _ |>.mp h).1
  · intro z h
    have pair:=Bool.and_eq_true _ _ |>.mp h
    exact of_decide_eq_true pair.2
  · rw [e]
    exact ok.2

def axisDest (s c x : Int) : List Int :=
  (if x<c+2*s then [x-s] else []) ++ (if c≤x then [x+s] else [])

theorem axis_has {s c x y : Int} (hs : 0<s) (h : Axis s c 1 x y) :
    y ∈ axisDest s c x := by
  rw [axis_one hs] at h
  unfold axisDest
  split <;> split <;> simp <;> omega

def destinations (z : Cell) : List Cell :=
  (axisDest b.plan.step (b.plan.across z.2) z.1).flatMap fun i =>
    (axisDest b.plan.step (b.plan.along z.1) z.2).map fun j => (i,j)

theorem covered {z y : Cell} (h : b.plan.Expand 1 z y) : y∈b.destinations z := by
  exact List.mem_flatMap.mpr ⟨_,axis_has b.plan.pos h.1,
      List.mem_map.mpr ⟨_,axis_has b.plan.pos h.2,rfl⟩⟩

def test (s t : Packed) (z y : Cell) : Bool :=
  if b.plan.Exterior b.margin y then decide (0=b.frame.decode s.code z)
  else b.keep y && decide (b.frame.decode t.code y=b.frame.decode s.code z)

def closes (s t : Packed) : Bool :=
  b.frame.cells.all fun z => !b.keep z || (b.destinations z).all (b.test s t z)

theorem passed {s t : Packed} (ok : b.closes s t) {z q : Cell} (hz : b.P z)
    (e : b.plan.Expand 1 z q) :
    (b.P q ∨ b.plan.Exterior b.margin q) ∧
    (b.P q → b.frame.decode t.code q=b.frame.decode s.code z) ∧
    (b.plan.Exterior b.margin q → 0=b.frame.decode s.code z) := by
  have h := List.all_eq_true.mp ok z (b.frame.covers (b.bounded hz).1)
  have kept : b.keep z=true := hz
  simp only [kept,Bool.not_true,Bool.false_or] at h
  have good:=List.all_eq_true.mp h q (b.covered e)
  unfold test at good
  split at good
  · rename_i outside
    exact ⟨Or.inr outside,fun hq=>False.elim ((b.bounded hq).2.2 outside),
      fun _=>of_decide_eq_true good⟩
  · rename_i inside
    simp only [Bool.and_eq_true,decide_eq_true_eq] at good
    exact ⟨Or.inl good.1,fun _=>good.2,fun hq=>False.elim (inside hq)⟩
end Band
end StripMotion
