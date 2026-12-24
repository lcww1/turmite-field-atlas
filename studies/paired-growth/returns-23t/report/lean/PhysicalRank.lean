import Nested
/- A physical lower bound. The rank of a read is the number of complete
   returns since the chosen home. Within a trip the frozen initial turn is
   used for routing, but every actual write still counts. -/
namespace PhysicalRank
open West Flow Paint Axis Passage Nested
abbrev Potential := Pose → Nat
def other (p : Pose) : Pose := (p.1,p.2.1,(p.2.2+2)%4)
def wait (d : Nat) := if d=0 then 1 else if d≤4 then 5-d else 11-d

variable {a b c : Board} {p q z : Pose} {l : List Pose}
variable {D : Potential} {A U : Region} {k n : Nat}

def rank (a : Board) : Nat → Nat
  | 0 => 0
  | n+1 => rank a n + if (atMove a (n+1)).2=H then 1 else 0

structure Slope (a : Board) (A : Region) (D : Potential) : Prop where
  root : D H=0
  rise : ∀ p, legal p → A p → ∀ v, A (nextPose p v) →
    D p < D (nextPose p v) →
    D (nextPose p v) ≤ D (other p) ∧
    D (nextPose p v) ≤ D p + wait (val a p) ∧
    ¬(left v ↔ left (val a p))

def budget (a b : Board) (D : Potential) (k : Nat) :=
  ∀ p, legal p → 0≤p.2.1 → k≤D (other p) →
   ∃ i≤k-D p, val b p=(val a p+i)%10

theorem cost {d i : Nat} (small : d<10)
    (changed : ¬(left ((d+i)%10) ↔ left d)) : wait d ≤ i := by
  unfold left at changed
  unfold wait
  split <;> try split <;> omega
  omega

theorem otherEq (x : legal p) (y : legal q) (e : same p q) (ne : p≠q) :
    q=other p := by
  rcases p with ⟨u,v,h⟩
  rcases q with ⟨w,r,g⟩
  simp [legal,same,other] at *
  omega

def limited (D : Potential) (k : Nat) (l : List Pose) :=
  ∀ z∈l, 0≤z.2.1 → D z≤k

theorem only (r : Reach b H) (tr : Trip b c q l) (v : limited D k l)
    (leg : legal p) (up : 0≤p.2.1) (lt : k<D (other p)) :
    ∀ z∈l, same p z → p=z := by
  intro z mem eq
  obtain ⟨_,h⟩ := atHome r
  by_cases id : p=z
  · exact id
  have old := v z mem (by rw [←eq.2];exact up)
  rw [otherEq leg ((track h tr).earlier z mem).1 eq id] at old
  omega

theorem actual (r : Reach b H) (tr : Trip b c q l) (uniq : ∀ z∈l, same p z → p=z) :
    val c p=if p∈l then (val b p+1)%10 else val b p := by
  induction tr with
  | beginTrip => simp
  | @next d z t tr more ih =>
    have old := ih (fun w m => uniq w (List.mem_cons_of_mem _ m))
    by_cases e : p=z
    · subst z
      have fresh := (List.nodup_cons.mp (simpleTrip r (Trip.next tr more))).1
      rw [change,old]
      simp [fresh]
    · have diff : ¬same p z := fun h => e (uniq z (by simp) h)
      rw [away d diff,old]
      simp [e]

theorem renewal (r : Reach b H) (tr : Trip b c H l) (v : limited D k l)
    (money : budget a b D k) : budget a c D (k+1) := by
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
    (money : budget a b D k) (leg : legal p) (up : 0≤p.2.1)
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

structure Stage (a : Board) (D : Potential) (k : Nat) (c : Board) (p : Pose) : Prop where
  bound : 0≤p.2.1 → D p≤k
  state : ∃ b l, Reach b H ∧ Trip b c p l ∧ (p≠H ∨ l=[]) ∧
       limited D k l ∧ budget a b D k

theorem step (r : Reach a H) (s : Slope a A D)
    (old : Stage a D k c p) (here : 0≤p.2.1 → A p)
    (there : 0≤(F c p).2.1 → A (F c p)) :
    Stage a D (k+if F c p=H then 1 else 0) (update c p) (F c p) := by
  obtain ⟨bound,b,l,reach,tr,more,v,money⟩ := old
  have full := Trip.next tr more
  have prev : limited D k (p::l) := by
    intro z mem
    rcases List.mem_cons.mp mem with e|m
    · exact e.symm ▸ bound
    · exact v z m
  by_cases home : F c p=H
  · rw [ite_eq_left home,home]
    rw [home] at full
    exact ⟨fun _ => by rw [s.root];omega,_,_,Earlier.realAt reach full,
      .beginTrip,.inr rfl,by simp [limited],renewal reach full prev money⟩
  · rw [ite_eq_right home,Nat.add_zero]
    refine ⟨?_,_,_,reach,full,.inl home,prev,money⟩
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
    (s : Slope a A D) (ok : still a U n) :
    Stage a D (rank a n) (atMove a n).1 (atMove a n).2 := by
  induction n with
  | zero =>
    refine ⟨fun _ => Nat.le_of_eq s.root,a,[],r,.beginTrip,.inr rfl,by simp [limited],?_⟩
    intro x _ _ _
    exact ⟨0,by omega,by rw [Nat.add_zero,Nat.mod_eq_of_lt (show val a x<10 from smallDigits r _ _)]⟩
  | succ n ih =>
    have prev : still a U n := fun i le => ok i (by omega)
    exact step r s (ih prev) (upper r g h prev) (upper r g h ok)

theorem earlier (stage : Stage a D k c p) (leg : legal p)
    (up : 0≤p.2.1) (lt : k<D (other p)) :
    ∃ i≤k-D p, val c p=(val a p+i)%10 := by
  obtain ⟨_,b,l,reach,tr,more,v,money⟩ := stage
  have fresh := (List.nodup_cons.mp (simpleTrip reach (Trip.next tr more))).1
  rw [actual reach tr (only reach tr v leg up lt),ite_eq_right fresh]
  exact money p leg up (by omega)

-- A static lower bound on each candidate, including the case in which
-- rank has already reached the label placed on the protected heading.
theorem firstRank (r : Reach a H) (g : Closed a U) (m : paired U)
    (h : Upper U A) (s : Slope a A D)
    (f : first a U n) :
    let z := (atMove a n).2
    D z ≤ rank a n ∧
    min (D (other z)) (D z + wait (val a z) - 1) ≤ rank a n := by
  have stage := physical r g h s f.1
  have c := candidateAt r g m h f
  have bound := stage.bound c.2.1
  refine ⟨bound,?_⟩
  by_cases gap : rank a n < D (other (atMove a n).2)
  · obtain ⟨i,le,read⟩ := earlier stage c.1 c.2.1 gap
    obtain ⟨_,_,sw⟩ := port r g f
    have small : val a (atMove a n).2 < 10 := smallDigits r _ _
    rw [read] at sw
    unfold instant at sw
    unfold wait
    split <;> try split <;> omega
    omega
  · omega
#print axioms physical
#print axioms firstRank
end PhysicalRank
