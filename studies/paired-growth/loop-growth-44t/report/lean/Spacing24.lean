import TwoCells
/- A clock for any fixed arrival pose. It needs no strip geometry. -/
namespace ReturnSpacing
open West Flow Paint Axis TripClock
variable {a b c d : Board} {z : Pose} {i : Label} {l xs ys : List Pose} {n m : Nat}

theorem labelsAtEnd (r : Reach a H) (v : linked a i i) (tr : Trip a b H l) (ne : l ≠ []) :
    ∃ j, linked b j j ∧ j H = !(i H) ∧
      ∀ p, j p = if p ∈ l then !(i p) else i p := by
  obtain ⟨j,hj,e⟩ := labels r v tr
  have eq : pendingOut j H=j := by
    funext p;by_cases t : p=H <;> simp [pendingOut,Paint.flip,t]
  rw [eq] at hj
  exact ⟨j,hj,by rw [e,ite_eq_left (firstHome tr ne)],e⟩

inductive Skips (z : Pose) (b : Board) : Nat → Board → Nat → Prop where
  | start : Skips z b 0 b 0
  | next {c d : Board} {n m : Nat} {xs : List Pose} (prior : Skips z b n c m)
      (tr : Trip c d H xs) (ne : xs≠[]) (absent : z∉xs) :
      Skips z b (n+1) d (m+xs.length)

theorem parity (r : Reach b H) (v : linked b i i) (eq : i z=i H) (g : Skips z b n c m) :
    Reach c H ∧ m%8=4*(n%2) ∧ ∃ j, linked c j j ∧ (j z=j H ↔ n%2=0) := by
  induction g with
  | start => exact ⟨r,rfl,i,v,by simp [eq]⟩
  | @next c d n m xs prior tr ne absent ih =>
    obtain ⟨rc,clock,j,hj,ph⟩ := ih
    obtain ⟨k,hk,home,other⟩ := labelsAtEnd rc hj tr ne
    have length0 := period rc tr ne
    refine ⟨Earlier.realAt rc tr,by omega,k,hk,?_⟩
    rw [home,other z,ite_eq_right absent]
    cases e : j H <;> cases t : j z <;> simp [e,t] at ph ⊢ <;> omega

/-- Consecutive visits of one pose are separated by an even number of
    missed trips. Their departure homes differ by four modulo eight. -/
theorem consecutive (r : Reach a H) (first : Trip a b H l) (f : z∈l)
    (gap : Skips z b n c m) (last : Trip c d H ys) (u : z∈ys) :
    n%2=0 ∧ (l.length+m)%8=4 := by
  obtain ⟨i,v⟩ := atHome r
  have ne : l≠[] := fun e => by subst l;simp at f
  have same := ((track v first).earlier z f).2
  obtain ⟨j,hj,home,other⟩ := labelsAtEnd r v first ne
  have eq : j z=j H := by rw [home,other,ite_eq_left f,same]
  obtain ⟨_,clock,k,hk,ph⟩ := parity (Earlier.realAt r first) hj eq gap
  have ok := ph.mp ((track hk last).earlier z u).2
  have len := period r first ne
  exact ⟨ok,by omega⟩

/-- In particular an isolated silent trip cannot precede another
    departure through the same inlet. -/
theorem oneGap (r : Reach a H) (first : Trip a b H l) (f : z∈l)
    (skip : Trip b c H xs) (ne : xs≠[]) (miss : z∉xs)
    (last : Trip c d H ys) : z ∉ ys := by
  intro hit
  have h := (consecutive r first f (.next .start skip ne miss) last hit).1
  contradiction

#print axioms consecutive
#print axioms oneGap
end ReturnSpacing
