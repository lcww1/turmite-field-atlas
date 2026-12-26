import Wait27
import Budget27
/- Liam Welsh, 25 December 2026. Separation and the later digit split
   are different events. The two old directed arcs have to be broken.
   No global finiteness or return-time assumption is made. -/
namespace Separation28
open West Flow Paint Axis SplitClock Survival
variable {a b : Board} {p q z : Pose} {l xs ys : List Pose} {g : Pair}

def Shared (a : Board) (g : Pair) :=
  Reaches (F a) (P g) (Q g) ∧ Reaches (F a) (Q g) (P g)

def Separate (b : Board) (g : Pair) :=
  ¬Reaches (F b) (P g) (Q g) ∧ ¬Reaches (F b) (Q g) (P g)

def Changed (a b : Board) (u : Pose) := F b u ≠ F a u

theorem along (r : Reach a H) (tr : Trip a b H l)
    (path : Path (F a) p xs q) (seen : p∈l) : q∈l := by
  have start := PairBounds.began tr (List.ne_nil_of_mem seen)
  induction path with
  | nil => exact seen
  | step _ ih =>
    apply ih
    rcases PairBounds.successor r tr seen with eq|yes
    · exact eq.symm ▸ start
    · exact yes

/-- Even an arbitrarily complicated change during a shared trip
    cannot on that trip give one upward passage without the other. -/
theorem matched (r : Reach a H) (tr : Trip a b H l) (linked : Shared a g) :
    P g∈l ↔ Q g∈l := by
  obtain ⟨⟨_,xy⟩,⟨_,yx⟩⟩ := linked
  exact ⟨along r tr xy, along r tr yx⟩

theorem stillEqual (r : Reach a H) (tr : Trip a b H l) (e : Equal g a)
    (linked : Shared a g) : Equal g b :=
  (equal_iff r tr e).mpr (matched r tr linked)

theorem broken (path : Path (F a) p xs q) (no : ¬Reaches (F b) p q) :
    ∃ u∈xs, Changed a b u := by
  apply Classical.byContradiction
  intro none
  apply no
  refine ⟨xs,Survival.keep path ?_⟩
  intro u mem
  exact Classical.byContradiction fun h => none ⟨u,mem,h⟩

theorem subpath (path : Path (F a) p xs q) (mem : z∈xs) :
    Reaches (F a) p z ∧ Reaches (F a) z q := by
  induction path with
  | nil => simp at mem
  | @step v w l later ih =>
    rcases List.mem_cons.mp mem with eq|rest
    · subst z
      exact ⟨⟨_,.nil v⟩,⟨_,.step later⟩⟩
    · obtain ⟨⟨_,first⟩,second⟩ := ih rest
      exact ⟨⟨_,.step first⟩,second⟩

theorem legalOn (path : Path (F a) p xs q) (mem : z∈xs) (ok : legal p) :
    legal z := by
  induction path with
  | nil => simp at mem
  | step _ ih =>
    rcases List.mem_cons.mp mem with eq|rest
    · exact eq.symm ▸ ok
    · exact ih rest (Paint.valid _ _ ok)

theorem departure (tr : Trip a b p l) (diff : Changed a b z) :
    ∃ u∈l, same z u := by
  induction tr with
  | beginTrip => exact False.elim (diff rfl)
  | @next b v l prior ok ih =>
    by_cases h : same z v
    · exact ⟨v,.head _,h⟩
    · have neq : Changed a b z := by
        intro e
        apply diff
        unfold F at *
        rw [away b h]
        exact e
      obtain ⟨u,inside,eq⟩ := ih neq
      exact ⟨u,List.mem_cons_of_mem _ inside,eq⟩

theorem twoArcs (xy : Path (F a) (P g) xs (Q g))
    (yx : Path (F a) (Q g) ys (P g)) (off : Separate b g) :
    (∃ u∈xs, Changed a b u) ∧ (∃ v∈ys, Changed a b v) :=
  ⟨broken xy off.1,broken yx off.2⟩

