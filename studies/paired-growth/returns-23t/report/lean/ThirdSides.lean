import ThirdMoves
namespace Third
open West Flow Paint Axis PairBounds
variable {w e t u east : Bool} {i j k s f : Nat} {a : Sets}
  {b c : Board} {p q : Pose} {l : List Pose}

def lane (w east : Bool) (p : Pose) :=
  p.1=(if east then 4-(off w:Int) else -(off w:Int)) ∧
  p.2.2=(if east then 3 else 1) ∧ 0≤p.2.1 ∧ p.2.1<3 ∧ legal p
def Beyond (w east : Bool) (p : Pose) :=
  if east then 4-(off w:Int)<p.1 else p.1< -(off w:Int)

structure Side (w e east : Bool) (k : Nat) (b : Board) (l : List Pose) (t : Bool) : Prop where
  early : east=true → k<12
  stop : Ending w e k b t
  back : ∀ q, lane w east q → ∃ i, i<30 ∧ q=decode w i ∧ Ready w e k b i l t

theorem fromFinish (z : fits w a b) (x : finish w e k t a (safe w e f)=true) :
    Ending w e k b t := by
  intro h g
  rw [finish,ite_eq_left (And.intro h g)] at x
  exact launch z x

theorem lanes (ok : lane w east q) :
    if w then q=decode w (if east then 9 else 0) ∨ q=decode w (if east then 29 else 20)
    else q=decode w (if east then 19 else 10) := by
  rcases q with ⟨x,y,h⟩
  cases w <;> cases east <;>
    simp [lane,legal,decode,off] at ok ⊢ <;> omega

theorem fromSide (z : fits w a b) (m : contained w s l)
    (x : side w e east k s t a (safe w e f)=true) : Side w e east k b l t := by
  simp only [side,Bool.and_eq_true] at x
  refine ⟨?_,fromFinish z x.1.2,?_⟩
  · intro h
    have y := x.1.1
    simp [h] at y;omega
  · intro q v
    have h := lanes v
    have y := x.2
    cases w
    · rw [ite_eq_right (by decide : ¬false=true)] at y h
      exact ⟨_,by cases east <;> decide,h,f,a,s,z,m,y⟩
    · rw [ite_eq_left rfl] at h y
      rw [Bool.and_eq_true] at y
      rcases h with h|h
      · exact ⟨_,by cases east <;> decide,h,f,a,s,z,m,y.1⟩
      · exact ⟨_,by cases east <;> decide,h,f,a,s,z,m,y.2⟩

theorem Side.remoteSide (v : Side w e east k b l t) (ex : Outside w p) :
    Side w e east k (update b p) (p::l) t := by
  refine ⟨v.early,endRemote v.stop ex,?_⟩
  intro z hz
  obtain ⟨i,h,y,g⟩ := v.back z hz
  exact ⟨i,h,y,remote g ex⟩

def Landing (w e : Bool) (k : Nat) (b : Board) (l : List Pose) :=
  if shortLand e k then Ready w e k b (if w then 23 else 21) l true
  else Side w e false k b l true

theorem aboveRemote (v : Landing w e k b l) (ex : Outside w p) :
    Landing w e k (update b p) (p::l) := by
  unfold Landing at *
  by_cases h : shortLand e k <;> simp only [h,↓reduceIte] at v ⊢
  · exact remote v ex
  · exact v.remoteSide ex

def enters (p q : Pose) := p.2.1<3 ∧ 3≤q.2.1
structure Rule (e : Bool) (k : Nat) (p q : Pose) (t u : Bool) : Prop where
  first : enters p q → k<12 ∧ t=false ∧ u=true ∧ q.1=(if k<6 then -1 else 1)
  other : ¬enters p q → u=t
  back : 3≤p.2.1 → q.2.1<3 →
    if shortLand e k then q=(-2,2,2) else q.1≤ -4 ∧ q.2.1=2

inductive Stage (w e : Bool) (k : Nat) (b : Board) (p : Pose) (l : List Pose) (t : Bool) : Prop where
  | box (i : Nat) (h : i<30) (pos : p=decode w i) (away : p≠H ∨ l=[])
        (go : Ready w e k b i l t)
  | far (east : Bool) (x : Beyond w east p) (y : 0≤p.2.1) (z : p.2.1<3)
        (go : Side w e east k b l t)
  | above (hi : 3≤p.2.1) (yes : t=true) (go : Landing w e k b l)
  | below (low : p.2.1<0) (go : Ending w e k b t)
  | home (yes : p=H) (past : l≠[]) (go : Ending w e k b t)

theorem Stage.done (v : Stage w e k b H l t) (ne : l≠[]) : Ending w e k b t := by
  cases v with
  | box _ _ _ a => simp [ne] at a
  | far d h => cases w <;> cases d <;> simp [Beyond,off,H] at h
  | above h => simp [H] at h
  | below h => simp [H] at h
  | home _ _ g => exact g

theorem localStep (r : Reach c H) (tr : Trip c b (decode w i) l) (h : i<30)
    (go : Ready w e k b i l t) (word : Rule e k (decode w i) (F b (decode w i)) t u)
    (fresh : decode w i ∉ l) :
    Stage w e k (update b (decode w i)) (F b (decode w i)) (decode w i::l) u := by
  have co := coords w h
  unfold Outside at co
  have ne : F b (decode w i) ≠ H := fun y => by
    have := prior (colours (Earlier.realAt r tr)).1 (val b (decode w i)) (x:=0) y
    omega
  obtain ⟨j,v,f,a,s,z,m,o⟩ := jump r tr go h fresh
  have stay (lo : (F b (decode w i)).2.1<3) : u=t := word.other (by unfold enters;omega)
  by_cases inner : j<30
  · have eq : F b (decode w i)=decode w j := by simpa [expected,inner] using v
    have low := coords w inner
    unfold Outside at low
    rw [stay (by rw [eq];omega)]
    rw [branches,ite_eq_left inner] at o
    exact .box j inner eq (.inl ne) ⟨f,a,s,z,m,o⟩
  by_cases down : j=30
  · subst j
    simp [expected] at v
    rw [stay (by omega)]
    exact .below v (fromFinish (f:=f) z (by simpa [branches] using o))
  by_cases left : j=31
  · subst j
    simp [expected] at v
    rw [stay v.2.2]
    exact .far false v.1 v.2.1 v.2.2 (fromSide (f:=f) z m (by simpa [branches] using o))
  by_cases right : j=32
  · subst j
    simp [expected] at v
    rw [stay v.2.2]
    exact .far true v.1 v.2.1 v.2.2 (fromSide (f:=f) z m (by simpa [branches] using o))
  simp only [expected,ite_eq_right inner,ite_eq_right down,ite_eq_right left,ite_eq_right right,
    decide_eq_true_eq] at v
  obtain ⟨small,no,yes,xx⟩ := word.first (by unfold enters;omega)
  have tag : j=(if k<6 then 33 else 34) := by
    by_cases h : k<6 <;> simp only [h,↓reduceIte] at xx ⊢
    · exact v.2.1 xx
    · exact v.2.2 xx
  rw [branches,ite_eq_right inner,ite_eq_right down,ite_eq_right left,ite_eq_right right,
    ite_eq_left (And.intro small (And.intro no tag))] at o
  refine .above (by omega) yes ?_
  unfold Landing
  by_cases y : shortLand e k <;> simp only [y,↓reduceIte] at o ⊢
  · exact ⟨f,a,s,z,m,o⟩
  · exact fromSide z m o
end Third
