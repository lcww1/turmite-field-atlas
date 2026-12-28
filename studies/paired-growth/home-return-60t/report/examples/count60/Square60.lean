import Survival55

/- Four-move home transfers, Liam Welsh (lcww1).
   The physical board is updated at each departure. The forecast uses only the
   old field. A list stores departure poses and excludes its terminal pose. -/
namespace Square60
open West Flow Paint Survival

def site (q : Pose) : Int × Int := (q.1,q.2.1)
def opp (q : Pose) : Pose := (q.1,q.2.1,(q.2.2+2)%4)
def write (b : Board) (L : List Pose) : Board := L.foldl update b
def active (b : Board) (U : List Pose) (z : Pose) : Prop :=
  site z ∈ U.map site ∧ (val b z = 0 ∨ val b z = 4)
instance (b : Board) (U : List Pose) (z : Pose) : Decidable (active b U z) := by
  unfold active; infer_instance

def route (b : Board) (U : List Pose) (z : Pose) :=
  if active b U z then F b (opp z) else F b z

variable {a b : Board} {p q z : Pose} {U L xs : List Pose}

private theorem beginAtHome {past : List Pose} (tr : Trip a b p past) :
    past = [] ∨ H ∈ past := by
  induction tr with
  | beginTrip => exact .inl rfl
  | next prev _ ih =>
    right
    rcases ih with e|e
    · subst_vars; cases prev; exact List.mem_cons_self ..
    · exact List.mem_cons_of_mem _ e

/-- A simple frozen path to home is followed by the writing ant, starting
   at any stage of the current trip if its departures are still fresh. -/
private theorem actual {past : List Pose} (r : Reach a H) (tr : Trip a b p past)
    (cur : Reach b p) (path : Path (F a) p L q)
    (nd : L.Nodup) (fresh : ∀ x ∈ L, x ∉ past) :
    ((play b p L.length).1.map Prod.fst = L ∧ (play b p L.length).2 = q) ∧
    Reach (write b L) q := by
  induction path generalizing past b with
  | nil => exact ⟨⟨rfl,rfl⟩,cur⟩
  | @step v w ys rest ih =>
    have ok : v ≠ H ∨ past = [] := by
      rcases beginAtHome tr with e|e
      · exact .inr e
      · exact .inl (fun u => fresh v (by simp) (u.symm ▸ e))
    have eq := frozenStep r tr ok
    have nxt := Trip.next tr ok
    have rr := Reach.step cur
    rw [eq] at nxt rr
    obtain ⟨out,inside⟩ := List.nodup_cons.mp nd
    have dis : ∀ x ∈ ys, x ∉ v::past := by
      intro x m
      simp only [List.mem_cons,not_or]
      exact ⟨fun e => out (e ▸ m), fresh x (List.mem_cons_of_mem _ m)⟩
    obtain ⟨⟨poses,term⟩,fin⟩ := ih nxt rr inside dis
    refine ⟨?_,fin⟩
    change ((play b v (ys.length+1)).1.map Prod.fst = v::ys ∧ _)
    simp only [List.length_cons, play, List.map_cons]
    change (v :: (play (update b v) (F b v) ys.length).1.map Prod.fst = v::ys ∧
            (play (update b v) (F b v) ys.length).2 = w)
    rw [eq,poses,term]; exact ⟨rfl,rfl⟩

theorem literal (r : Reach a H) (path : Path (F a) H L H) (nd : L.Nodup) :
    ((play a H L.length).1.map Prod.fst = L ∧ (play a H L.length).2 = H) ∧
    Reach (write a L) H :=
  actual r Trip.beginTrip r path nd (by simp)

theorem written (b : Board) (u : (U.map site).Nodup) (z : Pose) :
    val (write b U) z =
      if site z ∈ U.map site then (val b z+1)%10 else val b z := by
  induction U generalizing b with
  | nil => simp [write]
  | cons v vs ih =>
    simp only [List.map_cons,List.nodup_cons] at u
    change val (write (update b v) vs) z = _
    rw [ih _ u.2]
    by_cases h : same z v
    · have e : site z = site v := Prod.ext h.1 h.2
      simp only [e,u.1,List.map_cons,List.mem_cons,ite_false,eq_self, true_or,ite_true]
      rw [atCell h,change,atCell (b:=b) h]
    · have ne : site z ≠ site v := by simpa only [Ne,same,site,Prod.mk.injEq] using h
      simp only [List.map_cons,List.mem_cons,ne,false_or,away b h]

