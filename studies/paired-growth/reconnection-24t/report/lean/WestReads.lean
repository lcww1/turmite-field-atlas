import Digits
namespace WestReads
open West Flow Paint Axis Bands Shield Rim Passage WestGate FirstSegment Bypass WestAccess Digits
variable {a b start : Board} {p : Pose} {l : List Pose} {s : State} {n k : Nat}

theorem off {j : Nat} (lo : 150 ≤ j) (hi : j<722) (h : lowStrip p) :
    ¬same (slot j) p := by
  intro eq
  have v := (info lo hi).2.1
  rw [eq.1,eq.2] at v
  unfold lowStrip safe at h
  unfold frontier absY at v
  split at v <;> omega

theorem stable (init : clean s.1) (h : ∀ i<n, lowStrip (walk s i).2) :
    clean (walk s n).1 := by
  induction n with
  | zero => exact init
  | succ n ih =>
    have prev := ih (fun i hi => h i (by omega))
    intro j lo hi
    rw [walk]
    change val (update (walk s n).1 (walk s n).2) _ = _
    rw [away _ (off lo hi (h n (by omega)))]
    exact prev _ lo hi

theorem atCorner (r : Reach a H) (blank : untouched a) (pairs : paired a)
    (len : n+k=37) (t : along a s) (loc : s.2=joint k) (ok : ready a k)
    (strip : clean s.1) :
    along a (walk s (4*n)) ∧ (walk s (4*n)).2=joint 37 ∧ clean (walk s (4*n)).1 := by
  induction n generalizing k s with
  | zero =>
    have eq : k=37 := by omega
    subst k;exact ⟨t,loc,strip⟩
  | succ n ih =>
    obtain ⟨t1,p1,prior⟩ := rise r t loc (by omega) blank pairs (ok _ (by omega) (by omega))
    have c := ih (k:=k+1) (by omega) t1 p1 (fun m lo hi => ok m (by omega) hi)
      (stable strip prior)
    rwa [add,show 4+4*n=4*(n+1) by omega] at c

theorem onExit (r : Reach a H) (rim : clear a) (bar : barred a) (trip : Trip a b p l)
    (len : l.length=n+1) (prior : ∀ i ≤ n, inside (orbit a i)) (out : ¬inside p) :
    clean b := by
  obtain ⟨where0,first,counts⟩ := geometry r trip
  rw [len] at where0 first counts
  have gone : ¬inside (orbit a (n+1)) := where0.symm ▸ out
  have north := upper (atHomeSymmetric r) first prior gone
  have miss (i : Nat) (hi : i ≤ n) : ¬frontier (orbit a i).1 (orbit a i).2.1 := by
    intro bad
    have high := highEdge (admissible a i) (prior i hi) bad
    obtain ⟨j,hj,le,closed⟩ := bar
    exact closed (required (fun u h => prior u (by omega)) (fun u h => north u (by omega))
      (by omega) (show j ≤ level (orbit a i) by omega))
  intro j lo hi
  have absent (i : Nat) (h : i ≤ n+1) : hits a (slot j).1 (slot j).2.1 i=0 := by
    induction i with
    | zero => rfl
    | succ i ih =>
      have diff : ¬same (slot j) (orbit a i) := by
        intro eq
        have pass := (info lo hi).2.1
        rw [eq.1,eq.2] at pass
        apply miss i (by omega)
        simpa [absY,north i (by omega)] using pass
      unfold same at diff
      rw [hits,ite_eq_right diff,ih (by omega)]
  have go {d : Board} {z : Pose} {xs} (path : Trip a d z xs) : Reach d z := by
    induction path with
    | beginTrip => exact r
    | next _ _ prev => exact .step prev
  have reach := go trip
  have count := counts (slot j).1 (slot j).2.1
  rw [absent _ (by omega),Nat.add_zero,Nat.mod_eq_of_lt (smallDigits reach _ _),
    Nat.mod_eq_of_lt (smallDigits r _ _)] at count
  exact count.trans (readAt r rim _ (info lo hi).2.1)

def exactReads (s : State) (d : Nat) :=
  ∀ i<570, val (walk s (d+i)).1 (walk s (d+i)).2 = predicted (152+i)

theorem certificate (pair0 : paired start) (clear0 : clear start) (blank0 : untouched start)
    (w : Waiting start a) (bar : barred a) (r : Reach a H) (trip : Trip a b p l)
    (len : l.length=n+1) (prior : ∀ i ≤ n, inside (orbit a i)) (out : ¬inside p) :
    ∃ k < 38, orbit a n = west k ∧ flag a k ∧
      ((∀ m, k<m → m<38 → ¬flag a m) →
        success (b,p) (150-4*k) ∧ exactReads (b,p) (150-4*k)) := by
  obtain ⟨k,hk,gate,test,go⟩ := westTiming pair0 clear0 blank0 w bar r trip len prior out
  have ok (no : ∀ m, k<m → m<38 → ¬flag a m) : ready a k := by
    intro m lo hi active
    exact ⟨Classical.byContradiction (fun h => no m lo hi ⟨active,.inr ⟨by omega,h⟩⟩),
      Classical.byContradiction (fun h => no m lo hi ⟨active,.inl h⟩)⟩
  refine ⟨k,hk,gate,test,fun no => ⟨go no,?_⟩⟩
  have pos := (geometry r trip).1
  rw [len,orbit,gate] at pos
  have loc : p=joint k := by
    rw [← pos]
    simp only [F,val,west]
    rw [keep _ (c:=5) (iff_of_false test.1 (by decide))];rfl
  have rim := protectedRim w clear0
  obtain ⟨t,v,z⟩ := atCorner (n:=37-k) (s:=(b,p)) r (preserveWest w blank0) (after w pair0)
    (by omega) ⟨_,trip⟩ loc (ok no) (onExit r rim bar trip len prior out)
  intro i hi
  have e := reads r rim t v z (2+i) (by omega)
  rwa [add,show 4*(37-k)+(2+i)=150-4*k+i by omega,show 150+(2+i)=152+i by omega] at e
#print axioms certificate
end WestReads
