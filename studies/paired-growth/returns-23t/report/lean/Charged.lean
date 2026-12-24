import PhysicalRank
import PairRate
/- Discount each trip forced into the right square. For these trips the
   only upper cells written are home and east. Their opposite headings
   have label zero, so no rising edge can spend these writes. -/
namespace Charged
open West Flow Paint Axis Passage Nested PhysicalRank
variable {a b c : Board} {p q z : Pose} {l : List Pose}
variable {D : Potential} {A U : Region} {k n : Nat}

def free (D : Potential) :=
  ∀ p, legal p → (same p H ∨ same p PairBounds.E) → D (other p) = 0

def funds (a b : Board) (D : Potential) (k : Nat) :=
  ∀ p, legal p → 0≤p.2.1 → k<D (other p) →
   ∃ i≤k-D p, val b p=(val a p+i)%10
theorem renewal (r : Reach b H) (tr : Trip b c H l) (v : limited D k l)
    (money : funds a b D k) : funds a c D (k+1) := by
  intro z leg up le
  obtain ⟨i,w,old⟩ := money z leg up (by omega)
  have inc := actual r tr (only r tr v leg up (by omega))
  by_cases mem : z∈l
  · have := v z mem up
    refine ⟨i+1,by omega,?_⟩
    rw [inc,ite_eq_left mem,old]
    omega
  · exact ⟨i,by omega,by rw [inc,ite_eq_right mem,old]⟩

theorem moveBound (r : Reach a H) (s : Slope a A D)
    (money : funds a b D k) (leg : legal p) (up : 0≤p.2.1)
    (start : A p) (endpt : A (F b p)) (le : D p≤k) : D (F b p)≤k := by
  by_cases over : k<D (F b p)
  · obtain ⟨opp,bound,no⟩ := s.rise p leg start (val b p) endpt (by change D p < D (F b p);omega)
    unfold F at over
    obtain ⟨i,small,digit⟩ := money p leg up (by omega)
    rw [digit] at no
    have sm : val a p<10 := smallDigits r _ _
    have := cost sm no
    omega
  · omega


theorem skip (r : Reach b H) (tr : Trip b c H [PairBounds.D,PairBounds.C,PairBounds.E,H])
    (z : free D) (money : funds a b D k) : funds a c D k := by
  intro p leg up gap
  obtain ⟨i,le,w⟩ := money p leg up gap
  refine ⟨i,le,?_⟩
  obtain ⟨_,t⟩ := atHome r
  rw [←w]
  apply (track t tr).untouched
  intro q mem eq
  have no : ¬(same p H ∨ same p PairBounds.E) := fun e => by
    rw [z p leg e] at gap;omega
  simp only [List.mem_cons,List.not_mem_nil,or_false] at mem
  rcases mem with rfl|rfl|rfl|rfl
  · simp [same,PairBounds.D] at eq;omega
  · simp [same,PairBounds.C] at eq;omega
  · exact no (.inr eq)
  · exact no (.inl eq)

structure State (a : Board) (D : Potential) (n : Nat) (c : Board) (p : Pose) : Prop where
  state : ∃ k b l, Reach b H ∧ Trip b c p l ∧ (p≠H ∨ l=[]) ∧
       limited D k l ∧ funds a b D k ∧ (0≤p.2.1 → D p≤k) ∧
       6*k + PairBounds.bank b ≤ 5*n + PairBounds.bank a

theorem step (r : Reach a H) (s : Slope a A D) (zero : free D)
    (old : State a D n c p) (here : 0≤p.2.1 → A p)
    (there : 0≤(F c p).2.1 → A (F c p)) :
    State a D (n+if F c p=H then 1 else 0) (update c p) (F c p) := by
  obtain ⟨k,b,l,reach,tr,more,v,money,bound,pay⟩ := old.state
  have full := Trip.next tr more
  have prev : limited D k (p::l) := by
    intro z mem
    rcases List.mem_cons.mp mem with e|m
    · exact e.symm ▸ bound
    · exact v z m
  by_cases home : F c p=H
  · rw [ite_eq_left home,home]
    rw [home] at full
    have tax := PairBounds.payment reach full (by simp)
    by_cases active : PairBounds.live b
    · have := tax.1 active
      exact ⟨k+1,_,_,Earlier.realAt reach full,.beginTrip,.inr rfl,
        by simp [limited],renewal reach full prev money,fun _ => by rw [s.root];omega,by omega⟩
    · obtain ⟨eq,w⟩ := tax.2 active
      rw [eq] at full
      exact ⟨k,_,_,Earlier.realAt reach full,.beginTrip,.inr rfl,
        by simp [limited],skip reach full zero money,fun _ => by rw [s.root];omega,by omega⟩
  · rw [ite_eq_right home,Nat.add_zero]
    refine ⟨k,_,_,reach,full,.inl home,prev,money,?_,pay⟩
    intro endUp
    have real0 := Earlier.realAt reach tr
    have above : 0≤p.2.1 := by
      by_cases below : p.2.1<0
      · exact False.elim (home (onlyHome real0 below endUp))
      · omega
    have e := frozenStep reach tr more
    have next := there endUp
    rw [e] at next ⊢
    exact moveBound r s money (colours real0).1 above (here above) next (bound above)

theorem physical (r : Reach a H) (g : Closed a U) (h : Upper U A)
    (s : Slope a A D) (zero : free D) (ok : still a U n) :
    State a D (rank a n) (atMove a n).1 (atMove a n).2 := by
  induction n with
  | zero =>
    refine ⟨0,a,[],r,.beginTrip,.inr rfl,by simp [limited],?_,
       fun _ => Nat.le_of_eq s.root,by simp [rank]⟩
    intro x _ _ _
    exact ⟨0,by omega,by rw [Nat.add_zero,Nat.mod_eq_of_lt (show val a x<10 from smallDigits r _ _)]⟩
  | succ n ih =>
    have prev : still a U n := fun i le => ok i (by omega)
    exact step r s zero (ih prev) (upper r g h prev) (upper r g h ok)

/-- The static cost needs this many trips after removing every compulsory
    right square. Convert back to a lower bound on ordinary completed trips. -/
theorem firstBound (r : Reach a H) (g : Closed a U) (m : paired U)
    (h : Upper U A) (s : Slope a A D) (zero : free D)
    (f : first a U n) :
    let z := (atMove a n).2
    6 * min (D (other z)) (D z + wait (val a z) - 1) ≤
        5 * rank a n + PairBounds.bank a := by
  obtain ⟨k,b,l,reach,tr,more,v,money,bound,pay⟩ := (physical r g h s zero f.1).state
  have c := candidateAt r g m h f
  have le := bound c.2.1
  let z := (atMove a n).2
  suffices min (D (other z)) (D z + wait (val a z) - 1) ≤ k by
    exact Nat.le_trans (Nat.mul_le_mul_left _ this) (by omega)
  by_cases gap : k < D (other z)
  · have fresh := (List.nodup_cons.mp (simpleTrip reach (Trip.next tr more))).1
    obtain ⟨i,li,read⟩ := money z c.1 c.2.1 gap
    obtain ⟨_,_,sw⟩ := port r g f
    rw [actual reach tr (only reach tr v c.1 c.2.1 gap),ite_eq_right fresh,read] at sw
    change D z ≤ k at le
    change instant ((val a z+i)%10) at sw
    have small : val a z < 10 := smallDigits r _ _
    unfold instant at sw
    unfold wait
    split <;> try split <;> omega
    omega
  · omega
#print axioms firstBound
end Charged
