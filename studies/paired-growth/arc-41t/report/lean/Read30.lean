import Reset29
/- Liam Welsh. One edited cell on any board. Departures in reverse order.
   Two colours with equal turns have different amounts of memory remaining. -/
namespace Read30
open West Paint Budget27
variable {a b c d : Board} {p q z : Pose} {l : List Pose}

inductive Steps (a : Board) (p : Pose) : Board → Pose → List Pose → Prop where
  | start : Steps a p a p []
  | more {c : Board} {q : Pose} {l : List Pose}
      (prev : Steps a p c q l) : Steps a p (update c q) (F c q) (q::l)

def agreeOff (a b : Board) (z : Pose) := ∀ u, ¬same z u → val a u = val b u

def budget (a b : Board) (z : Pose) := min (due (val a z)) (due (val b z))

structure Edit (a b : Board) (z : Pose) : Prop where
  away : agreeOff a b z
  one : val a z < 10
  two : val b z < 10
  ne : val a z ≠ val b z
  turn : left (val a z) ↔ left (val b z)

theorem digits {i j n : Nat} (hi : i<10) (hj : j<10) (diff : i≠j)
    (turn : left i ↔ left j) (le : n ≤ min (due i) (due j)) :
    (left ((i+n)%10) ↔ left ((j+n)%10)) ↔ n < min (due i) (due j) := by
  unfold left at *
  unfold due at *
  by_cases i0 : i=0 <;> by_cases j0 : j=0 <;> by_cases i4 : i≤4 <;> by_cases j4 : j≤4 <;>
    simp only [i0,j0,i4,j4,ite_true,ite_false] at le ⊢ <;> omega

theorem written (w : Steps a p c q l) (small : val a z < 10) :
    val c z = (val a z + visits z l)%10 := by
  induction w with
  | start => simp [visits,Nat.mod_eq_of_lt small]
  | @more c q l prev ih =>
    by_cases pos : z.1=q.1 ∧ z.2.1=q.2.1
    · have e : val c q = val c z := by simp [val,pos.1,pos.2]
      rw [visits,ite_eq_left pos,←Nat.add_assoc]
      change (if z.1=q.1 ∧ z.2.1=q.2.1 then (val c q+1)%10 else val c z) = _
      rw [ite_eq_left pos,e,ih,Nat.mod_add_mod]
    · simp [update,put,val,visits,pos] at ih ⊢
      exact ih

theorem outside (off : agreeOff a b z) :
    agreeOff (update a p) (update b p) z := by
  intro u away
  by_cases hit : same u p
  · have eq : val a p = val b p := by
      have no : ¬same z p := by
        intro h
        exact away ⟨h.1.trans hit.1.symm,h.2.trans hit.2.symm⟩
      exact off p no
    unfold val at eq
    simp [val,update,put,hit.1,hit.2,eq]
  · have eq := off u away
    unfold same at hit
    simpa [val,update,put,hit] using eq

/-- Same ordered poses and final position if the edited cell has been
    departed from at most the smaller of the two visit costs. -/
theorem prefixAgree (e : Edit a b z) (w : Steps a p c q l)
    (le : visits z l ≤ budget a b z) :
    ∃ d, Steps b p d q l ∧ agreeOff c d z := by
  induction w with
  | start => exact ⟨b,.start,e.away⟩
  | @more c q l prev ih =>
    rw [visits] at le
    obtain ⟨d,copy,off⟩ := ih (by omega)
    have matchStep : F c q = F d q := by
      by_cases hit : same z q
      · have lt : visits z l < budget a b z := by unfold same at hit; rw [ite_eq_left hit] at le;omega
        apply Paint.keep
        have ac : val c q = val c z := by simp [val,hit.1,hit.2]
        have bd : val d q = val d z := by simp [val,hit.1,hit.2]
        rw [ac,bd,written prev e.one,written copy e.two]
        exact (digits e.one e.two e.ne e.turn (Nat.le_of_lt lt)).mpr lt
      · unfold F
        rw [off q hit]
    refine ⟨update d q,?_,outside off⟩
    rw [matchStep]
    exact .more copy

theorem opposite {u v : Nat} (dir : p.2.2<4) (ne : ¬(left u ↔ left v)) :
    ((nextPose p u).1,(nextPose p u).2.1) ≠ ((nextPose p v).1,(nextPose p v).2.1) := by
  obtain ⟨x,y,h⟩ := p
  change h<4 at dir
  have cases4 : h=0 ∨ h=1 ∨ h=2 ∨ h=3 := by omega
  unfold left at ne
  rcases cases4 with rfl|rfl|rfl|rfl <;>
    by_cases a : 1 ≤ u ∧ u ≤ 4 <;> by_cases b : 1 ≤ v ∧ v ≤ 4 <;> simp [nextPose,a,b] <;> omega

/-- At the next read of that cell the positions one move later differ.
    No claim that the visits must occur, or that the edit is reachable. -/
theorem firstDifferent (e : Edit a b z) (w : Steps a p c q l)
    (eq : visits z l = budget a b z) (arrive : same z q) (dir : q.2.2<4) :
    ∃ d, Steps b p d q l ∧ ((F c q).1,(F c q).2.1) ≠ ((F d q).1,(F d q).2.1) := by
  have le : visits z l ≤ budget a b z := Nat.le_of_eq eq
  obtain ⟨d,copy,_⟩ := prefixAgree e w le
  refine ⟨d,copy,opposite dir ?_⟩
  have ac : val c q = val c z := by simp [val,arrive.1,arrive.2]
  have bd : val d q = val d z := by simp [val,arrive.1,arrive.2]
  rw [ac,bd,written w e.one,written copy e.two]
  intro yes
  have lt : visits z l < budget a b z := (digits e.one e.two e.ne e.turn le).mp yes
  omega

#print axioms prefixAgree
#print axioms firstDifferent
end Read30
