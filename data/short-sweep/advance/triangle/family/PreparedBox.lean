import PreparedArea
/-! Transfer of the inclusive box, including the truncation of the old west side. -/
namespace StripMotion.Triangle.Prepared
open StripGeometry

structure Bounds (s : State Nat) (v : Word) (i : Nat) (l r b u : Int) : Prop where
  all : ∀ z, Cover s v i z → l≤z.1 ∧ z.1≤r ∧ b≤z.2 ∧ z.2≤u
  left : ∃ y, Cover s v i (l,y)
  right : ∃ y, Cover s v i (r,y)
  south : ∃ x, Cover s v i (x,b)
  north : ∃ x, Cover s v i (x,u)

def Dimensions (s : State Nat) (v : Word) (i a b : Nat) :=
  ∃ l r y z : Int, Bounds s v i l r y z ∧ a=(r-l+1).toNat ∧ b=(z-y+1).toNat

variable {s t : State Nat} {v : Word}

theorem movePast (ev : Evidence s t) (sh : shadow s v) {i : Nat} {z : Cell}
    (seen : Territory literal i z)
    (late : 252≤z.1 ∨ z.2< -248 ∨ 232≤z.2) :
    Cover s v (i-clock 0) (image z) := by
  obtain ⟨j,hj,rfl⟩:=seen
  have h:clock 0≤j := by
    by_cases h:clock 0≤j
    · exact h
    have before:=prior (show j<clock 0 by omega)
    rw [ev.approach] at before
    have:=ev.early _ before
    omega
  refine ⟨j-clock 0,by omega,?_⟩
  rw [sh,Nat.add_sub_of_le h]

theorem trim (ev : Evidence s t) (sh : shadow s v)
    (changed : s.tape (142,-61)≠t.tape (142,-61))
    {i : Nat} {r b u : Int} (large : clock 4≤i) (box : BoxAt i (-43) r b u) :
    Bounds s v (i-clock 0) (-u-239) (-b-239) (-96) (r-238) := by
  have earlier:=exactBox ev 4 (by decide)
  have extreme : r≥252 ∧ b< -248 ∧ 232≤u := by
    obtain ⟨_,east⟩:=earlier.right
    obtain ⟨_,south⟩:=earlier.south
    obtain ⟨_,north⟩:=earlier.north
    have a:=(box.all _ (enlarge large east)).2.1
    have l:=(box.all _ (enlarge large south)).2.2.1
    have h:=(box.all _ (enlarge large north)).2.2.2
    simp only at a l h;omega
  have diff : clock 0+19344≤i := by
    exact Nat.le_trans (by decide : clock 0+19344≤clock 4) large
  constructor
  · rintro _ ⟨j,hj,rfl⟩
    have prev:=box.all (pathOf literal (clock 0+j)) ⟨_,by omega,rfl⟩
    obtain ⟨k,lo,hi⟩:=clock_index (Nat.le_add_right (clock 0) j)
    have h:=blockFrame ev lo hi
    unfold frame at h
    rw [sh]
    simp only [image]
    omega
  · obtain ⟨x,h⟩:=box.north
    exact ⟨x-238,movePast ev sh h (by simp only;omega)⟩
  · obtain ⟨x,h⟩:=box.south
    exact ⟨x-238,movePast ev sh h (by simp only;omega)⟩
  · obtain ⟨j,lt,e⟩:=firstTouch ev changed
    refine ⟨-178,j,by omega,?_⟩
    rw [sh,e]
    rfl
  · obtain ⟨y,h⟩:=box.right
    exact ⟨-y-239,movePast ev sh h (by simp only;omega)⟩

theorem joinDimensions (ev : Evidence s t) (sh : shadow s v)
    (changed : s.tape (142,-61)≠t.tape (142,-61)) {n : Nat} (hn : 4≤n) :
    Dimensions s v (clock n-clock 0) (451+12*n) (97+6*n) :=
  ⟨_,_,_,_,trim ev sh changed (monotone hn) (exactBox ev n hn),by omega,by omega⟩

theorem grows {i j a b f g : Nat} (q : Dimensions s v i a b) (p : Dimensions s v j f g)
    (le : i≤j) : a≤f ∧ b≤g := by
  have lift (z : Cell) (h : Cover s v i z) : Cover s v j z := by
    obtain ⟨w,c,e⟩:=h
    exact ⟨w,by omega,e⟩
  obtain ⟨l,r,d,u,small,rfl,rfl⟩:=q
  obtain ⟨L,R,D,U,big,rfl,rfl⟩:=p
  obtain ⟨_,l⟩:=small.left
  obtain ⟨_,r⟩:=small.right
  obtain ⟨_,d⟩:=small.south
  obtain ⟨_,u⟩:=small.north
  have hl:=(big.all _ (lift _ l)).1
  have hr:=(big.all _ (lift _ r)).2.1
  have hd:=(big.all _ (lift _ d)).2.2.1
  have hu:=(big.all _ (lift _ u)).2.2.2
  simp only at hl hr hd hu
  omega

def Density (s : State Nat) (v : Word) : Prop :=
  ∀ m : Nat, ∃ T : Nat, 0<T ∧ ∀ i a b area, T≤i → Dimensions s v i a b →
    HasSize (Cover s v i) area →
    m*(2*area-a*b)≤a*b ∧ m*(a*b-2*area)≤a*b

theorem density (ev : Evidence s t) (sh : shadow s v)
    (changed : s.tape (142,-61)≠t.tape (142,-61)) : Density s v := by
  intro m
  let d:=1100000*m+4
  refine ⟨clock d-clock 0,by unfold clock d;omega,?_⟩
  intro i a b area big dim size
  obtain ⟨k,lo,hi⟩:=clock_index (Nat.le_add_right (clock 0) i)
  have large : d≤k := by
    by_cases h : d≤k
    · exact h
    have:=monotone (show k+1≤d by omega)
    omega
  have lk : 4≤k := by unfold d at large;omega
  obtain ⟨la,lb⟩:=grows (joinDimensions ev sh changed lk) dim (by omega)
  obtain ⟨ua,ub⟩:=grows dim (joinDimensions ev sh changed (show 4≤k+1 by omega)) (by omega)
  have x : 43747+3870*k+72*(k*k)≤a*b := by
    apply Nat.le_trans _ (Nat.mul_le_mul la lb)
    grind
  have y : a*b≤47689+4014*k+72*(k*k) := by
    apply Nat.le_trans (Nat.mul_le_mul ua ub)
    grind
  have below:=area_mono literal lo
  have above:=area_mono literal (Nat.le_of_lt hi)
  rw [areaAt ev.toCertificate] at below
  rw [areaAt ev.toCertificate,nextCount] at above
  unfold departed at below above
  have bound : m*(1100000*(k+1))≤a*b := by
    rw [←Nat.mul_assoc,Nat.mul_comm m 1100000]
    apply Nat.le_trans (Nat.mul_le_mul_right (k+1) (show 1100000*m≤k by unfold d at large;omega))
    rw [Nat.mul_add,Nat.mul_one]
    omega
  have comp:=compare sh size
  dsimp only at comp
  have t0 : clock 0=500195 := by decide
  constructor
  · apply Nat.le_trans _ bound
    apply Nat.mul_le_mul_left
    omega
  · apply Nat.le_trans _ bound
    apply Nat.mul_le_mul_left
    omega
end StripMotion.Triangle.Prepared