private theorem oppFacts (ok : legal z) : legal (opp z) ∧ z ≠ opp z ∧ opp (opp z) = z := by
  rcases z with ⟨x,y,h⟩
  simp [opp,legal] at *
  omega

/-- Each 0 or 4 exchanges the exits of the two legal headings. Other
   visited cells keep both exits. No simulated future colour is an input. -/
theorem rewire (r : Reach a H) (u : (U.map site).Nodup) (ok : legal z) :
    F (write a U) z = route a U z := by
  obtain ⟨i,h⟩ := atHome r
  have small := h.2.2 z
  obtain ⟨ol,ne,_⟩ := oppFacts ok
  have e : same z (opp z) := ⟨rfl,rfl⟩
  unfold route F
  rw [written _ u]
  by_cases visit : site z ∈ U.map site
  · rw [ite_eq_left visit]
    by_cases hot : val a z = 0 ∨ val a z = 4
    · rw [ite_eq_left (show active a U z from ⟨visit,hot⟩),←atCell (b:=a) e]
      exact Paint.swap ok ol e ne (by unfold left; omega)
    · rw [ite_eq_right (show ¬ active a U z from fun h => hot h.2)]
      exact Paint.keep _ (by unfold left; omega)
  · rw [ite_eq_right visit,ite_eq_right (show ¬active a U z from fun h => visit h.1)]

theorem transfer (r : Reach a H) (u : (U.map site).Nodup)
    (ok : legal p) (path : Path (route a U) p L q) :
    Path (F (write a U)) p L q := by
  induction path with
  | nil => exact .nil _
  | @step v w ys rest ih =>
    apply Path.step
    have next := valid (write a U) v ok
    rw [rewire r u ok] at next ⊢
    exact ih next

/-- An input square is specified entirely on the starting field. -/
structure Square (a : Board) (U : List Pose) : Prop where
  four : U.length = 4
  square : Path (F a) H U H
  unique : (U.map site).Nodup

private theorem member {f : Pose → Pose} (path : Path f p L q) (m : z ∈ L) :
    Reaches f p z := by
  induction path with
  | nil => simp at m
  | @step v w ys _ ih =>
    rcases List.mem_cons.mp m with e|e
    · subst z; exact ⟨[], .nil _⟩
    · obtain ⟨A,a⟩ := ih e
      exact ⟨v::A,.step a⟩

/-- Both physical traces start at home and stop on their first return.
   The board used on the second trace is the four real writes from the first. -/
structure Delivery (a : Board) (U L : List Pose) : Prop where
  opening : (play a H 4).1.map Prod.fst = U ∧ (play a H 4).2 = H
  between : Reach (write a U) H
  closing : Path (F (write a U)) H L H
  physical : (play (write a U) H L.length).1.map Prod.fst = L ∧
      (play (write a U) H L.length).2 = H
  first : H ∉ U.tail ∧ H ∉ L.tail
  reaches : ∀ z, Reaches (F (write a U)) H z ↔ z ∈ L
  reads : ∀ z, z ∈ (play (write a U) H L.length).1.map Prod.fst ↔ z ∈ L

private theorem firstReturn {f : Pose → Pose} (path : Path f H L H) (d : L.Nodup) :
    H ∉ L.tail := by
  cases path with
  | nil => simp
  | step => exact (List.nodup_cons.mp d).1

/-- This also handles the case that all four sites change turn. The
   candidate loop must be a simple return on the old-board exit map. -/
theorem delivery (r : Reach a H) (sq : Square a U)
    (path : Path (route a U) H L H) (ne : L ≠ []) (nd : L.Nodup) :
    Delivery a U L := by
  have aux : ∀ W : List Pose, (W.map site).Nodup → W.Nodup := by
    intro W
    induction W with
    | nil => simp
    | cons v vs ih =>
      intro h
      obtain ⟨n,d⟩ := List.nodup_cons.mp h
      exact List.nodup_cons.mpr ⟨fun m => n (List.mem_map.mpr ⟨v,m,rfl⟩),ih d⟩
  have unique := aux U sq.unique
  obtain ⟨a1,h⟩ := literal r sq.square unique
  rw [sq.four] at a1
  have cl := transfer r sq.unique (by simp [legal,H]) path
  have a2 := (literal h cl nd).1
  refine ⟨a1,h,cl,a2,⟨firstReturn sq.square unique,firstReturn path nd⟩,?_,?_⟩
  · intro z
    exact ⟨fun yes => Classical.byContradiction (fun no => misses cl ne no yes),member cl⟩
  · intro z;rw [a2.1]

