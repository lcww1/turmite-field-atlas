import Four28
/- Liam Welsh. Detached circuits and the race to a solo passage.
   A tour here is a specified finite closed path on a home board.
   No assumption of a future return, bounded lattice or traffic model. -/
namespace Race29
open West Flow Paint Axis Survival Separation28 SplitClock ReturnSpacing
variable {a b c d : Board} {i : Label} {p q z : Pose}
variable {xs ys zs l m n : List Pose} {g : Pair}

structure Detached (a : Board) (p : Pose) (xs : List Pose) : Prop where
  path : Path (F a) p xs p
  ne : xs ≠ []
  away : H ∉ xs

def Altered (a b : Board) (xs : List Pose) := ∃ u∈xs, Changed a b u

theorem toEnd (r : Reach a H) (tr : Trip a b z l) (used : p∈l) :
    Reaches (F a) p z := by
  induction tr with
  | beginTrip => simp at used
  | @next b v l prev ok ih =>
    have last : Reaches (F a) v (F b v) := by
      rw [frozenStep r prev ok]
      exact ⟨_,.step (.nil _)⟩
    rcases List.mem_cons.mp used with eq|rest
    · exact eq.symm ▸ last
    · exact link (ih rest) last

theorem absent (r : Reach a H) (tr : Trip a b H l)
    (closed : Detached a p xs) : p∉l :=
  fun h => misses closed.path closed.ne closed.away (toEnd r tr h)

theorem oppositeBefore (r : Reach a H) (tr : Trip a b H l)
    (v : linked a i i) (ok : legal p)
    (closed : Detached a p xs) (change : Altered a b xs) :
    i p ≠ i H := by
  obtain ⟨u,hu,sw⟩ := change
  obtain ⟨⟨_,pre⟩,⟨_,post⟩⟩ := subpath closed.path hu
  have off := absent r tr closed
  have miss : u∉l := fun h => off (along r tr post h)
  have law := legalOn closed.path hu ok
  obtain ⟨ready,w,hw,cell,ne,_⟩ := exposed r tr law miss sw
  obtain ⟨good,home⟩ := (track v tr).earlier w hw
  rw [colourAlong v pre ok,← home]
  intro eq
  have odd := (v.2.1 _ _ law good cell ne.symm).mp eq
  rcases ready with h | h <;> omega

theorem quiet (r : Reach a H) (tr : Trip a b H l)
    (v : linked a i i) (ok : legal p) (level : i p = i H)
    (closed : Detached a p xs) :
    SameOn (F a) (F b) xs ∧ Detached b p xs := by
  have fixed : SameOn (F a) (F b) xs := by
    intro u hu
    exact Classical.byContradiction fun h =>
      oppositeBefore r tr v ok closed ⟨u,hu,h⟩ level
  exact ⟨fixed,keep closed.path fixed,closed.ne,closed.away⟩

/-- If a change to a detached passage leaves it detached at the next
    home, it cannot be used on either of the next two trips. Its entire
    new circuit is unchanged through the first of them. -/
theorem twoMisses (r : Reach a H) (tr : Trip a b H l) (nonempty : l ≠ [])
    (ok : legal p) (old : Detached a p xs) (sw : Altered a b xs)
    (off : Detached b p ys) (one : Trip b c H m) (two : Trip c d H n) :
    p∉m ∧ SameOn (F b) (F c) ys ∧ p∉n := by
  obtain ⟨i,v⟩ := atHome r
  have diff := oppositeBefore r tr v ok old sw
  obtain ⟨j,w,h,pt⟩ := labelsAtEnd r v tr nonempty
  have eq : j p = j H := by
    rw [h,pt p,ite_eq_right (absent r tr old)]
    cases u : i p <;> cases t : i H <;> simp [u,t] at diff ⊢
  have rb := Earlier.realAt r tr
  obtain ⟨still,new⟩ := quiet rb one w ok eq off
  exact ⟨absent rb one off,still,absent (Earlier.realAt rb one) two new⟩

