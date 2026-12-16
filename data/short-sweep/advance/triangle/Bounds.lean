import Shape

/-!
A large complete rectangle of first visits at each join follows from six
columns of the reference board. These rectangles fill an inner triangle.
The opposite bound uses confinement of each transported move.
-/
namespace StripMotion.Triangle
open StripGeometry
set_option maxHeartbeats 2000000

structure Evidence (s t : State Nat) extends Certificate s t where
  early : ∀ z, s.tape z≠0 → -43≤z.1 ∧ z.1<252 ∧ -248≤z.2 ∧ z.2<232
  west : s.tape (-43,36)≠0
  core : ∀ x y : Int, 232≤x → x≤237 → -239≤y → y≤211 → s.tape (x,y)≠0
  during : ∀ n u, Aligned std n .low s u → Within w (frame n) u (19344+480*n)

def clear (p : Point) (i : Nat) :=
  Check 0 480 (fun j => decide (decode p.u ((i:Int)-48,(j:Int)-248)=0))

theorem earlyPoints (p : Point) (h : Check 0 5 (clear p)=true) :
    ∀ z, (inflate p).tape z≠0 → -43≤z.1 ∧ z.1<252 ∧ -248≤z.2 ∧ z.2<232 := by
  rintro ⟨x,y⟩ hz
  have inside : field.Inside (x,y) := by
    by_cases e : field.Inside (x,y)
    · exact e
    exact False.elim (hz (by simp [inflate,decode,e]))
  simp only [Panel.Inside,field] at inside
  by_cases lo : -43≤x
  · simp only;omega
  have a:=tested h (k:=(x+48).toNat) (by omega) (by omega)
  have b:=tested a (k:=(y+248).toNat) (by omega) (by omega)
  apply False.elim
  apply hz
  simpa only [show ((x+48).toNat:Int)-48=x by omega,
    show ((y+248).toNat:Int)-248=y by omega,inflate,decide_eq_true_eq] using b

def coreColumn (p : Point) (i : Nat) :=
  Check 0 451 (fun j=>decide (decode p.u (i,(j:Int)-239)≠0))

theorem allColumns (p : Point) (h : Check 232 238 (coreColumn p)=true) :
    ∀ x y : Int, 232≤x → x≤237 → -239≤y → y≤211 → (inflate p).tape (x,y)≠0 := by
  intro x y hx ux hy uy
  have a:=tested h (k:=x.toNat) (by omega) (by omega)
  have b:=tested a (k:=(y+239).toNat) (by omega) (by omega)
  simpa only [show (x.toNat:Int)=x by omega,show ((y+239).toNat:Int)-239=y by omega,
    inflate,decide_eq_true_eq] using b

theorem physical (j : Nat) : (run w blankWalk j).head.loc=pathOf literal j := by
  have q:=literal.run_project blankWalk j
  rw [project_blankWalk] at q
  unfold pathOf
  rw [←q]
  rfl

theorem seen (i : Nat) {z : Cell} (h : (run w blankWalk i).tape z ≠ 0) :
    Territory literal i z := by
  obtain ⟨j,hj,eq⟩:= (raw_seen literal.cyclic i z).mp h
  exact ⟨j,by omega,(physical j).symm.trans eq⟩

theorem enlarge {a b : Nat} (h : a≤b) {z : Cell} (q : Territory literal a z) :
    Territory literal b z := by
  obtain ⟨j,hj,e⟩:=q
  exact ⟨j,by omega,e⟩

variable {s t : State Nat}

theorem blockFrame (ev : Evidence s t) {i n : Nat} (h : clock n≤i) (u : i<clock (n+1)) :
    frame n (pathOf literal i) := by
  have pass:=ev.during n _ (entrance ev.toCertificate n).1
  rw [nextTime] at u
  have e:=pass (i-clock n) (by omega)
  rw [←run_add,Nat.add_sub_of_le h,physical] at e
  exact e

