import WestReads
/- A test on one home field. Replace the outside row and column on
   each side of the rectangle by left turns. Search this one orbit
   for its first contact with a gate that would turn outwards. -/
namespace HomeAccess
open West Flow Paint Axis Bands Shield Rim Passage WestGate FirstSegment
open WestAccess WestReads
variable {a b start : Board} {p : Pose} {n k : Nat} {l : List Pose}

def rimSite (x y : Int) := x = -55 ∨ x = 76 ∨ y = -76 ∨ y = 75
instance (x y : Int) : Decidable (rimSite x y) := by unfold rimSite;infer_instance
def shut (a : Board) : Board := fun x y => if rimSite x y then 1 else a x y

theorem localTest (a : Board) (h : legal p) (in0 : inside p) :
    inside (F (shut a) p) ∧ (inside (F a p) → F (shut a) p = F a p) := by
  by_cases turn : left (val a p)
  · have eq : F (shut a) p = F a p := by
      apply keep
      simp only [val,shut]
      split
      · exact iff_of_true (by decide) turn
      · rfl
    refine ⟨?_,fun _ => eq⟩
    rw [eq]
    unfold inside F
    rw [leftTile _ _ h turn]
    exact in0
  · have go : inside (F a p) ↔ ¬rimSite p.1 p.2.1 := by
      unfold F
      rw [keep _ (c:=5) (iff_of_false turn (by decide))]
      rcases p with ⟨x,y,d⟩
      simp only [legal] at h
      have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
      rcases hd with rfl|rfl|rfl|rfl <;>
        simp [inside,box,tile,rimSite,nextPose] at in0 ⊢ <;> omega
    by_cases side : rimSite p.1 p.2.1
    · have t : left (val (shut a) p) := by simp [shut,val,side,left]
      refine ⟨?_,fun inside0 => False.elim (go.mp inside0 side)⟩
      unfold inside F
      rw [leftTile _ _ h t]
      exact in0
    · have eq : F (shut a) p = F a p := by simp [F,val,shut,side]
      exact ⟨eq.symm ▸ go.mpr side,fun _ => eq⟩

theorem enclosed (a : Board) (n : Nat) : inside (orbit (shut a) n) := by
  induction n with
  | zero => simp [inside,box,tile,orbit,H]
  | succ i ih => exact (localTest a (admissible _ _) ih).1

def prefixOK (a : Board) (n : Nat) :=
  (∀ i, 0<i → i≤n → orbit (shut a) i ≠ H) ∧
  ∀ i<n, inside (F a (orbit (shut a) i))

def contact (a : Board) (n : Nat) :=
  prefixOK a n ∧ ¬inside (F a (orbit (shut a) n))

def leaves (a : Board) (n : Nat) :=
  ∃ b p l, Trip a b p l ∧ l.length=n+1 ∧ (∀ i≤n, inside (orbit a i)) ∧ ¬inside p

theorem agreesThrough (pref : prefixOK a n) (i : Nat) (hi : i≤n) :
    orbit (shut a) i = orbit a i := by
  induction i with
  | zero => rfl
  | succ i ih =>
    rw [orbit,orbit,(localTest a (admissible _ _) (enclosed a i)).2 (pref.2 i hi),ih (by omega)]

theorem build (r : Reach a H) (none : ∀ i, 0<i → i<n → orbit a i ≠ H) :
    ∃ b l, Trip a b (orbit a n) l ∧ l.length=n := by
  induction n with
  | zero => exact ⟨a,[],.beginTrip,rfl⟩
  | succ n ih =>
    obtain ⟨b,l,t,len⟩ := ih (fun i lo hi => none i lo (by omega))
    have next : orbit a n ≠ H ∨ l=[] := by
      by_cases h : n=0
      · exact .inr (List.length_eq_zero_iff.mp (len.trans h))
      · exact .inl (none n (by omega) (by omega))
    have u := Trip.next t next
    rw [frozenStep r t next] at u
    exact ⟨_,_,u,by simp [len]⟩

