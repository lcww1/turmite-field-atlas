import BandTime
/- The 26 levels give access to a boundary site. Its initial digit is
   still one. Only one heading at that cell lies inside the rectangle. -/
namespace EdgeTime
open West Flow Paint Axis Bands Shield BandTime
variable {p q : Pose} {n : Nat} {a b start : Board} {l : List Pose}

theorem unique (g : legal p) (h : legal q) (shared : same p q)
    (ins : inside p) (ins' : inside q) (edge : frontier p.1 p.2.1) : p=q := by
  rcases p with ⟨x,y,u⟩
  rcases q with ⟨v,w,d⟩
  simp only [same] at shared
  obtain ⟨rfl,rfl⟩ := shared
  simp only [legal] at g h
  have xu : u=0 ∨ u=1 ∨ u=2 ∨ u=3 := by omega
  have xd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  simp only [frontier] at edge
  rcases xu with rfl|rfl|rfl|rfl <;> rcases xd with rfl|rfl|rfl|rfl <;>
    (try rfl) <;> (try omega) <;> simp [inside,box,tile] at ins ins' <;> omega

theorem once (r : Reach a H) (trip : Trip a b H l) (bound : covered a l)
    (valid : legal p) (ins : inside p) (edge : frontier p.1 p.2.1) :
    hits a p.1 p.2.1 l.length ≤ 1 := by
  have go (i : Nat) (h : i≤l.length) : hits a p.1 p.2.1 i ≤ 1 := by
    induction i with
    | zero => simp [hits]
    | succ i ih =>
      rw [hits]
      split
      · rename_i eq
        have now := unique valid (admissible a i) eq ins (bound i h) edge
        have prev (m : Nat) (le : m≤i) : hits a p.1 p.2.1 m=0 := by
          induction m with
          | zero => rfl
          | succ m prior =>
            have ne : ¬(p.1=(orbit a m).1 ∧ p.2.1=(orbit a m).2.1) := by
              intro same0
              have old := unique valid (admissible a m) same0 ins (bound m (by omega)) edge
              have again := noCollision a (show m<i by omega) (old.symm.trans now)
              exact (geometry r trip).2.1 (i-m) (by omega) (by omega) again
            rw [hits,ite_eq_right ne,prior (by omega)]
        rw [prev i (by omega)];decide
      · simpa using ih (by omega)
  exact go _ (by omega)

theorem digitLimit (base : slow start 0) (rim : clear start)
    (hist : History start a n) (valid : legal p) (ins : inside p)
    (edge : frontier p.1 p.2.1) (upper0 : 0≤p.2.1) (early : n<80) :
    1 ≤ val a p ∧ val a p ≤ 1+(n-76) := by
  have init {d : Board} (start0 : clear d) : val d p=1 := by
    have cell : -55 ≤ p.1 ∧ p.1 ≤ 76 ∧ p.2.1 ≤ 75 := by
      rcases p with ⟨x,y,h⟩
      simp only [legal] at valid
      have hd : h=0 ∨ h=1 ∨ h=2 ∨ h=3 := by omega
      rcases hd with rfl|rfl|rfl|rfl <;> simp [inside,box,tile] at ins ⊢ <;> omega
    rw [val,start0 _ _ upper0 edge,ite_eq_left cell]
  induction hist with
  | nil => rw [init rim];decide
  | @next a b l i prev r trip bound ih =>
    by_cases before : i<76
    · have ready := protectedRim (toWaiting base prev (by omega)) rim
      rw [init (sameRim r trip bound (protected76 base prev before) ready)]
      omega
    have last := ih (by omega)
    have le := once r trip bound valid ins edge
    have go {d : Board} {z : Pose} {xs} (path : Trip a d z xs) : Reach d z := by
      induction path with
      | beginTrip => exact r
      | next _ _ parent => exact .step parent
    have e := (geometry r trip).2.2 p.1 p.2.1
    have sm := smallDigits (go trip) p.1 p.2.1
    unfold val at *
    omega

theorem side (valid : legal p) (ins : inside p) (upper0 : 0≤p.2.1)
    (out : ¬inside (F a p)) (other : p.1 ≠ -55) :
    frontier p.1 p.2.1 ∧ ¬left (val a p) := by
  have right : ¬left (val a p) := by
    intro h
    apply out
    unfold inside F
    rw [leftTile _ _ valid h]
    exact ins
  refine ⟨?_,right⟩
  rcases p with ⟨x,y,d⟩
  simp only [legal] at valid
  have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  simp only [F] at out
  rw [keep _ (c:=5) (iff_of_false right (by decide))] at out
  rcases hd with rfl|rfl|rfl|rfl <;>
    simp [nextPose,inside,box,tile,frontier] at ins out upper0 other ⊢ <;> omega

theorem minimum80 (base : slow start 0) (rim : clear start) (hist : History start a n)
    (r : Reach a H) {len : Nat} (trip : Trip a b p l) (h : l.length=len+1)
    (prior : ∀ i ≤ len, inside (orbit a i)) (out : ¬inside p)
    (other : (orbit a len).1 ≠ -55) : 80 ≤ n := by
  obtain ⟨where0,first,_⟩ := geometry r trip
  rw [h] at where0 first
  have gone : ¬inside (orbit a (len+1)) := where0.symm ▸ out
  have high := upper (atHomeSymmetric r) first prior gone len (by omega)
  obtain ⟨edge,right⟩ := side (admissible a len) (prior len (by omega)) high (a:=a) gone other
  by_cases early : n<80
  · obtain ⟨lo,lim⟩ := digitLimit base rim hist (admissible a len) (prior len (by omega)) edge high early
    exact False.elim (right ⟨lo,by omega⟩)
  · omega
#print axioms minimum80
end EdgeTime
