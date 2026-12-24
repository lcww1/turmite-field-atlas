import Excursion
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

end Axis
