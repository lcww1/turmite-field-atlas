import Read30

/- A first exit must pass one of the poses on the boundary.
   The boundary concerns legal headings, independently of later colour changes. -/
namespace Barrier33
open West Flow Paint Read30
abbrev Region := Int → Int → Prop
def source (q : Pose) : Int × Int :=
  match q.2.2 with
  | 0 => (q.1,q.2.1-1)
  | 1 => (q.1-1,q.2.1)
  | 2 => (q.1,q.2.1+1)
  | _ => (q.1+1,q.2.1)
def member (u : Region) (q : Pose) := u q.1 q.2.1
def gate (u : Region) (q : Pose) :=
  legal q ∧ ¬ member u q ∧ u (source q).1 (source q).2

theorem back (p : Pose) (c : Nat) :
    source (nextPose p c) = (p.1,p.2.1) := by
  rcases p with ⟨x,y,h⟩
  simp only [nextPose]
  split <;> simp [source]

variable {a b : Board} {p q : Pose} {l : List Pose}

theorem visit (u : Region) (s : Steps a p b q l) (ok : legal p)
    (start : member u p) :
    legal q ∧ (¬ member u q → ∃ x ∈ q :: l, gate u x) := by
  induction s with
  | start => exact ⟨ok,fun bad => False.elim (bad start)⟩
  | @more b v l _ ih =>
    have good : legal (F b v) := (balance v (val b v) 0 0 ih.1).1
    refine ⟨good, fun outside => ?_⟩
    by_cases inside : member u v
    · refine ⟨_,List.mem_cons_self,good,outside,?_⟩
      rw [F,back]
      exact inside
    · obtain ⟨x,h,w⟩ := ih.2 inside
      exact ⟨x,List.mem_cons_of_mem _ h,w⟩

def limits (v : Int) : Int × Int :=
  if v = 0 then (-42,42)
  else if v = 1 then (-42,45)
  else if v ≤ 6 then (-43,48)
  else if v ≤ 8 then (-43,49)
  else if v ≤ 46 then (-44,49)
  else if v = 47 then (-41,49)
  else if v = 48 then (-32,49)
  else (-29,48)
def box (x y : Int) :=
  let v := max y (-1-y)
  let lr := limits v
  v ≤ 49 ∧ lr.1 ≤ x ∧ x ≤ lr.2

theorem fromCheckpoint (s : Steps a (2,-2,2) b q l) (endOut : ¬member box q) :
    ∃ x ∈ q :: l, gate box x := by
  apply (visit box s (by unfold legal; decide) (by
    unfold member box limits
    decide)).2 endOut

theorem fromHome (s : Steps a (0,0,0) b q l) (endOut : ¬member box q) :
    ∃ x ∈ q :: l, gate box x := by
  apply (visit box s (by unfold legal; decide) (by
    unfold member box limits
    decide)).2 endOut
end Barrier33
