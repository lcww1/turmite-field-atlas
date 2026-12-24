import ThirdLogic
namespace Third
open West Flow Paint Axis PairBounds
variable {w e t : Bool} {i j k s f : Nat} {a : Sets} {b c : Board} {p : Pose} {l : List Pose}
theorem evenRead (r : Reach c H) (tr : Trip c b (decode w i) l)
    (h : i<30) (fresh : decode w i ∉ l) (m : decode w (alt i) ∈ l) :
    val b (decode w i)%2=0 := by
  obtain ⟨v,u,d,n⟩ := alts w i h
  obtain ⟨_,x⟩ := atHome r
  have z := track x tr
  have odd := (x.2.1 _ _ v u d n).mp (z.colour.trans (z.earlier _ m).2.symm)
  rw [counting r tr v u d n]
  simp [visits,m,fresh];omega

theorem masks : ∀ d ∈ List.range 10, ∀ z ∈ [false,true],
    (z=true → d%2=0) → (takeMask (Window.hand d) z).testBit d=true := by decide +kernel

theorem rotated {v d : Nat} (h : d<10) (h' : v.testBit d=true) :
    (rotate v).testBit ((d+1)%10)=true := by
  rw [rotate,Nat.testBit_or,Nat.testBit_and,Nat.testBit_shiftLeft,Nat.testBit_shiftRight]
  by_cases x : d=9
  · subst d;simp [h']
  have a : (d+1)%10-1=d := by omega
  have b : (d+1)%10≥1 := by omega
  simp [a,b,h',(full _ (List.mem_range.mpr (show (d+1)%10<10 by omega))).1]

theorem changeSet (h : i<30) (z : fits w a b) {v : Nat}
    (ok : (rotate v).testBit ((val b (decode w i)+1)%10)=true) :
    fits w (a.setIfInBounds (i/2) (rotate v)) (update b (decode w i)) := by
  refine ⟨by simp [z.1],?_⟩
  intro j hj
  rw [Array.getD_eq_getD_getElem?,Array.getElem?_setIfInBounds]
  by_cases eq : i/2=j/2
  · rw [ite_eq_left eq,ite_eq_left (show i/2<a.size by rw [z.1];omega),
        ← atCell ((cell w i j).mpr eq),change]
    exact ok
  rw [ite_eq_right eq,← Array.getD_eq_getD_getElem?,away b
    (show ¬same (decode w j) (decode w i) by rw [cell];omega)]
  exact z.2 j hj

theorem preserve (u : fits w a b) (ex : Outside w p) : fits w a (update b p) := by
  refine ⟨u.1,?_⟩
  intro j h
  have co := coords w h
  rw [away b (show ¬same (decode w j) p by unfold Outside at ex co;unfold same;omega)]
  exact u.2 j h

theorem remote (r : Ready w e k b i l t) (ex : Outside w p) :
    Ready w e k (update b p) i (p::l) t := by
  obtain ⟨n,v,s,h,c,o⟩ := r
  exact ⟨n,v,s,preserve h ex,fun j m => List.mem_cons_of_mem _ (c _ m),o⟩

theorem endRemote (r : Ending w e k b t) (ex : Outside w p) : Ending w e k (update b p) t := by
  intro a1 a2 ok
  have h : ¬same H p ∧ ¬same E p := by
    cases w <;> simp only [same,H,E,Outside,off] at ex ⊢ <;> simp at ex <;> omega
  rw [validPair,away b h.1,away b h.2] at ok
  obtain ⟨n,v,s,d,c,o⟩ := r a1 a2 ok
  exact ⟨n,v,s,preserve d ex,c,o⟩

def expected (w : Bool) (q : Nat) (p : Pose) : Bool :=
  if q<30 then p==decode w q else
  if q=30 then decide (p.2.1<0) else
  if q=31 then decide (p.1< -(off w:Int) ∧ 0≤p.2.1 ∧ p.2.1<3) else
  if q=32 then decide (4-(off w:Int)<p.1 ∧ 0≤p.2.1 ∧ p.2.1<3) else
  decide (p.2.1=3 ∧ (p.1= -1 → q=33) ∧ (p.1=1 → q=34))

set_option maxRecDepth 6000
set_option maxHeartbeats 8000000
theorem edges : ∀ w ∈ [false,true], ∀ p ∈ List.range 30, ∀ c ∈ List.range 10,
    expected w (edge w p (Window.hand c)) (nextPose (decode w p) c)=true := by decide +kernel

def OptionsOK (w e : Bool) (k : Nat) (b : Board) (l : List Pose) (t : Bool) (q : Nat) :=
  ∃ f a s, fits w a b ∧ contained w s l ∧ branches w e k s t a q (safe w e f)=true

theorem jump (r : Reach c H) (tr : Trip c b (decode w i) l)
    (go : Ready w e k b i l t) (h : i<30) (fresh : decode w i ∉ l) :
    ∃ q, expected w q (F b (decode w i))=true ∧
        OptionsOK w e k (update b (decode w i)) (decode w i::l) t q := by
  obtain ⟨n,a,u,z,m,g⟩ := go
  have small : val b (decode w i)<10 := smallDigits (Earlier.realAt r tr) _ _
  cases n with
  | zero => simp [safe] at g
  | succ n =>
    have ne : u.testBit i=false := by
      cases ht : u.testBit i
      · rfl
      · exact (fresh (m _ ht)).elim
    simp only [safe,ne,Bool.false_or,Bool.and_eq_true] at g
    let d := val b (decode w i)
    have turn : branch w e k i u t a (safe w e n) (Window.hand d) = true := by
      cases Window.hand d <;> first | exact g.1 | exact g.2
    let v := a.getD (i/2) 0 &&& takeMask (Window.hand d) (u.testBit (alt i))
    have bit : v.testBit d=true := by
      unfold v
      rw [Nat.testBit_and,Bool.and_eq_true]
      exact ⟨z.2 _ h,masks d (List.mem_range.mpr small) _ (by cases u.testBit (alt i) <;> simp)
        (fun y => evenRead r tr h fresh (m _ y))⟩
    have no : v≠0 := by intro hv;rw [hv] at bit;simp at bit
    refine ⟨edge w i (Window.hand d),edges w (by cases w <;> simp) i (List.mem_range.mpr h)
      _ (List.mem_range.mpr small),n,_,u ||| (2^i),changeSet h z (rotated small bit),?_,?_⟩
    · intro j hj
      simp only [Nat.testBit_or,Nat.testBit_two_pow,Bool.or_eq_true,decide_eq_true_eq] at hj
      rcases hj with old|eq
      · exact List.mem_cons_of_mem _ (m j old)
      · subst j;exact List.mem_cons_self
    · unfold branch at turn
      simp only [Bool.or_eq_true,beq_iff_eq] at turn
      exact turn.resolve_left no
#print axioms jump
end Third