theorem rightStrip (ev : Evidence s t) (n : Nat) (x y : Int)
    (l : 232+6*n≤x) (r : x≤237+6*n) (b : -239-6*n≤y) (a : y≤211+6*n) :
    Territory literal (clock n) (x,y) := by
  let z:=x-6*n
  have xx : 232≤z ∧ z≤237 := by unfold z;omega
  have good (j : Int) (low : -239≤j) (high : j≤211) (lands : Lands std n (z,j) (x,y)) :
      Territory literal (clock n) (x,y) := by
    apply seen
    rw [(entrance ev.toCertificate n).1.2.1 _ (Or.inl (by simp only;omega)) _ lands]
    exact ev.core z j xx.1 xx.2 low high
  by_cases lo : y+6*n< -70
  · apply good (y+6*n) (by omega) (by omega)
    apply (Lands.low (c:=std) (n:=n) (z:=(z,y+6*n)) (by simp only [std,Part.has];omega)).change
    · simp only;unfold z;omega
    · simp only;omega
  by_cases hi : -58≤y-6*n
  · apply good (y-6*n) (by omega) (by omega)
    apply (Lands.high (c:=std) (n:=n) (z:=(z,y-6*n)) (by simp only [std,Part.has];omega)).change
    · simp only;unfold z;omega
    · simp only;omega
  let k:=((y+6*n+70)/12).toNat
  have u : k≤n := by unfold k;omega
  have h : -70 ≤ y+6*n-12*k ∧ y+6*n-12*k < -58 := by unfold k;omega
  apply good (y+6*n-12*k) (by omega) (by omega)
  apply (Lands.vert (c:=std) (z:=(z,y+6*n-12*k)) (by simp only [std,Part.has];omega) k u).change
  · simp only;unfold z;omega
  · simp only;omega

theorem innerTriangle (ev : Evidence s t) {n i : Nat} (before : clock n≤i) (x y : Int)
    (lo : 232≤x) (hi : x≤237+6*n) (down : -x-2≤y) (up : y≤x-26) :
    Territory literal i (x,y) := by
  let k:=((x-232)/6).toNat
  have range : 232+6*k≤x ∧ x≤237+6*k ∧ k≤n := by unfold k;omega
  apply enlarge (Nat.le_trans (monotone range.2.2) before)
  exact rightStrip ev k _ _ range.1 range.2.1 (by omega) (by omega)

theorem prior {j i : Nat} (h : j<i) :
    (run w blankWalk i).tape (pathOf literal j) ≠ 0 := by
  unfold w
  exact (raw_seen literal.cyclic i (pathOf literal j)).mpr ⟨j,h,physical j⟩

theorem outerTriangle (ev : Evidence s t) {i n : Nat} (after : i<clock (n+1))
    {z : Cell} (h : Territory literal i z) :
    -43≤z.1 ∧ z.1≤251+6*n ∧ -291≤z.1+z.2 ∧ z.2≤z.1+274 ∧
    (232≤z.1 → -42≤z.1+z.2 ∧ z.2≤z.1-19 ∨ z.1≤251) := by
  obtain ⟨j,hj,rfl⟩:=h
  by_cases e : clock 0≤j
  · obtain ⟨k,a,b⟩:=clock_index e
    have v:=blockFrame ev a b
    have le : k≤n := by
      by_cases h : k≤n
      · exact h
      have := monotone (show n+1≤k by omega)
      omega
    unfold frame at v
    omega
  · have prev : (run w blankWalk (clock 0)).tape (pathOf literal j) ≠ 0 :=
      prior (show j<clock 0 by omega)
    rw [ev.approach] at prev
    have := ev.early _ prev
    omega

/-- Inclusive bounding box, with all four edges attained. -/
structure BoxAt (i : Nat) (l r b u : Int) : Prop where
  all : ∀ z, Territory literal i z → l≤z.1 ∧ z.1≤r ∧ b≤z.2 ∧ z.2≤u
  left : ∃ y, Territory literal i (l,y)
  right : ∃ y, Territory literal i (r,y)
  south : ∃ x, Territory literal i (x,b)
  north : ∃ x, Territory literal i (x,u)

theorem exactBox (ev : Evidence s t) (n : Nat) (large : 4≤n) :
    BoxAt (clock n) (-43) (238+6*n) (-239-6*n) (211+6*n) := by
  constructor
  · rintro _ ⟨j,hj,rfl⟩
    by_cases e : clock 0≤j
    · by_cases eq : j=clock n
      · rw [eq]
        unfold pathOf
        rw [headAt ev.toCertificate]
        simp only [marked];omega
      obtain ⟨k,a,b⟩:=clock_index e
      have v:=blockFrame ev a b
      have le : k<n := by
        by_cases h : k<n
        · exact h
        have:=monotone (show n≤k by omega)
        omega
      unfold frame at v
      omega
    · have prev : (run w blankWalk (clock 0)).tape (pathOf literal j) ≠ 0 :=
        prior (show j<clock 0 by omega)
      rw [ev.approach] at prev
      have := ev.early _ prev
      omega
  · refine ⟨36,enlarge (monotone (Nat.zero_le n)) (seen _ ?_)⟩
    rw [ev.approach];exact ev.west
  · refine ⟨-239-6*n,clock n,Nat.le_refl _,?_⟩
    unfold pathOf
    rw [headAt ev.toCertificate]
    rfl
  · exact ⟨232+6*n,rightStrip ev n _ _ (by omega) (by omega) (by omega) (by omega)⟩
  · exact ⟨232+6*n,rightStrip ev n _ _ (by omega) (by omega) (by omega) (by omega)⟩
end StripMotion.Triangle
