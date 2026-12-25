import GateClock
/- A change below the axis always copies an earlier digit above it.
   This holds inside any physical trip, with no return-time hypothesis. -/
namespace Earlier
open West Flow Paint Axis Passage
variable {a b : Board} {p : Pose} {l : List Pose} {n : Nat}

theorem firstSouth (south : (orbit a n).2.1 < 0) :
    ∃ k, 0 < k ∧ k ≤ n ∧ rev (orbit a k) = orbit a k ∧
      ∀ i < k, 0 ≤ (orbit a i).2.1 := by
  suffices ∃ k, k ≤ n ∧ (orbit a k).2.1 < 0 ∧ ∀ i < k, 0 ≤ (orbit a i).2.1 by
    obtain ⟨k,le,low,prev⟩ := this
    obtain ⟨j,pos,lt,f⟩ := crossed low
    -- Choose the crossing itself, not an arbitrary fixed edge.
    cases k with
    | zero => omega
    | succ m => exact ⟨m+1,by omega,le,boundary (admissible a m)
        (val a (orbit a m)) (prev m (by omega)) low,prev⟩
  induction n using Nat.strongRecOn with
  | ind n ih =>
    by_cases prior : ∃ i < n, (orbit a i).2.1 < 0
    · -- Strong induction on a strictly shorter prefix.
      obtain ⟨i,le,low⟩ := prior
      obtain ⟨j,h,u,v⟩ := ih i (by omega) low
      exact ⟨j,by omega,u,v⟩
    · exact ⟨n,by omega,south,fun i h => by have ne : ¬ (orbit a i).2.1 < 0 := fun t => prior ⟨i,h,t⟩;omega⟩

theorem before (s : symm a) (south : (orbit a n).2.1 < 0)
    (first : ∀ i, 0 < i → i < n → orbit a i ≠ H)
    (x y : Int) (above : 0 ≤ y) :
    hits a x (-1-y) (n+1) ≤ hits a x y n := by
  obtain ⟨k,pos,le,fix,up⟩ := firstSouth south
  have home : orbit a (k+k) = H := by
    rw [midpoint s fix k (by omega),Nat.sub_self]
    rfl
  have lt : n < k+k := by
    by_cases h : n=k+k
    · rw [h,home] at south; simp [H] at south
    · have ne : ¬ k+k<n := fun h => first (k+k) (by omega) h home
      omega
  have none (i : Nat) (bound : i≤k) : hits a x (-1-y) i=0 := by
    induction i with
    | zero => rfl
    | succ i ih =>
      have := up i (by omega)
      rw [hits,ih (by omega),ite_eq_right (by omega)]
  have split0 := balance s home x y k (by omega)
  rw [none k (by omega),show k+k-k=k by omega] at split0
  have part := balance s home x y (n+1) (by omega)
  have mono (i j : Nat) (h : i≤j) : hits a x y i ≤ hits a x y j := by
    induction j with
    | zero => rw [show i=0 by omega];omega
    | succ j ih =>
      by_cases e : i=j+1
      · rw [e];omega
      · rw [hits]; have := ih (by omega);omega
  have := mono k n le
  omega

theorem realAt (r : Reach a H) (tr : Trip a b p l) : Reach b p := by
  induction tr with
  | beginTrip => exact r
  | next _ _ ih => exact .step ih

theorem physical (tr : Trip a b p l) : walk (a,H) l.length = (b,p) := by
  induction tr with
  | beginTrip => rfl
  | next _ _ ih => rw [List.length_cons,walk,ih];rfl

theorem witness (r : Reach a H) (tr : Trip a b p l)
    (x y : Int) (d : Nat) (h : d ≤ hits a x y l.length) :
    ∃ i ≤ l.length, (walk (a,H) i).1 x y = (a x y + d)%10 := by
  induction tr with
  | beginTrip =>
    have hd : d=0 := Nat.eq_zero_of_le_zero h
    exact ⟨0,by simp,by simp [walk,hd,Nat.mod_eq_of_lt (smallDigits r x y)]⟩
  | @next b p l tr cond ih =>
    by_cases lo : d ≤ hits a x y l.length
    · obtain ⟨i,le,eq⟩ := ih lo
      exact ⟨i,by simp;omega,eq⟩
    · have t := Trip.next tr cond
      have u := (geometry r t).2.2 x y
      have sameD : d = hits a x y (p::l).length := by
        simp only [List.length_cons,hits] at h ⊢
        split at h <;> split <;> omega
      have real := realAt r tr
      refine ⟨_,Nat.le_refl _,?_⟩
      rw [physical t,sameD,← u,Nat.mod_eq_of_lt (smallDigits (.step real) x y)]

theorem reflectedWrite (r : Reach a H) (tr : Trip a b p l)
    (low : p.2.1 < 0) :
    ∃ i ≤ l.length, (walk (a,H) i).1 p.1 (-1-p.2.1) = update b p p.1 p.2.1 := by
  have s := atHomeSymmetric r
  obtain ⟨pos,first,_⟩ := geometry r tr
  have prev := before s (by rw [pos];exact low) first p.1 (-1-p.2.1) (by omega)
  rw [show -1 - (-1-p.2.1)=p.2.1 by omega] at prev
  obtain ⟨i,h,eq⟩ := witness r tr _ _ _ prev
  have ne : p≠H := by intro e;rw [e] at low;simp [H] at low
  have u := (geometry r (.next tr (.inl ne))).2.2 p.1 p.2.1
  rw [List.length_cons] at u
  have real := realAt r tr
  rw [Nat.mod_eq_of_lt (smallDigits (.step real) _ _)] at u
  exact ⟨i,h,by rw [eq,s p.1 p.2.1,u]⟩
#print axioms reflectedWrite
end Earlier
