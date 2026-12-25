import PairGate26

/- Liam Welsh. A new four-cycle closes behind the physical preparation
   of the digit pair. The earlier two circuits need only be intact at
   the specified home clocks. No exterior or time bound is assumed. -/
namespace Prepared27
open West Flow Paint Axis MarkerPair PairGate
variable {a b : Board} {p : Pose} {l : List Pose} {n m : Nat}

def C : Pose := (46,9,3)
def D : Pose := (46,10,0)
def E : Pose := (46,9,1)
def S : Pose := (46,10,2)
def square := [A,S9,C,D]

theorem closed : ∀ t∈square, ∃ q∈square, legal q ∧ nextPose q 0 = t := by
  simp only [legal]; decide +kernel

def ready (a : Board) := intact a ∧ ¬left (val a C) ∧ ¬left (val a D)

theorem trapped (r : Reach a H) (f : ready a) (tr : Trip a b p l) :
    p∉square ∧ ∀ q∈square, q∉l := by
  have turns : ∀ q∈square, ¬left (val a q) := by
    have x := f.1 (47,10,3) (by decide)
    have y := f.1 (47,9,0) (by decide)
    intro q h
    simp only [square,List.mem_cons,List.not_mem_nil,or_false] at h
    rcases h with rfl|rfl|rfl|rfl
    · exact fun bad => (show ¬left (want (47,10,3)) by decide) (x.mp bad)
    · exact fun bad => (show ¬left (want (47,9,0)) by decide) (y.mp bad)
    · exact f.2.1
    · exact f.2.2
  induction tr with
  | beginTrip => exact ⟨by decide,by simp⟩
  | @next b p l tr more ih =>
    obtain ⟨_,labels⟩ := atHome r
    rw [frozenStep r tr more]
    constructor
    · intro bad
      obtain ⟨q,mem,leg,e⟩ := closed _ bad
      have eq : F a q = F a p :=
        (Paint.keep q (iff_of_false (turns q mem) (by decide : ¬left 0))).trans e
      exact ih.1 ((Paint.inject a leg (track labels tr).current eq) ▸ mem)
    · intro q mem h
      rcases List.mem_cons.mp h with eq|tail
      · exact ih.1 (eq ▸ mem)
      · exact ih.2 q mem tail

/-- n and m count earlier trips using the free headings at C and D.
    Count a trip in both columns if it uses both. -/
inductive Since : Nat → Nat → Board → Prop
  | start {a : Board} (r : Reach a H) (initial : val a C = 5 ∧ val a D = 5) : Since 0 0 a
  | next {n m : Nat} {a b : Board} {l : List Pose} (prior : Since n m a) (orig : intact a) (tr : Trip a b H l) :
      Since (n+hit E l) (m+hit S l) b

theorem counts (s : Since n m a) (x : n < 6) (y : m < 6) :
    Reach a H ∧ val a C = (5+n)%10 ∧ val a D = (5+m)%10 := by
  induction s with
  | start r initial => exact ⟨r,initial⟩
  | @next n m a b l prior orig tr ih =>
    obtain ⟨r,c,d⟩ := ih (by omega) (by omega)
    have f : ready a := by
      refine ⟨orig, ?_, ?_⟩ <;> unfold left <;> omega
    have off := (trapped r f tr).2
    have v := PairBounds.counting (p:=C) (q:=E) r tr (by unfold C legal;decide) (by unfold E legal;decide)
      ⟨rfl,rfl⟩ (by decide)
    have w := PairBounds.counting (p:=D) (q:=S) r tr (by unfold D legal;decide) (by unfold S legal;decide)
      ⟨rfl,rfl⟩ (by decide)
    refine ⟨Earlier.realAt r tr,?_,?_⟩
    · rw [v,c,PairBounds.visits,ite_eq_right (off C (by decide)),Nat.zero_add]
      unfold hit
      omega
    · rw [w,d,PairBounds.visits,ite_eq_right (off D (by decide)),Nat.zero_add]
      unfold hit
      omega

/-- If the original two circuits remain intact at successive home
    clocks, a trip reaching the prepared pair requires at least six
    earlier trips using one and the same western heading. -/
theorem six (s : Since n m a) (orig : intact a) (tr : Trip a b H l)
    (arrived : A∈l ∨ S9∈l ∨ B∈l ∨ (47,10,3)∈l) : 6 ≤ n ∨ 6 ≤ m := by
  apply Classical.byContradiction
  intro bad
  obtain ⟨r,c,d⟩ := counts s (by omega) (by omega)
  have f : ready a := by
    refine ⟨orig,?_,?_⟩ <;> unfold left <;> omega
  have off := (trapped r f tr).2
  have old := (entire r orig tr).2
  rcases arrived with h|h|h|h
  · exact off A (by decide) h
  · exact off S9 (by decide) h
  · exact old B (by decide) h
  · exact old (47,10,3) (by decide) h

#print axioms trapped
#print axioms six
end Prepared27