/-- Blocks exclude their terminal port. The old exits on the block
   are untouched. Empty blocks, including the one before H, are allowed. -/
structure Block (a : Board) (U : List Pose) (p : Pose) (L : List Pose) (q : Pose) : Prop where
  old : Path (F a) p L q
  clear : ∀ z ∈ L, ¬ active a U z

theorem Block.realise (k : Block a U p L q) : Path (route a U) p L q :=
  Survival.keep k.old (fun z hz => by simp [route,k.clear z hz])

/-- The inserted segment includes the final opposite pose, and omits
   its starting port. At the end we rejoin the square just after q. -/
theorem splice (s : active a U p) (t : active a U q) (ok : legal q)
    (segment : Block a U (F a (opp p)) xs (opp q)) :
    Path (route a U) p (p :: (xs ++ [opp q])) (F a q) := by
  apply Path.step
  rw [show route a U p = F a (opp p) by simp [route,s]]
  apply Survival.concat segment.realise
  apply Path.step
  have act : active a U (opp q) := t
  rw [show route a U (opp q) = F a q by simp [route,act,(oppFacts ok).2.2]]
  exact .nil _

variable {A B T X Y : List Pose} {i j : Pose}

def branch (i j : Pose) (X : List Pose) := i :: (X ++ [opp j])

/-- One old circuit contains both opposite poses. Only the first segment
   survives on the next home trip. No condition on the length of X. -/
theorem oneCircuit (r : Reach a H) (sq : Square a U)
    (si : active a U i) (sj : active a U j) (lj : legal j)
    (initial : Block a U H A i)
    (first : Block a U (F a (opp i)) X (opp j))
    (final : Block a U (F a j) T H)
    (nd : (A ++ branch i j X ++ T).Nodup) :
    Delivery a U (A ++ branch i j X ++ T) := by
  apply delivery r sq _ (by simp [branch]) nd
  exact Survival.concat (Survival.concat initial.realise (splice si sj lj first)) final.realise

/-- Different old circuits return to their own opposite poses. Both
   loops occur in full in order, with the intervening square path B. -/
theorem twoCircuits (r : Reach a H) (sq : Square a U)
    (si : active a U i) (sj : active a U j) (li : legal i) (lj : legal j)
    (initial : Block a U H A i)
    (first : Block a U (F a (opp i)) X (opp i))
    (middle : Block a U (F a i) B j)
    (second : Block a U (F a (opp j)) Y (opp j))
    (final : Block a U (F a j) T H)
    (nd : (A ++ branch i i X ++ B ++ branch j j Y ++ T).Nodup) :
    Delivery a U (A ++ branch i i X ++ B ++ branch j j Y ++ T) := by
  apply delivery r sq _ (by simp [branch]) nd
  have p1 := Survival.concat initial.realise (splice si si li first)
  have p2 := Survival.concat p1 middle.realise
  exact Survival.concat (Survival.concat p2 (splice sj sj lj second)) final.realise


private theorem arrives {f : Pose → Pose} (path : Path f p L q) (m : z ∈ L ∨ z = q) :
    z = p ∨ ∃ u ∈ L, f u = z := by
  induction path with
  | nil => simpa using m
  | @step v w ys rest ih =>
    simp only [List.mem_cons] at m
    by_cases e : z = v
    · exact .inl e
    right
    rcases ih (by simpa [e] using m) with h|⟨u,hu,r⟩
    · exact ⟨v,by simp,h.symm⟩
    · exact ⟨u,List.mem_cons_of_mem _ hu,r⟩

