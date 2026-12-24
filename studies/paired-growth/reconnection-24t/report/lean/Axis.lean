import Excursion
import Delay
/- Geometric consequences of the edge-label proof for physical RLLLLRRRRR.
   The argument also covers a trip that has not yet returned. -/
namespace Axis
open West Flow Paint

def symm (b : Board) := ∀ x y, b x (-1-y) = b x y

/-- Reflection about y = −1/2 with the direction of traversal reversed. -/
def rev : Pose → Pose
  | (x,y,0) => (x,-y,0)
  | (x,y,1) => (x-1,-1-y,3)
  | (x,y,2) => (x,-2-y,2)
  | (x,y,_) => (x+1,-1-y,1)

def orbit (a : Board) : Nat → Pose
  | 0 => H
  | n+1 => F a (orbit a n)

variable {a b : Board} {p : Pose} {l : List Pose}
theorem admissible (a : Board) (n : Nat) : legal (orbit a n) := by
  induction n with
  | zero => simp [orbit,H,legal]
  | succ _ ih => exact valid _ _ ih

theorem backwards (s : symm a) (v : legal p) :
    F a (rev (F a p)) = rev p ∧
    (rev (F a p)).1 = p.1 ∧ (rev (F a p)).2.1 = -1-p.2.1 := by
  rcases p with ⟨x,y,h⟩
  simp only [legal] at v
  have d : h=0 ∨ h=1 ∨ h=2 ∨ h=3 := by omega
  rcases d with rfl|rfl|rfl|rfl <;>
    by_cases t : 1 ≤ a x y ∧ a x y ≤ 4 <;>
    simp [F,val,nextPose,t,rev,show -(y+1) = -1-y by omega,
      show -2-(y-1) = -1-y by omega,s x y] <;> omega

theorem boundary (v : legal p) (c : Nat) (down : 0 ≤ p.2.1)
    (land : (nextPose p c).2.1 < 0) : rev (nextPose p c) = nextPose p c := by
  rcases p with ⟨x,y,h⟩
  simp only [legal] at v
  have d : h=0 ∨ h=1 ∨ h=2 ∨ h=3 := by omega
  rcases d with rfl|rfl|rfl|rfl <;>
    by_cases t : 1 ≤ c ∧ c ≤ 4 <;>
    simp [nextPose,t,rev] at land down ⊢ <;> omega

/-- Departure counts along the frozen trajectory. -/
def hits (a : Board) (x y : Int) : Nat → Nat
  | 0 => 0
  | n+1 => hits a x y n + if x = (orbit a n).1 ∧ y = (orbit a n).2.1 then 1 else 0

theorem geometry (r : Reach a H) (t : Trip a b p l) :
    orbit a l.length = p ∧
    (∀ i, 0 < i → i < l.length → orbit a i ≠ H) ∧
    (∀ x y, b x y % 10 = (a x y + hits a x y l.length) % 10) := by
  induction t with
  | beginTrip => simp [hits,orbit]
  | @next b p l t h ih =>
    obtain ⟨place,first,ct⟩ := ih
    simp only [List.length_cons,orbit,place,frozenStep r t h]
    refine ⟨trivial,?_,?_⟩
    · intro i pos lt
      by_cases e : i = l.length
      · subst i
        rw [place]
        rcases h with ne|nil
        · exact ne
        · simp [nil] at pos
      · exact first _ pos (by omega)
    · intro x y
      rw [hits,place]
      by_cases e : x=p.1 ∧ y=p.2.1
      · rcases e with ⟨rflx,rfly⟩
        subst x y
        have eq := ct p.1 p.2.1
        simp [update,put,val]
        omega
      · simp [update,put,e,ct]

theorem reflect (s : symm a) {n : Nat} (close : orbit a n = H)
    (i : Nat) (bound : i ≤ n) : rev (orbit a (n-i)) = orbit a i := by
  induction i with
  | zero => rw [Nat.sub_zero,close];rfl
  | succ i ih =>
    rw [orbit, ← ih (by omega), show n-i=n-(i+1)+1 by omega,orbit]
    exact (backwards s (admissible a _)).1.symm

theorem balance (s : symm a) {n : Nat} (close : orbit a n = H)
    (x y : Int) (k : Nat) (bound : k ≤ n) :
    hits a x (-1-y) k + hits a x y (n-k) = hits a x y n := by
  induction k with
  | zero => simp [hits]
  | succ k ih =>
    have prior := ih (by omega)
    rw [show n-k=n-(k+1)+1 by omega,hits] at prior
    have eq := reflect s close k (by omega)
    rw [show n-k=n-(k+1)+1 by omega,orbit] at eq
    have site := (backwards s (admissible a (n-(k+1)))).2
    rw [eq] at site
    simp only [hits,site.1,site.2,show (-1-y = -1-(orbit a (n-(k+1))).2.1) ↔
         y = (orbit a (n-(k+1))).2.1 by omega]
    omega

