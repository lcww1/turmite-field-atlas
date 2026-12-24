import Replay
import TwoCells
namespace Replay
open West Paint PairBounds

/-- A physical clock from the blank board on the unbounded lattice. -/
inductive At : Nat → Board → Pose → Prop where
  | origin : At 0 (fun _ _ => 0) H
  | step {s b p} : At s b p → At (s+1) (update b p) (F b p)

def agrees (a : Array Nat) (b : Board) :=
  a.size=16384 ∧ ∀ p, inside p → a.getD (index p) 0=val b p

variable {a : Array Nat} {b c : Board} {p q : Pose} {l : List Pose} {s n k : Nat}
theorem initial : agrees blank (fun _ _ => 0) := by
  refine ⟨by simp [blank],?_⟩
  intro p h
  have lim : index p<16384 := by unfold inside at h;unfold index;omega
  simp [blank,Array.getD_eq_getD_getElem?,lim,val]

theorem writes (v : agrees a b) (h : inside p) :
    agrees (a.setIfInBounds (index p) ((val b p+1)%10)) (update b p) := by
  refine ⟨by simp [v.1],?_⟩
  intro q g
  have lim : index p<a.size := by rw [v.1];unfold inside at h;unfold index;omega
  rw [Array.getD_eq_getD_getElem?,Array.getElem?_setIfInBounds]
  by_cases eq : index p=index q
  · have eq' : same p q := by unfold index at eq;unfold inside at h g;unfold same;omega
    rw [ite_eq_left eq,ite_eq_left lim,←atCell eq',change]
    rfl
  have ne : ¬same q p := by
    rintro ⟨x,y⟩
    apply eq;unfold index;rw [x,y]
  rw [ite_eq_right eq,←Array.getD_eq_getD_getElem?,away b ne];exact v.2 _ g

theorem sound (r : Reach c H) (trip : Trip c b p l) (more : p≠H ∨ l=[])
    (run : Run k c) (time : At s b p) (v : agrees a b)
    (ok : scan n p a l.length k=true) :
    ∃ d, At (s+n) d H ∧ Run 12 d := by
  induction n generalizing a b c p l s k with
  | zero =>
    simp only [scan,Bool.and_eq_true,beq_iff_eq,List.length_eq_zero_iff] at ok
    obtain ⟨⟨hp,nil⟩,eq⟩ := ok
    subst k l
    cases trip
    exact ⟨_,time,run⟩
  | succ n ih =>
    rw [scan] at ok
    by_cases high : k≥12
    · simp [high] at ok
    by_cases h : inside p
    · rw [ite_eq_right high,ite_eq_left h] at ok
      simp only [v.2 p h] at ok
      have tr := Trip.next trip more
      have time' := At.step time
      have v' := writes v h
      rw [show s+(n+1)=s+1+n by omega]
      by_cases hit : F b p=H
      · have hit' : nextPose p (val b p)=(0,0,0) := hit
        rw [ite_eq_left hit',hit'] at ok
        rw [hit] at time' tr
        have back := Earlier.realAt r tr
        have next : Run (if 4<l.length+1 then k+1 else 0) (update b p) := by
          split
          · exact .next run tr (by simp;omega)
          · exact .start back
        exact ih back .beginTrip (.inr rfl) next time' v' ok
      · have miss : nextPose p (val b p)≠(0,0,0) := hit
        rw [ite_eq_right miss] at ok
        exact ih r tr (.inl hit) run time' v' ok
    · simp [high,h] at ok

theorem attain (check : scan clock (0,0,0) blank 0 0=true) :
    ∃ d, At 388971120 d H ∧ Run 12 d :=
  sound .origin .beginTrip (.inr rfl) (.start .origin) .origin initial (n:=clock) check
#print axioms attain
end Replay