private theorem hasPrev {f : Pose → Pose} (path : Path f p L p) (m : z ∈ L) :
    ∃ u ∈ L, f u = z := by
  cases path with
  | nil => simp at m
  | step rest =>
    rcases arrives rest (z:=z) (by simpa [or_comm] using m) with e|⟨u,hu,r⟩
    · exact ⟨_,List.mem_cons_self ..,e.symm⟩
    · exact ⟨u,List.mem_cons_of_mem _ hu,r⟩

private theorem legalOn (path : Path (F b) p L q) (ok : legal p) :
    ∀ z ∈ L, legal z := by
  induction path with
  | nil => simp
  | step rest ih => exact List.forall_mem_cons.mpr ⟨ok,ih (valid b _ ok)⟩

/-- No finiteness assumption on the ambient grid. A legal closed circuit
   has no entrance from outside because a legal pose has a unique predecessor. -/
theorem cannotEnter (cycle : Path (F b) p L p) (ok : legal p) (no : H ∉ L)
    (m : z ∈ L) : ¬Reaches (F b) H z := by
  rintro ⟨ws,r⟩
  have back : ∀ {v y : Pose} {us : List Pose}, Path (F b) v us y →
      legal v → y ∈ L → v ∈ L := by
    intro v y us k
    induction k with
    | nil => simp
    | @step t _ _ _ ih =>
      intro lv my
      obtain ⟨w,hw,e⟩ := hasPrev cycle (ih (valid b t lv) my)
      exact (inject b (legalOn cycle ok w hw) lv e) ▸ hw
  exact no (back r (by simp [legal,H]) m)

private theorem restrictBlock {V W : List Pose} (k : Block a (V ++ W) p L q) :
    Block a V p L q := by
  refine ⟨k.old,?_⟩
  intro x hx act
  apply k.clear x hx
  exact ⟨by rw [List.map_append]; exact List.mem_append_left _ act.1,act.2⟩

/-- If both opposite poses lie on one old circuit, a marker on the second
   segment joins after i and is lost when j changes. It is not on the next
   physical trip. V consists of the departures strictly before j. -/
theorem lostSegment (r : Reach a H) (sq : Square a U)
    (shape : U = (A ++ (i :: B)) ++ (j :: T))
    (si : active a U i) (sj : active a U j) (li : legal i) (lj : legal j)
    (initial : Block a U H A i)
    (first : Block a U (F a (opp i)) X (opp j))
    (middle : Block a U (F a i) B j)
    (second : Block a U (F a (opp j)) Y (opp i))
    (final : Block a U (F a j) T H)
    (nd : (A ++ branch i j X ++ T).Nodup)
    (awayHome : H ∉ branch j i Y ++ B)
    (m : z ∈ Y ++ [opp i]) :
    Reaches (F (write a (A ++ (i :: B)))) H z ∧
    (∀ V, List.Sublist ((A ++ (i :: B)) ++ [j]) V → List.Sublist V U →
      ¬Reaches (F (write a V)) H z) ∧
    ¬Reaches (F (write a U)) H z ∧
    z ∉ (play (write a U) H (A ++ branch i j X ++ T).length).1.map Prod.fst := by
  have result := oneCircuit r sq si sj lj initial first final nd
  have other := Survival.concat (splice sj si li second) middle.realise
  have removed := transfer r sq.unique lj other
  have zz : z ∈ branch j i Y ++ B :=
    List.mem_append_left B (List.mem_cons_of_mem _ m)
  have no := cannotEnter removed lj awayHome zz
  have untilHome : ∀ V, List.Sublist ((A ++ (i :: B)) ++ [j]) V → List.Sublist V U →
      ¬Reaches (F (write a V)) H z := by
    intro V has both
    have u := sq.unique.sublist (both.map site)
    have stay : ∀ x, active a V x → active a U x :=
      fun x h => ⟨(both.map site).subset h.1,h.2⟩
    have av : active a V i := ⟨List.mem_map.mpr ⟨i,has.subset (by simp),rfl⟩,si.2⟩
    have bv : active a V j := ⟨List.mem_map.mpr ⟨j,has.subset (by simp),rfl⟩,sj.2⟩
    have arc : Block a V (F a (opp j)) Y (opp i) :=
      ⟨second.old,fun x m h => second.clear x m (stay _ h)⟩
    have mid : Block a V (F a i) B j :=
      ⟨middle.old,fun x m h => middle.clear x m (stay _ h)⟩
    have det := Survival.concat (splice bv av li arc) mid.realise
    exact cannotEnter (transfer r u lj det) lj awayHome zz
  refine ⟨?_,untilHome,no,fun h => no ((result.reaches z).mpr ((result.reads z).mp h))⟩
  subst U
  let V := A ++ (i :: B)
  have d := sq.unique
  rw [List.map_append] at d
  have uni := List.nodup_append.mp d
  have ai : active a V i := ⟨List.mem_map.mpr ⟨i,by simp [V],rfl⟩,si.2⟩
  have nj : ¬ active a V (opp j) := by
    intro h
    exact uni.2.2 _ h.1 (site j) (by simp) rfl
  have head := (restrictBlock initial).realise
  have old1 := (restrictBlock first).realise
  have old2 := (restrictBlock second).realise
  have pass : Path (route a V) (opp j) (opp j :: Y) (opp i) := by
    apply Path.step
    rw [show route a V (opp j) = F a (opp j) by simp [route,nj]]
    exact old2
  have in1 : Path (route a V) i (i :: X) (opp j) := by
    apply Path.step
    rw [show route a V i = F a (opp i) by simp [route,ai]]
    exact old1
  have via := transfer r uni.1 (by simp [legal,H])
    (Survival.concat (Survival.concat head in1) pass)
  rcases List.mem_append.mp m with e|e
  · exact member via (List.mem_append_right _ (List.mem_cons_of_mem _ e))
  · have h : z = opp i := by simpa using e
    subst z; exact ⟨_,via⟩