/-- Transfer the delay to either passage of an equal pair. -/
theorem bothWait (r : Reach a H) (tr : Trip a b H l) (ne : l ≠ [])
    (v : linked a i i) (ep : legal p) (eq : legal q) (col : i p = i q)
    (a₁ : Detached a p xs) (a₂ : Detached a q ys) (sw : Altered a b xs)
    (b₂ : Detached b q zs) (one : Trip b c H m) (two : Trip c d H n) :
    q∉m ∧ SameOn (F b) (F c) zs ∧ q∉n := by
  have diff := oppositeBefore r tr v ep a₁ sw
  obtain ⟨j,w,h,pt⟩ := labelsAtEnd r v tr ne
  have level : j q = j H := by
    rw [h,pt q,ite_eq_right (absent r tr a₂),←col]
    cases u : i p <;> cases t : i H <;> simp [u,t] at diff ⊢
  have rb := Earlier.realAt r tr
  obtain ⟨still,new⟩ := quiet rb one w eq level b₂
  exact ⟨absent rb one b₂,still,absent (Earlier.realAt rb one) two new⟩

/-- A fresh detached circuit can change only on an even-numbered
    trip after separation, counting intervening trips missing both. -/
theorem evenChange {k m : Nat} (r : Reach a H) (v : linked a i i)
    (eq : Equal g a) (start : i (P g) = i H) (run : Waiting g a k m b)
    (tr : Trip b c H l) (det : Detached b (P g) xs) (sw : Altered b c xs) :
    (k+1)%2=0 := by
  obtain ⟨rb,_,j,hj,phase⟩ := clock r v eq start run
  obtain ⟨legalUp,_,_,_,_,_,_,_,_,stepP,_⟩ := geometry g b
  have ok : legal (P g) := stepP ▸ Paint.valid _ _ legalUp
  have hole := mt phase.mpr (oppositeBefore rb tr hj ok det sw)
  omega

/-- Symmetric version for the two watched passages, at any orientation.
    Changing either while both remain detached certifies two further
    returns with equal digits and a full trip of unchanged circuits. -/
theorem delay {us vs : List Pose} (r : Reach a H) (tr : Trip a b H l) (ne : l ≠ [])
    (eq : Equal g a)
    (pa : Detached a (P g) xs) (qa : Detached a (Q g) ys)
    (sw : Altered a b xs ∨ Altered a b ys)
    (pb : Detached b (P g) us) (qb : Detached b (Q g) vs)
    (one : Trip b c H m) (two : Trip c d H n) :
    Equal g b ∧ Equal g c ∧ Equal g d ∧
    SameOn (F b) (F c) us ∧ SameOn (F b) (F c) vs ∧
    P g∉m ∧ Q g∉m ∧ P g∉n ∧ Q g∉n := by
  obtain ⟨i,v⟩ := atHome r
  have col := (sameLabel g v).mpr (by rw [show val a (A g)=val a (Q g) from eq])
  obtain ⟨up,_,_,q,_,_,_,_,_,stepP,_⟩ := geometry g a
  have p : legal (P g) := stepP ▸ Paint.valid _ _ up
  have eb := (equal_iff r tr eq).mpr
    (iff_of_false (absent r tr pa) (absent r tr qa))
  have rb := Earlier.realAt r tr
  have rc := Earlier.realAt rb one
  obtain ⟨po,ps,pt⟩ : P g∉m ∧ SameOn (F b) (F c) us ∧ P g∉n := by
    rcases sw with s | s
    · exact twoMisses r tr ne p pa s pb one two
    · exact bothWait r tr ne v q p col.symm qa pa s pb one two
  obtain ⟨qo,qs,qt⟩ : Q g∉m ∧ SameOn (F b) (F c) vs ∧ Q g∉n := by
    rcases sw with s | s
    · exact bothWait r tr ne v p q col pa qa s qb one two
    · exact twoMisses r tr ne q qa s qb one two
  have ec := (equal_iff rb one eb).mpr (iff_of_false po qo)
  exact ⟨eb,ec,(equal_iff rc two ec).mpr (iff_of_false pt qt),
    ps,qs,po,qo,pt,qt⟩

/-- Contrast case. A surviving one-sided home link forces the next
    complete trip to split the digits. -/
theorem winsNext (r : Reach a H) (eq : Equal g a) (one : Trip a b H m)
    (ne : m ≠ []) (connected : Reaches (F a) H (P g))
    (off : Detached a (Q g) xs) :
    P g∈m ∧ Q g∉m ∧ ¬ Equal g b := by
  obtain ⟨_,path⟩ := connected
  have used := along r one path (PairBounds.began one ne)
  have miss := absent r one off
  exact ⟨used,miss,fun h => miss (((equal_iff r one eq).mp h).mp used)⟩

#print axioms delay
#print axioms winsNext
#print axioms oppositeBefore
#print axioms quiet
#print axioms twoMisses
#print axioms bothWait
#print axioms evenChange
end Race29