theorem exactTest (r : Reach a H) : contact a n ↔ leaves a n := by
  constructor
  · rintro ⟨pref,bad⟩
    obtain ⟨b,l,t,len⟩ := build (n:=n+1) r (by
      intro i lo hi;rw [← agreesThrough pref i (by omega)]; exact pref.1 i lo (by omega))
    refine ⟨b,_,l,t,len,?_,?_⟩
    · intro i hi; rw [← agreesThrough pref i hi];exact enclosed _ _
    · rw [orbit,← agreesThrough pref n (by omega)]
      exact bad
  · rintro ⟨b,p,l,t,len,past,bad⟩
    obtain ⟨pos,no,_⟩ := geometry r t
    rw [len] at pos no
    have sync (i : Nat) (h : i≤n) : orbit (shut a) i=orbit a i := by
      induction i with
      | zero => rfl
      | succ i ih =>
        rw [orbit,ih (by omega),orbit]
        exact (localTest a (admissible _ _) (past _ (by omega))).2 (past _ h)
    refine ⟨⟨?_,?_⟩,?_⟩
    · intro i lo hi;rw [sync _ hi];exact no i lo (by omega)
    · intro i hi;rw [sync _ (by omega)];exact past (i+1) hi
    · rw [sync _ (by omega)]
      change ¬inside (orbit a (n+1))
      rw [pos];exact bad
#print axioms exactTest

def feeder (a : Board) (k : Nat) (z : Pose) :=
  (z=(-54,2*(k:Int),2) ∧ ¬left (a (-54) (2*(k:Int)))) ∨
  (z=(-54,2*(k:Int),0) ∧ left (a (-54) (2*(k:Int))))

theorem feedStep (h : legal p) : F a p = west k ↔ feeder a k p := by
  rcases p with ⟨x,y,d⟩
  simp only [legal] at h
  have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  rcases hd with rfl|rfl|rfl|rfl <;> by_cases side : 1 ≤ a x y ∧ a x y ≤ 4 <;>
    simp [F,west,feeder,val,nextPose,side,left] <;>
    (by_cases hx : x = -54 <;> by_cases hy : y=2*(k:Int) <;> simp_all <;> omega)

theorem westOut (lim : k<38) :
    ¬inside (F a (west k)) ↔ ¬left (a (-55) (2*(k:Int))) := by
  by_cases side : 1 ≤ a (-55) (2*(k:Int)) ∧ a (-55) (2*(k:Int)) ≤ 4 <;>
    simp [west,F,val,nextPose,inside,box,tile,side,left] <;> omega

def linkedGate (a : Board) (k n : Nat) :=
  prefixOK a n ∧ feeder a k (orbit (shut a) n) ∧ ¬left (a (-55) (2*(k:Int)))

theorem link (lim : k<38) : linkedGate a k n ↔
    contact a (n+1) ∧ orbit (shut a) (n+1) = west k := by
  constructor
  · rintro ⟨ok,z,t⟩
    have dest := (feedStep (admissible _ _)).mpr z
    have ins : inside (F a (orbit (shut a) n)) := by
      rw [dest];simp [west,inside,box,tile];omega
    have succ : orbit (shut a) (n+1)=west k :=
      ((localTest a (admissible _ _) (enclosed a n)).2 ins).trans dest
    refine ⟨⟨⟨?_,?_⟩,?_⟩,succ⟩
    · intro i lo hi
      by_cases eq : i=n+1
      · rw [eq,succ];simp [west,H]
      · exact ok.1 _ lo (by omega)
    · intro i lt
      by_cases eq : i=n
      · exact eq.symm ▸ ins
      · exact ok.2 i (by omega)
    · rw [succ];exact (westOut lim).mpr t
  · rintro ⟨⟨pref,t⟩,eq⟩
    rw [eq] at t
    refine ⟨⟨fun i l h => pref.1 i l (by omega),fun i h => pref.2 i (by omega)⟩,
      (feedStep (admissible _ _)).mp ?_,(westOut lim).mp t⟩
    rw [← (localTest a (admissible _ _) (enclosed a n)).2 (pref.2 _ (by omega))]
    exact eq

theorem fromHome (lim : k<38) (site : linkedGate a k n)
    (pair0 : paired start) (clear0 : clear start) (blank0 : untouched start)
    (w : Waiting start a) (bar : barred a) (r : Reach a H) :
    ∃ b p l, Trip a b p l ∧ l.length=n+2 ∧ ¬inside p ∧ flag a k ∧
      ((∀ m, k<m → m<38 → ¬flag a m) →
        success (b,p) (150-4*k) ∧ exactReads (b,p) (150-4*k)) := by
  obtain ⟨hit,gate⟩ := (link lim).mp site
  obtain ⟨b,p,l,t,len,prior,out⟩ := (exactTest r).mp hit
  obtain ⟨m,_,eq,active,go⟩ := certificate pair0 clear0 blank0 w bar r t len prior out
  have same0 := (agreesThrough hit.1 (n+1) (by omega)).symm.trans gate
  rw [eq] at same0
  have e : m=k := by simp [west] at same0;omega
  subst m
  exact ⟨b,p,l,t,len,out,active,go⟩
#print axioms link
#print axioms fromHome
end HomeAccess