#print axioms lostSegment

/-- The geometry of a unit square from four consistent old turns.
   Both orientations are included. -/
def east : List Pose := [H,(1,0,1),(1,-1,2),(0,-1,3)]
def west : List Pose := [H,(-1,0,3),(-1,-1,2),(0,-1,1)]

theorem clockwise (h₀ : ¬left (a 0 0)) (h₁ : ¬left (a 1 0))
    (h₂ : ¬left (a 1 (-1))) (h₃ : ¬left (a 0 (-1))) : Square a east := by
  refine ⟨rfl,?_,by decide⟩
  unfold left at *
  unfold east
  apply Path.step
  simp [H,F,val,nextPose,h₀]
  apply Path.step
  simp [F,val,nextPose,h₁]
  apply Path.step
  simp [F,val,nextPose,h₂]
  apply Path.step
  simp [F,val,nextPose,h₃]
  exact .nil _

theorem anticlockwise (h₀ : left (a 0 0)) (h₁ : left (a (-1) 0))
    (h₂ : left (a (-1) (-1))) (h₃ : left (a 0 (-1))) : Square a west := by
  refine ⟨rfl,?_,by decide⟩
  unfold left at *
  unfold west
  apply Path.step
  simp [H,F,val,nextPose,h₀]
  apply Path.step
  simp [F,val,nextPose,h₁]
  apply Path.step
  simp [F,val,nextPose,h₂]
  apply Path.step
  simp [F,val,nextPose,h₃]
  exact .nil _

/-- Explicit success test for either of the two distinct old circuits. -/
theorem bothRead (r : Reach a H) (sq : Square a U)
    (si : active a U i) (sj : active a U j) (li : legal i) (lj : legal j)
    (initial : Block a U H A i)
    (first : Block a U (F a (opp i)) X (opp i))
    (middle : Block a U (F a i) B j)
    (second : Block a U (F a (opp j)) Y (opp j))
    (final : Block a U (F a j) T H)
    (nd : (A ++ branch i i X ++ B ++ branch j j Y ++ T).Nodup)
    (m : z ∈ X ++ [opp i] ∨ z ∈ Y ++ [opp j]) :
    z ∈ (play (write a U) H (A ++ branch i i X ++ B ++ branch j j Y ++ T).length).1.map Prod.fst := by
  have t := twoCircuits r sq si sj li lj initial first middle second final nd
  apply (t.reads z).mpr
  simp only [branch,List.mem_append,List.mem_cons] at *
  rcases m with h|h
  · exact .inl (.inl (.inl (.inr (.inr h))))
  · exact .inl (.inr (.inr h))

#print axioms clockwise
#print axioms anticlockwise
#print axioms bothRead

#print axioms delivery
#print axioms oneCircuit
#print axioms twoCircuits
end Square60
