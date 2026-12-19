import Ports

/-! Translate the computed trajectories to arbitrary physical boards.
The universal statements accept any exterior that preserves the eight cells
between calls. The last clause describes the six inherited colours. -/
namespace Gate.Ports
open StripGeometry StripMotion

def agrees (v : Cell) (b b' : Board Nat) :=
  ∀ z, Box z → b' (add z v) = b (add z v)
def matchesAt (v : Cell) (reference actual : Board Nat) :=
  ∀ z, Box z → actual (add z v) = reference z

def valid (v : Cell) (next : Phase) : List Trip → Board Nat → Prop
  | [],b => ∀ z, Box z →
      (if z.1 = -4 then 4 else b (add z (add (1,0) v))) = seed next z
  | a::as,b => ∀ b', agrees v b b' →
      let s : State Nat := ⟨a.start.shift v,b'⟩
      let t := run rule s a.length
      Within rule (inside v) s a.length ∧
      t.head = a.exits.shift v ∧ ¬inside v t.head.loc ∧ valid v next as t.tape

theorem scan_ok {out : Pose} {s : State Nat} {k : Nat} (pass : scan out k s = true) :
    Within rule Box s k ∧ (run rule s k).head = out ∧ ¬Box (run rule s k).head.loc := by
  induction k generalizing s with
  | zero =>
    simp [scan] at pass
    exact ⟨fun i h => False.elim (by omega),pass⟩
  | succ k ih =>
    simp only [scan, Bool.and_eq_true, decide_eq_true_eq] at pass
    obtain ⟨inbox,endAt,outside⟩ := ih pass.2
    refine ⟨?_,endAt,outside⟩
    intro j hj
    cases j with
    | zero => exact pass.1
    | succ i => exact inbox i (by omega)

theorem contains {z : Cell} (h : Box z) : z ∈ cells := by
  rcases z with ⟨x,y⟩
  simp [Box] at h
  have ex : x= -7 ∨ x= -6 ∨ x= -5 ∨ x= -4 := by omega
  have ey : y= -3 ∨ y= -2 := by omega
  rcases ex with rfl | rfl | rfl | rfl <;> rcases ey with rfl | rfl <;> decide

theorem transfer {v : Cell} {p : Phase} {as : List Trip} {b actual : Board Nat}
    (verified : check p as b = true) (linked : matchesAt v b actual) : valid v p as actual := by
  induction as generalizing b actual with
  | nil =>
    simp only [check, List.all_eq_true, beq_iff_eq] at verified
    intro z hz
    have h := verified z (contains hz)
    unfold replenish at h
    by_cases right : z.1 = -4
    · simpa only [ite_eq_left right] using h
    · have old : Box (add z (1,0)) := by
        simp [Box,add] at hz ⊢
        omega
      rw [ite_eq_right right] at h ⊢
      have move : add z (add (1,0) v) = add (add z (1,0)) v := by
        simp [add,Int.add_assoc]
      rw [move,linked _ old]
      exact h
  | cons a as ih =>
    simp only [check, Bool.and_eq_true] at verified
    intro b' hab
    have sim : Same Box v ⟨a.start,b⟩ ⟨a.start.shift v,b'⟩ :=
      ⟨rfl, fun z hz => (hab z hz).trans (linked z hz)⟩
    obtain ⟨ins,ends,outside⟩ := scan_ok verified.1
    have next := sim.move ins
    refine ⟨sim.passage ins, ?_, ?_, ih verified.2 next.2⟩
    · rw [next.1,ends]
    · rintro ⟨z,hz,eq⟩
      rw [next.1] at eq
      exact outside ((add_cancel.mp eq).symm ▸ hz)

theorem physical {v : Cell} {p q : Phase} {script : List Trip} {actual : Board Nat}
    (paths : Protocol p script q) (initial : matchesAt v (seed p) actual) :
    valid v q script actual := transfer (checked paths) initial

theorem preserve {v : Cell} {s : State Nat} {n : Nat}
    (away : Within rule (fun y => ¬inside v y) s n) :
    agrees v s.tape (run rule s n).tape := by
  intro z hz
  exact away.unchanged (fun h => h ⟨z,hz,rfl⟩)

theorem nextPhase {v : Cell} {p : Phase} {b b' : Board Nat}
    (done : valid v p [] b) (kept : agrees v b b')
    (newrow : ∀ z, Box z → z.1= -4 → b' (add z (add (1,0) v))=4) :
    matchesAt (add (1,0) v) (seed p) b' := by
  intro z hz
  have h := done z hz
  by_cases right : z.1 = -4
  · rw [newrow z hz right]
    exact (ite_eq_left right).symm.trans h
  · have old : Box (add z (1,0)) := by
      simp [Box,add] at hz ⊢
      omega
    have move : add z (add (1,0) v) = add (add z (1,0)) v := by
      simp [add,Int.add_assoc]
    rw [ite_eq_right right,move] at h
    rw [move,kept _ old]
    exact h

#print axioms checked
#print axioms physical
#print axioms preserve
#print axioms nextPhase
end Gate.Ports
