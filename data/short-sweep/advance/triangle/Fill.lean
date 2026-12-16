import Bounds

/-!
The bounding box is the inclusive integer rectangle of all visited
positions through time i. Its sides can change part way through a block.
-/
namespace StripMotion.Triangle
open StripGeometry

def Size (i a b : Nat) :=
  ∃ l r y z : Int, BoxAt i l r y z ∧ a=(r-l+1).toNat ∧ b=(z-y+1).toNat

theorem extendBox {i : Nat} {l r d u : Int} (q : BoxAt i l r d u) :
    let p:=pathOf literal (i+1)
    BoxAt (i+1) (min l p.1) (max r p.1) (min d p.2) (max u p.2) := by
  let p:=pathOf literal (i+1)
  have now : Territory literal (i+1) (p.1,p.2) := ⟨_,Nat.le_refl _,rfl⟩
  constructor
  · rintro _ ⟨j,h,rfl⟩
    by_cases last : j=i+1
    · subst j
      omega
    have old:=q.all (pathOf literal j) ⟨j,by omega,rfl⟩
    omega
  · by_cases left : l ≤ p.1
    · rw [Int.min_eq_left left]
      obtain ⟨k,b⟩:=q.left
      exact ⟨k,enlarge (by omega) b⟩
    · rw [Int.min_eq_right (show p.1≤l by omega)]
      exact ⟨p.2,now⟩
  · by_cases right : p.1 ≤ r
    · rw [Int.max_eq_left right]
      obtain ⟨k,b⟩:=q.right
      exact ⟨k,enlarge (by omega) b⟩
    · rw [Int.max_eq_right (show r≤p.1 by omega)]
      exact ⟨p.2,now⟩
  · by_cases below : d ≤ p.2
    · rw [Int.min_eq_left below]
      obtain ⟨k,b⟩:=q.south
      exact ⟨k,enlarge (by omega) b⟩
    · rw [Int.min_eq_right (show p.2≤d by omega)]
      exact ⟨p.1,now⟩
  · by_cases above : p.2 ≤ u
    · rw [Int.max_eq_left above]
      obtain ⟨k,b⟩:=q.north
      exact ⟨k,enlarge (by omega) b⟩
    · rw [Int.max_eq_right (show u≤p.2 by omega)]
      exact ⟨p.1,now⟩

theorem measured (i : Nat) : ∃ a b, Size i a b := by
  suffices h : ∃ l r d u : Int, BoxAt i l r d u by
    obtain ⟨l,r,d,u,q⟩:=h
    exact ⟨_,_,l,r,d,u,q,rfl,rfl⟩
  induction i with
  | zero =>
    have z : Territory literal 0 (0,0) := ⟨0,by omega,rfl⟩
    refine ⟨0,0,0,0,⟨?_,⟨0,z⟩,⟨0,z⟩,⟨0,z⟩,⟨0,z⟩⟩⟩
    rintro p ⟨j,h,rfl⟩
    obtain rfl : j=0 := by omega
    decide
  | succ i ih =>
    obtain ⟨l,r,d,u,q⟩:=ih
    exact ⟨_,_,_,_,extendBox q⟩

theorem grows {i j a b f g : Nat} (q : Size i a b) (p : Size j f g) (le : i≤j) :
    a≤f ∧ b≤g := by
  obtain ⟨l,r,d,u,small,rfl,rfl⟩:=q
  obtain ⟨L,R,D,U,big,rfl,rfl⟩:=p
  obtain ⟨_,l⟩:=small.left
  obtain ⟨_,r⟩:=small.right
  obtain ⟨_,d⟩:=small.south
  obtain ⟨_,u⟩:=small.north
  have hl:=(big.all _ (enlarge le l)).1
  have hr:=(big.all _ (enlarge le r)).2.1
  have hd:=(big.all _ (enlarge le d)).2.2.1
  have hu:=(big.all _ (enlarge le u)).2.2.2
  simp only at hl hr hd hu
  omega

def HalfFill : Prop :=
  ∀ m : Nat, ∃ T : Nat, 0<T ∧ ∀ i a b, T≤i → Size i a b →
    m*(2*Area literal i-a*b)≤a*b ∧ m*(a*b-2*Area literal i)≤a*b

variable {s t : State Nat}

theorem joinSize (ev : Evidence s t) {n : Nat} (large : 4≤n) :
    Size (clock n) (282+6*n) (451+12*n) :=
  ⟨_,_,_,_,exactBox ev n large,by omega,by omega⟩

theorem sides (ev : Evidence s t) {k i a b : Nat} (before : clock k≤i)
    (after : i<clock (k+1)) (big : 4≤k) (size : Size i a b) :
    282+6*k≤a ∧ a≤288+6*k ∧ 451+12*k≤b ∧ b≤463+12*k := by
  have lo:=grows (joinSize ev big) size before
  have hi:=grows size (joinSize ev (show 4≤k+1 by omega)) (Nat.le_of_lt after)
  omega

theorem boundedAspect (ev : Evidence s t) {i a b : Nat} (big : clock 4≤i) (size : Size i a b) :
    b+101≤2*a ∧ 2*a≤b+125 := by
  obtain ⟨k,lo,hi⟩:=clock_index (Nat.le_trans (monotone (by decide : 0≤4)) big)
  have large : 4≤k := by
    by_cases h : 4≤k
    · exact h
    have:=monotone (show k+1≤4 by omega)
    omega
  have := sides ev lo hi large size
  omega

theorem half (ev : Evidence s t) : HalfFill := by
  intro m
  let d:=13000*m+4
  refine ⟨clock d,by unfold clock;omega,?_⟩
  intro i a b big size
  obtain ⟨k,lo,hi⟩:=clock_index (Nat.le_trans (monotone (Nat.zero_le _)) big)
  have large : d≤k := by
    by_cases h : d≤k
    · exact h
    have:=monotone (show k+1≤d by omega)
    omega
  obtain ⟨la,ua,lb,ub⟩:=sides ev lo hi (by unfold d at large;omega) size
  have x : 127182+6090*k+72*(k*k)≤a*b := by
    apply Nat.le_trans _ (Nat.mul_le_mul la lb)
    grind
  have y : a*b≤133344+6234*k+72*(k*k) := by
    apply Nat.le_trans (Nat.mul_le_mul ua ub)
    grind
  have below:=area_mono literal lo
  have above:=area_mono literal (Nat.le_of_lt hi)
  rw [areaAt ev.toCertificate] at below
  rw [areaAt ev.toCertificate,nextCount] at above
  unfold departed at below above
  have bound : m*(13000*(k+1))≤a*b := by
    rw [←Nat.mul_assoc, Nat.mul_comm m 13000]
    apply Nat.le_trans (Nat.mul_le_mul_right (k+1) (show 13000*m≤k by unfold d at large;omega))
    rw [Nat.mul_add,Nat.mul_one]
    omega
  constructor
  · apply Nat.le_trans _ bound
    apply Nat.mul_le_mul_left
    omega
  · apply Nat.le_trans _ bound
    apply Nat.mul_le_mul_left
    omega

end StripMotion.Triangle
