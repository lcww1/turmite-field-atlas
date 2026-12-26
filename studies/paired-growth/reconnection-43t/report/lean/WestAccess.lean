import ClimbClock
/- A west group has to be accessible from the inside in addition to
   turning right. The same test detects a short bypass from outside. -/
namespace WestAccess
open West Flow Paint Axis Bands Shield Rim Passage WestGate FirstSegment Bypass
variable {a b start : Board} {p q : Pose} {k n : Nat} {l : List Pose}

def flag (a : Board) (k : Nat) :=
  ¬left (a (-55) (2*(k:Int))) ∧
  (¬left (a (-54) (2*(k:Int))) ∨ (0<k ∧ ¬left (a (-54) (2*(k:Int)-1))))

theorem back (pos : orbit a n = p) (ne : p ≠ H) (h : legal q) (step0 : F a q=p) :
    ∃ j < n, orbit a j = q := by
  cases n with
  | zero => exact False.elim (ne pos.symm)
  | succ n =>
    rw [orbit] at pos
    exact ⟨n,by omega,inject a (admissible a n) h (pos.trans step0.symm)⟩

theorem fromInside (pairs : paired a) (hk : k<38)
    (gate : orbit a n = west k) (turn : ¬left (val a (orbit a n)))
    (prior : ∀ i ≤ n, inside (orbit a i))
    (north : ∀ i ≤ n, 0 ≤ (orbit a i).2.1) : flag a k := by
  rw [gate] at turn
  change ¬left (a (-55) (2*(k:Int))) at turn
  refine ⟨turn,?_⟩
  by_cases u : left (a (-54) (2*(k:Int)))
  · have e : F a (-54,2*(k:Int),0) = west k := by
      simp only [F,val]
      rw [keep _ (c:=1) (iff_of_true u (by decide))];rfl
    obtain ⟨j,jn,atj⟩ := back gate (by simp [west,H]) (by simp [legal] <;> omega) e
    have pos : 0 < k := by
      cases j with
      | zero => simp [orbit,H] at atj
      | succ j =>
        rw [orbit] at atj
        have low := north j (by omega)
        have prev := @Axis.prior (orbit a j)  (admissible a j) (val a (orbit a j))
        apply Classical.byContradiction;intro bad
        have eq : k=0 := by omega
        subst k
        have at0 : F a (orbit a j) = (-54,0,0) := by simpa using atj
        have := prev (x:=-54) at0
        omega
    refine .inr ⟨pos,?_⟩
    intro v
    have e1 : F a (-54,2*(k:Int)-1,1) = (-54,2*(k:Int),0) := by
      simp only [F,val]
      rw [keep _ (c:=1) (iff_of_true v (by decide))]
      simp [nextPose]
    obtain ⟨i,ij,ati⟩ := back atj (by simp [H]) (by simp [legal] <;> omega) e1
    have other : ¬left (a (-55) (2*(k:Int)-1)) := by
      rw [← pairs (2*(k:Int)) (by omega) (by omega) (by omega)]
      exact turn
    have e2 : F a (-55,2*(k:Int)-1,0) = (-54,2*(k:Int)-1,1) := by
      simp only [F,val]
      rw [keep _ (c:=5) (iff_of_false other (by decide))];rfl
    obtain ⟨m,mi,atm⟩ := back ati (by simp [H]) (by simp [legal] <;> omega) e2
    have impossible := prior m (by omega)
    rw [atm] at impossible
    simp [inside,box,tile] at impossible
  · exact Or.inl u

theorem westTiming (pair0 : paired start) (clear0 : clear start) (blank0 : untouched start)
    (w : Waiting start a) (bar : barred a) (r : Reach a H) (trip : Trip a b p l)
    (len : l.length=n+1) (prior : ∀ i ≤ n, inside (orbit a i)) (out : ¬inside p) :
    ∃ k < 38, orbit a n = west k ∧ flag a k ∧
      ((∀ m, k<m → m<38 → ¬flag a m) → success (b,p) (150-4*k)) := by
  obtain ⟨k,hk,g,go⟩ := timing pair0 clear0 blank0 w bar r trip len prior out
  obtain ⟨_,_,_,turn⟩ := firstWest pair0 w bar r trip len prior out
  obtain ⟨where0,first,_⟩ := geometry r trip
  rw [len] at where0 first
  have gone : ¬inside (orbit a (n+1)) := where0.symm ▸ out
  have north := upper (atHomeSymmetric r) first prior gone
  refine ⟨k,hk,g,fromInside (after w pair0) hk g turn prior north,?_⟩
  intro no
  apply go
  intro m greater lim active
  constructor
  · exact Classical.byContradiction (fun bad => no m greater lim ⟨active,.inr ⟨by omega,bad⟩⟩)
  · exact Classical.byContradiction (fun bad => no m greater lim ⟨active,.inl bad⟩)
#print axioms fromInside
#print axioms westTiming
end WestAccess