/-- A silent separation requires two different physical sites, one
    on each old arc. If both arcs share their only change, the trip
    necessarily uses both passages. Paths are cut at their first endpoints. -/
theorem twoSites (r : Reach a H) (tr : Trip a b H l)
    (xy : Path (F a) (P g) xs (Q g)) (yx : Path (F a) (Q g) ys (P g))
    (disjoint : ∀ u∈xs, u∉ys) (off : Separate b g) (silent : P g∉l) :
    ∃ u∈xs, ∃ v∈ys, Changed a b u ∧ Changed a b v ∧ ¬same u v := by
  obtain ⟨⟨u,hu,cu⟩,⟨v,hv,cv⟩⟩ := twoArcs xy yx off
  refine ⟨u,hu,v,hv,cu,cv,?_⟩
  intro eq
  obtain ⟨ok,_,_,q,_,_,_,_,_,pu,_⟩ := SplitClock.geometry g a
  have p : legal (P g) := pu ▸ Paint.valid _ _ ok
  obtain ⟨w,hw,cell⟩ := departure tr cu
  obtain ⟨_,labels⟩ := atHome r
  have valid := ((track labels tr).earlier w hw).1
  obtain ⟨_,⟨_,up⟩⟩ := subpath xy hu
  obtain ⟨_,⟨_,vp⟩⟩ := subpath yx hv
  have uw : u≠w := by
    intro e
    have qq := along r tr up (e.symm ▸ hw)
    exact silent (along r tr yx qq)
  have uv : u≠v := by
    intro e
    exact disjoint u hu (e.symm ▸ hv)
  have vw := Paint.triple (legalOn xy hu p) (legalOn yx hv q) valid eq cell uv uw
  exact silent (along r tr vp (vw.symm ▸ hw))

def Ready (a : Board) (p : Pose) := val a p=0 ∨ val a p=4

/-- A switched cell outside the physical route's heading set can receive
    exactly one departure, on its other legal heading. -/
theorem exposed (r : Reach a H) (tr : Trip a b H l)
    (leg : legal p) (miss : p∉l) (changed : Changed a b p) :
    Ready a p ∧ ∃ w∈l, same p w ∧ w≠p ∧ val b p=(val a p+1)%10 := by
  obtain ⟨w,hw,cell⟩ := departure tr changed
  obtain ⟨_,labels⟩ := atHome r
  have good := ((track labels tr).earlier w hw).1
  have ne : p≠w := by rintro rfl;exact miss hw
  have num := PairBounds.counting r tr leg good cell ne
  rw [PairBounds.visits,ite_eq_right miss,ite_eq_left hw] at num
  simp only [Nat.zero_add] at num
  refine ⟨?_,w,hw,cell,ne.symm,num⟩
  have flip : ¬(left (val b p) ↔ left (val a p)) :=
    fun h => changed (Paint.keep _ h)
  have ten : val a p < 10 := smallDigits r _ _
  unfold Ready
  unfold left at flip
  omega

/-- Before advancing the trip we can rule out silent separation if
    either arc lacks a ready digit or only a common site qualifies. -/
theorem readyBoth (r : Reach a H) (tr : Trip a b H l)
    (xy : Path (F a) (P g) xs (Q g)) (yx : Path (F a) (Q g) ys (P g))
    (disjoint : ∀ u∈xs, u∉ys) (off : Separate b g) (silent : P g∉l) :
    ∃ u∈xs, ∃ v∈ys, Ready a u ∧ Ready a v ∧ ¬same u v ∧
      val b u=(val a u+1)%10 ∧ val b v=(val a v+1)%10 := by
  obtain ⟨u,hu,v,hv,cu,cv,uv⟩ := twoSites r tr xy yx disjoint off silent
  obtain ⟨ok,_,_,q,_,_,_,_,_,pu,_⟩ := SplitClock.geometry g a
  have p : legal (P g) := pu ▸ Paint.valid _ _ ok
  obtain ⟨_,⟨_,up⟩⟩ := subpath xy hu
  obtain ⟨_,⟨_,vp⟩⟩ := subpath yx hv
  have us : u∉l := fun h => silent (along r tr yx (along r tr up h))
  have vs : v∉l := fun h => silent (along r tr vp h)
  obtain ⟨du,_,_,_,_,au⟩ := exposed r tr (legalOn xy hu p) us cu
  obtain ⟨dv,_,_,_,_,av⟩ := exposed r tr (legalOn yx hv q) vs cv
  exact ⟨u,hu,v,hv,du,dv,uv,au,av⟩