theorem homeAgain (r : Reach a H) (s : symm a) (t : Trip a b H l)
    (small : ∀ x y, b x y < 10) : symm b := by
  obtain ⟨close,_,ct⟩ := geometry r t
  intro x y
  have visits := balance s close x y l.length (Nat.le_refl _)
  simp [hits] at visits
  have eq := ct x (-1-y)
  rw [visits,s x y,← ct] at eq
  exact (Nat.mod_eq_of_lt (small x (-1-y))).symm.trans
    (eq.trans (Nat.mod_eq_of_lt (small x y)))


theorem smallDigits (r : Reach b p) : ∀ x y, b x y < 10 := by
  induction r with
  | origin => simp
  | @step b p _ ih =>
    intro x y
    simp only [update,put]
    split
    · omega
    · exact ih _ _

/-- Every reachable state lies within a trip from a symmetric home.
    No assumption that the unfinished trip will terminate is needed. -/
theorem decompose (r : Reach b p) :
    ∃ a l, Reach a H ∧ symm a ∧ Trip a b p l := by
  induction r with
  | origin => exact ⟨_,_,.origin,fun _ _ => rfl,.beginTrip⟩
  | @step b p h ih =>
    obtain ⟨a,l,u,s,t⟩ := ih
    by_cases eq : p = H
    · subst p
      exact ⟨b,[H],h,homeAgain u s t (smallDigits h),.next .beginTrip (.inr rfl)⟩
    · exact ⟨a,p::l,u,s,.next t (.inl eq)⟩

theorem atHomeSymmetric (r : Reach b H) : symm b := by
  obtain ⟨_,_,u,s,t⟩ := decompose r
  exact homeAgain u s t (smallDigits r)

/-- A fixed incoming edge forces the continuation to retrace
    the reflected prefix up to home. -/
theorem midpoint (s : symm a) {k : Nat} (fixed : rev (orbit a k) = orbit a k)
    (i : Nat) (bound : i ≤ k) : orbit a (k+i) = rev (orbit a (k-i)) := by
  induction i with
  | zero => simp [fixed]
  | succ i ih =>
    rw [← Nat.add_assoc,orbit,ih (by omega),show k-i=k-(i+1)+1 by omega,orbit]
    exact (backwards s (admissible a _)).1

theorem noCollision (a : Board) {i j : Nat} (lt : i < j)
    (eq : orbit a i = orbit a j) : orbit a (j-i) = H := by
  induction i generalizing j with
  | zero => simpa [orbit] using eq.symm
  | succ i ih =>
    cases j with
    | zero => omega
    | succ j =>
      rw [orbit,orbit] at eq
      rw [Nat.succ_sub_succ_eq_sub]
      exact ih (Nat.lt_of_succ_lt_succ lt)
        (inject a (admissible _ _) (admissible _ _) eq)

theorem crossed {n : Nat} (south : (orbit a n).2.1 < 0) :
    ∃ k, 0 < k ∧ k ≤ n ∧ rev (orbit a k) = orbit a k := by
  induction n with
  | zero => simp [orbit,H] at south
  | succ n ih =>
    by_cases h : (orbit a n).2.1 < 0
    · obtain ⟨k,hk,le,eq⟩ := ih h
      exact ⟨k,hk,by omega,eq⟩
    · exact ⟨n+1,by omega,by omega,boundary (admissible _ n) (val a (orbit a n))
         (by omega) south⟩

theorem secondFixed (s : symm a) {k n : Nat}
    (first : ∀ i, 0 < i → i < n → orbit a i ≠ H)
    (start : 0 < k) (lt : k < n)
    (down : rev (orbit a k) = orbit a k)
    (up : rev (orbit a n) = orbit a n) : orbit a n = H := by
  have home : orbit a (k+k) = H := by
    rw [midpoint s down k (by omega),Nat.sub_self]
    rfl
  by_cases done : k+k = n
  · exact done ▸ home
  have le : n < k+k := by
    apply Nat.lt_of_not_ge
    intro h
    exact first _ (by omega) (by omega) home
  have e := midpoint s down (n-k) (by omega)
  rw [show k+(n-k)=n by omega] at e
  have eq : orbit a n = orbit a (k-(n-k)) := by
    have invol : ∀ i, rev (rev (orbit a i)) = orbit a i := by
      intro i
      have leg := admissible a i
      generalize orbit a i = q at *
      rcases q with ⟨x,y,h⟩
      simp only [legal] at leg
      have d : h=0 ∨ h=1 ∨ h=2 ∨ h=3 := by omega
      rcases d with rfl|rfl|rfl|rfl <;> simp [rev] <;> omega
    exact up.symm.trans ((congrArg rev e).trans (invol _))
  exact False.elim (first _ (by omega : 0 < n-(k-(n-k))) (by omega)
    (noCollision a (by omega) eq.symm))


