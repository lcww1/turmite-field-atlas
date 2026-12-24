import TwoCells
/- Over n completed trips, at most (5n + initial credit)/6 can avoid the
   shortcut on the right. This is only an upper bound on long trips,
   since a left turn can give a four-move trip too. -/
namespace PairBounds
open West Flow Paint Axis
variable {a b : Board} {l : List Pose} {n : Nat} {p : Pose}

def credit (h e : Nat) : Nat := ([
  7,12,9,6,5,2,7,7,7,7, 12,12,11,8,5,4,7,12,12,12,
  11,11,10,7,4,3,3,6,11,11, 10,10,9,6,3,2,2,2,5,10,
  9,9,8,5,2,1,1,1,1,4, 3,8,7,4,1,0,0,0,0,0,
  5,8,7,4,1,0,0,0,0,0, 5,10,7,6,3,0,0,0,0,2,
  7,10,7,6,3,0,0,0,0,2, 7,12,9,6,5,2,2,2,2,2
  ] : List Nat).getD (10*h+e) 0
def bank (a : Board) := credit (val a H) (val a E)
set_option maxRecDepth 8000
set_option maxHeartbeats 10000000
set_option synthInstance.maxSize 2000

theorem rates : ∀ h ∈ List.range 10, ∀ e ∈ List.range 10,
    credit h e ≤ 12 ∧
    (¬active h e → credit ((h+1)%10) ((e+1)%10) ≤ credit h e + 5) ∧
    (∀ i ∈ List.range 3, ∀ j ∈ List.range 3, active h e → permits h e i j →
      credit ((h+i)%10) ((e+j)%10) < credit h e) := by
  unfold permits active left;decide +kernel

theorem form (r : Reach a H) (stop : ¬live a) (tr : Trip a b p l) :
    (p=H ∧ l=[]) ∨ (p=E ∧ l=[H]) ∨ (p=C ∧ l=[E,H]) ∨
    (p=D ∧ l=[C,E,H]) ∨ (p=H ∧ l=[D,C,E,H]) := by
  obtain ⟨h,e,c,d⟩ := four r stop
  induction tr with
  | beginTrip => exact .inl ⟨rfl,rfl⟩
  | @next b p l tr more ih =>
    rw [frozenStep r tr more]
    rcases ih with ⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩|⟨rfl,rfl⟩
    · exact .inr (.inl ⟨h,rfl⟩)
    · exact .inr (.inr (.inl ⟨e,rfl⟩))
    · exact .inr (.inr (.inr (.inl ⟨c,rfl⟩)))
    · exact .inr (.inr (.inr (.inr ⟨d,rfl⟩)))
    · simp at more

theorem payment (r : Reach a H) (tr : Trip a b H l) (ne : l≠[]) :
    (live a → bank b < bank a) ∧
    (¬live a → l=[D,C,E,H] ∧ bank b ≤ bank a+5) := by
  have lim (p q : Pose) : visits l p q ∈ List.range 3 := by
    apply List.mem_range.mpr
    unfold visits;split <;> split <;> decide
  have v := rates (val a H) (List.mem_range.mpr (smallDigits r _ _))
    (val a E) (List.mem_range.mpr (smallDigits r _ _))
  have h := counting (p:=H) (q:=S) r tr (by unfold legal H;decide)
    (by unfold legal S;decide) ⟨rfl,rfl⟩ (by decide)
  have e := counting (p:=E) (q:=W) r tr (by unfold legal E;decide)
    (by unfold legal W;decide) ⟨rfl,rfl⟩ (by decide)
  unfold bank;rw [h,e]
  constructor
  · intro act;exact v.2.2 _ (lim H S) _ (lim E W) act (choices r tr ne)
  · intro off
    have eq : l=[D,C,E,H] := by
      have w := form r off tr
      simp [ne,H,E,C,D] at w ⊢
      exact w
    rw [eq]
    exact ⟨rfl,v.2.1 off⟩

/-- Count only completed trips longer than four moves. -/
inductive Many (a : Board) : Nat → Nat → Board → Prop where
  | start : Reach a H → Many a 0 0 a
  | next {b c : Board} {s : List Pose} {j k : Nat} :
    Many a j k b → Trip b c H s → s≠[] →
    Many a (j+1) (k+if 4<s.length then 1 else 0) c

theorem rate {k : Nat} (m : Many a n k b) :
    Reach b H ∧ 6*k + bank b ≤ 5*n + bank a := by
  induction m with
  | start r => exact ⟨r,by simp⟩
  | @next b c s j k _ tr ne ih =>
    have h := payment ih.1 tr ne
    refine ⟨Earlier.realAt ih.1 tr,?_⟩
    by_cases act : live b
    · have := h.1 act;split <;> omega
    have long : ¬4<s.length := fun v => act (longLive ih.1 tr v)
    have := (h.2 act).2
    rw [ite_eq_right long];omega
#print axioms rate
end PairBounds