theorem colourAlong {i : Label} (v : linked a i i)
    (path : Path (F a) p xs q) (ok : legal p) : i p = i q := by
  induction path with
  | nil => rfl
  | step _ ih => exact (v.1 _ ok).trans (ih (Paint.valid _ _ ok))

/-- Both kinds of separation restart the clock. A matched trip toggles
    both tracked labels and home. A silent one touches an even cell on
    the old arc on its other heading, so the circuit started opposite
    home and finishes level with it. -/
theorem restart (r : Reach a H) (tr : Trip a b H l) (ne : l ≠ [])
    (old : Shared a g) (off : Separate b g) :
    ∃ j : Label, linked b j j ∧ j (P g) = j H ∧ j (Q g) = j H := by
  obtain ⟨i,h⟩ := atHome r
  obtain ⟨j,v,home,change⟩ := ReturnSpacing.labelsAtEnd r h tr ne
  obtain ⟨ok,_,_,q,_,_,_,_,_,pu,_⟩ := SplitClock.geometry g a
  have p : legal (P g) := pu ▸ Paint.valid _ _ ok
  have eq := matched r tr old
  obtain ⟨⟨xs,xy⟩,⟨ys,yx⟩⟩ := old
  have col := colourAlong h xy p
  refine ⟨j,v,?_⟩
  rw [home,change (P g),change (Q g)]
  by_cases onP : P g∈l
  · simp [onP,eq.mp onP, (track h tr).earlier _ onP |>.2,
        (track h tr).earlier _ (eq.mp onP) |>.2]
  have onQ := mt eq.mpr onP
  obtain ⟨u,hu,cu⟩ := broken xy off.1
  obtain ⟨⟨_,pre⟩,⟨_,post⟩⟩ := subpath xy hu
  have law := legalOn xy hu p
  have miss : u∉l := fun t => onQ (along r tr post t)
  obtain ⟨even,w,hw,cell,diff,_⟩ := exposed r tr law miss cu
  obtain ⟨valid,atH⟩ := (track h tr).earlier _ hw
  have other : i (P g) ≠ i H := by
    rw [colourAlong h pre p, ←atH]
    intro e
    have odd := (h.2.1 _ _ law valid cell diff.symm).mp e
    rcases even with d|d <;> omega
  rw [ite_eq_right onP,ite_eq_right onQ,←col]
  cases x : i (P g) <;> cases y : i H <;> simp [x,y] at other ⊢

theorem postGap {c d : Board} {n m : Nat} {ys : List Pose}
    (r : Reach a H) (tr : Trip a b H l) (ne : l ≠ []) (e : Equal g a)
    (old : Shared a g) (off : Separate b g) (run : Waiting g b n m c)
    (last : Trip c d H ys) (split : ¬Equal g d) :
    n%2=0 ∧ (n+m+1)%2=(m+1)%2 := by
  obtain ⟨_,v,init,_⟩ := restart r tr ne old off
  exact firstSplit (Earlier.realAt r tr) v (stillEqual r tr e old) init run last split

#print axioms restart
#print axioms postGap
#print axioms readyBoth
#print axioms stillEqual
#print axioms twoArcs
#print axioms twoSites
end Separation28