theorem ascent (v : legal p) (c : Nat) (low : p.2.1 < 0)
    (high : 0 ≤ (nextPose p c).2.1) :
    rev (nextPose p c) = nextPose p c := by
  rcases p with ⟨x,y,h⟩
  simp only [legal] at v
  have d : h=0 ∨ h=1 ∨ h=2 ∨ h=3 := by omega
  rcases d with rfl|rfl|rfl|rfl <;>
    by_cases t : 1 ≤ c ∧ c ≤ 4 <;>
    simp [nextPose,t,rev] at high low ⊢ <;> omega

/-- The northbound crossing is always home, even on an unfinished trajectory. -/
theorem onlyHome (r : Reach b p) (south : p.2.1 < 0) (north : 0 ≤ (F b p).2.1) :
    F b p = H := by
  obtain ⟨a,l,u,s,t⟩ := decompose r
  have ne : p ≠ H := by intro e; simp [e,H] at south
  have z := geometry u t
  obtain ⟨k,pos,le,e⟩ := crossed (a:=a) (n:=l.length) (by rw [z.1];exact south)
  obtain ⟨w,first,_⟩ := geometry u (Trip.next t (.inl ne))
  have up := ascent (colours r).1 (val b p) south north
  rw [← w]
  exact secondFixed s first pos (by simp;omega) e (by rw [w];exact up)

theorem prior (v : legal p) (c : Nat) {x : Int} (e : nextPose p c = (x,0,0)) :
    p.2.1 < 0 := by
  rcases p with ⟨u,y,h⟩
  simp only [legal] at v
  have d : h=0 ∨ h=1 ∨ h=2 ∨ h=3 := by omega
  rcases d with rfl|rfl|rfl|rfl <;>
    by_cases t : 1 ≤ c ∧ c ≤ 4 <;>
    simp [nextPose,t] at e ⊢ <;> omega

theorem northAt (r : Reach b p) {x : Int} (eq : p = (x,0,0)) : x = 0 := by
  cases r with
  | origin => simp [H] at eq;omega
  | @step a q r =>
    have low := prior (colours r).1 (val a q) eq
    have done := onlyHome r low (by rw [eq];simp)
    simp [done,H] at eq
    omega

theorem noLowerShortcut : ¬ Reach b (48,0,0) := by
  intro r
  have := northAt r (x:=48) rfl
  omega

/-- A segment of the unmodified physical rule beginning at a reachable lower pose. -/
structure FromLower (d : Nat → Board) (q : Nat → Pose) (n : Nat) : Prop where
  start : q 0 = (47,-6,1)
  reachable : Reach (d 0) (q 0)
  go : ∀ i < n, q (i+1) = F (d i) (q i)
  write : ∀ i < n, d (i+1) = update (d i) (q i)

variable {d : Nat → Board} {q : Nat → Pose} {n : Nat}
theorem later (w : FromLower d q n) (i : Nat) (h : i ≤ n) : Reach (d i) (q i) := by
  induction i with
  | zero => exact w.reachable
  | succ i ih =>
    rw [w.go i h,w.write i h]
    exact Reach.step (ih (by omega))

theorem alternateStep (v : legal p) (c : Nat) :
    (nextPose p c).2.2%2 + p.2.2%2 = 1 ∧
    (if p.2.2%2 = 1 then (nextPose p c).1 = p.1
     else (nextPose p c).1 = p.1+1 ∨ (nextPose p c).1 = p.1-1) := by
  rcases p with ⟨x,y,h⟩
  simp only [legal] at v
  have d0 : h=0 ∨ h=1 ∨ h=2 ∨ h=3 := by omega
  rcases d0 with rfl|rfl|rfl|rfl <;>
    by_cases t : 1 ≤ c ∧ c ≤ 4 <;> simp [nextPose,t]

theorem axisParity (w : FromLower d q n) (i : Nat) (h : i ≤ n) :
    (q i).2.2%2 + i%2 = 1 := by
  induction i with
  | zero => simp [w.start]
  | succ i ih =>
    have first := ih (by omega)
    have step := (alternateStep (colours (later w i (by omega))).1 (val (d i) (q i))).1
    simp only [w.go i h,F]
    omega

theorem actualDelay (w : FromLower d q n) (marker : q n = (48,10,0)) : 191 ≤ n := by
  have odd := axisParity w n (Nat.le_refl _)
  rw [marker] at odd
  refine Delay.lowerToMarker (x:=fun i => (q i).1) (north:=fun i => 0 ≤ (q i).2.1)
    (by simp [w.start]) (by simp [marker]) ?_ (by simp [w.start]) (by simp [marker])
    ?_ (by simpa using odd)
  · intro i h low high
    rw [w.go i h] at high ⊢
    rw [onlyHome (later w i (by omega)) (Int.lt_of_not_ge low) high]
    rfl
  · intro i h
    have even := axisParity w i (by omega)
    have step := (alternateStep (colours (later w i (by omega))).1 (val (d i) (q i))).2
    simp only [w.go i h,F]
    split <;> split at step <;> omega

#print axioms atHomeSymmetric
#print axioms onlyHome
#print axioms noLowerShortcut
#print axioms actualDelay
end Axis

