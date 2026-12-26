import WestGate
/- Combine the band exclusion, the physical entry, possible interruption,
   and the 570-move passage in a single statement about a first exit. -/
namespace FirstSegment
open West Flow Paint Axis Bands Shield Rim Passage WestGate
variable {a b start : Board} {p : Pose} {k n : Nat} {l : List Pose}

def untouched (a : Board) := ∀ y : Int, a (-56) y = 0
theorem preserveWest (w : Waiting start a) (init : untouched start) :
    untouched a := by
  induction w with
  | base => exact init
  | @more a b l _ r t covered _ prev =>
    intro y
    have no (i : Nat) (h : i ≤ l.length) : hits a (-56) y i = 0 := by
      induction i with
      | zero => rfl
      | succ i ih =>
        have v := covered i h
        have ne : (-56 : Int) ≠ (orbit a i).1 := by
          generalize orbit a i = z at *
          rcases z with ⟨x,u,d⟩
          have parts : d=0 ∨ d=1 ∨ d=2 ∨ d≥3 := by omega
          rcases parts with rfl|rfl|rfl|big <;> try simp [inside,box,tile] at v ⊢ <;> omega
          obtain ⟨j,e⟩ := Nat.exists_eq_add_of_le big
          rw [e,Nat.add_comm] at v
          simp [inside,box,tile] at v ⊢
          omega
        simp [hits,ne,ih (by omega)]
    have eq := (geometry r t).2.2 (-56) y
    have go {d : Board} {z : Pose} {xs} (walk : Trip a d z xs) : Reach d z := by
      induction walk with
      | beginTrip => exact r
      | next _ _ prior => exact .step prior
    rw [Nat.mod_eq_of_lt (smallDigits (go t) _ _),no _ (by omega),prev y] at eq
    exact eq

def Block (k i : Nat) : Prop :=
  let p := slot i
  (p.1= -56 ∧ refDigit i=0) ∨ (p=(-55,75,0) ∧ refDigit i=1) ∨
    (gateSite p ∧ refDigit i=1 ∧ p.1= -55 ∧
      ∃ m : Nat, k < m ∧ m < 38 ∧ (p.2.1=2*(m:Int) ∨ p.2.1=2*(m:Int)-1))

theorem blockType {i : Nat} (lo : 4*k+2 ≤ i) (hi : i < 152) : Block k i := by
  have low : i ≤ 570 := by omega
  have cut : i%4=0 ∨ i%4=1 ∨ i%4=2 ∨ i%4=3 := by omega
  rcases cut with m|m|m|m
  · left;simp [slot,low,upperSlot,hi,m,refDigit,inRect]
  · refine .inr (.inr ⟨?_,?_,?_,i/4,?_,?_,?_⟩) <;>
      (try simp [slot,low,upperSlot,hi,m,refDigit,inRect,gateSite]) <;> (repeat' first | omega | split)
  · by_cases top : i=150
    · subst i;exact .inr (.inl ⟨by decide,by decide⟩)
    refine .inr (.inr ⟨?_,?_,?_,i/4+1,?_,?_,?_⟩) <;>
      (try simp [slot,low,upperSlot,hi,m,refDigit,inRect,gateSite]) <;> (repeat' first | omega | split)
  · left;simp [slot,low,upperSlot,hi,m,refDigit,inRect]

def freeAbove (a : Board) (k : Nat) :=
  ∀ m : Nat, k < m → m < 38 → left (a (-55) (2*(m:Int)))

theorem stepBefore (blank : untouched a) (rim : clear a) (pairs : paired a)
    {i : Nat} (open0 : ∀ m : Nat, k < m → m < 38 → 4*m ≤ i+2 → left (a (-55) (2*(m:Int)))) (lo : 4*k+2 ≤ i) (hi : i < 152) :
    F a (slot i) = slot (i+1) := by
  have route := (checkSlot i (by omega)).2.2.1
  unfold F
  rw [← route]
  apply keep
  unfold val
  rcases blockType lo hi with z|z|z
  · rw [z.1,blank _,z.2]
  · rw [z.1,z.2]
    simp [rim (-55) 75 (by decide) (by unfold frontier;decide)]
  obtain ⟨_,one,x,m,h,h',where0⟩ := z
  have lim : 4*m ≤ i+2 := by
    have small : i ≤ 570 := by omega
    simp [slot,upperSlot,small,hi] at where0
    omega
  have ready := open0 m h h' lim
  rw [one,x]
  rcases where0 with e|e
  · rw [e];exact iff_of_true ready (by decide)
  · rw [e, ← pairs (2*(m:Int)) (by omega) (by omega) (by omega)]
    exact iff_of_true ready (by decide)

def nextBlock (a : Board) (k m : Nat) : Prop :=
    k<m ∧ m<38 ∧ ¬left (a (-55) (2*(m:Int))) ∧
      ∀ j, k<j → j<m → left (a (-55) (2*(j:Int)))

theorem firstChanged (a : Board) (k : Nat) :
    freeAbove a k ∨ ∃ m, nextBlock a k m := by
  have go (n : Nat) (bound : n ≤ 38) :
      (∀ j, k<j → j<n → left (a (-55) (2*(j:Int)))) ∨ ∃ m, nextBlock a k m := by
    induction n with
    | zero => exact .inl (fun _ _ h => False.elim (by omega))
    | succ j ih =>
      rcases ih (by omega) with prev|done
      · by_cases t : k<j ∧ ¬left (a (-55) (2*(j:Int)))
        · exact .inr ⟨j,t.1,by omega,t.2,prev⟩
        left
        intro i lo hi
        by_cases e : i=j
        · subst i
          exact Classical.byContradiction (fun h => t ⟨lo,h⟩)
        · exact prev _ lo (by omega)
      · exact .inr done
  exact go 38 (by omega)

def lost (s : State) (d : Nat) :=
    (∀ j < d, ¬inside (walk s j).2 ∧ 0 ≤ (walk s j).2.2.1 ∧ (walk s j).2.2.1 ≤ 75)
    ∧ inside (walk s d).2

theorem blocked {s : State} {m : Nat}
    (blank : untouched a) (rim : clear a) (pairs : paired a)
    (r : Reach a H) (t : along a s) (loc : s.2 = slot (4*k+2))
    (first : nextBlock a k m) :
    lost s (4*(m-k)-3) := by
  obtain ⟨km,small,switched,prev⟩ := first
  let i := 4*k+2
  let d := 4*(m-k)-4
  have e : i+d=4*m-2 := by unfold i d;omega
  have isGate : slot (i+d) = (-55, 2*(m:Int)-1, 0) := by
    have a0 : i+d ≤ 570 := by omega
    have a1 : i+d < 152 := by omega
    have a2 : (i+d)%4=2 := by omega
    have a3 : (i+d)%2=0 := by omega
    simp [slot,upperSlot,a0,a1,a2,a3] <;> omega
  have prior : ∀ u, i ≤ u → u < i+d → F a (slot u) = slot (u+1) := by
    intro u lo hi
    exact stepBefore (k:=k) blank rim pairs (fun j l _ b => prev j l (by omega))
      lo (by omega)
  have wrong : ¬left (val a (slot (i+d))) := by
    simp only [val,isGate]
    rw [← pairs _ (by omega) (by omega) (by omega)]
    exact switched
  have g : gateSite (slot (i+d)) := by
    rw [isGate];simp [gateSite,inRect];omega
  obtain ⟨portion,back,_⟩ := interruption (k:=d) r t loc (by omega) prior g wrong
  rw [show 4*(m-k)-3=d+1 by unfold d;omega]
  refine ⟨?_,back⟩
  intro j hj
  obtain ⟨pos,out⟩ := portion j (by omega)
  refine ⟨out,?_⟩
  rw [pos]
  exact (checkSlot (i+j) (by omega)).2.2.2.2.2.2.1 (by omega)

/-- Time zero here is the first landing outside the original interior,
    one move after reading the west gate. -/
def success (s : State) (d : Nat) : Prop :=
  (∀ i < d, 0 ≤ (walk s i).2.2.1 ∧ (walk s i).2.2.1 ≤ 75 ∧
      -56 ≤ (walk s i).2.1 ∧ (walk s i).2.1 ≤ 77) ∧
  (walk s d).2 = (-56,76,0) ∧
  (∀ i < 570, (walk s (d+i)).2 = slot (152+i) ∧
      -56 ≤ (walk s (d+i)).2.1 ∧ (walk s (d+i)).2.1 ≤ 77 ∧
      -76 ≤ (walk s (d+i)).2.2.1 ∧ (walk s (d+i)).2.2.1 ≤ 76) ∧
  (walk s (d+570)).2 = (77,-77,2)

theorem unblocked {s : State} (bound : k < 38)
    (blank : untouched a) (rim : clear a) (pairs : paired a) (open0 : freeAbove a k)
    (r : Reach a H) (t : along a s) (loc : s.2 = slot (4*k+2)) :
    success s (150-4*k) := by
  let d := 150-4*k
  have full (m : Nat) (h : m ≤ d) :
      along a (walk s m) ∧ (walk s m).2 = slot (4*k+2+m) :=
    follow r t loc (by unfold d at h;omega)
      (fun j lo hi => stepBefore blank rim pairs (fun u l b _ => open0 u l b)
        lo (by unfold d at h;omega))
  obtain ⟨valid,land⟩ := full d (by omega)
  rw [show 4*k+2+d=152 by unfold d;omega,oddSlot] at land
  have add (i : Nat) : walk (walk s d) i = walk s (d+i) := by
    induction i with
    | zero => rfl
    | succ i ih => rw [walk,ih];rfl
  have c := crossing r rim valid land
  simp only [add] at c
  refine ⟨?_,land,c⟩
  intro i hi
  rw [(full i (by unfold d;omega)).2]
  have v := (checkSlot (4*k+2+i) (by omega)).2.2.2.2
  have q := v.2.2.1 (by omega)
  exact ⟨q.1,q.2,v.1,v.2.1⟩

/-- Either the next higher active group diverts the walker, or the
    physical trajectory lands on the two specified sides 570 moves apart. -/
theorem classification (pair0 : paired start) (clear0 : clear start) (blank0 : untouched start)
    (w : Waiting start a) (bar : barred a) (r : Reach a H) (trip : Trip a b p l)
    (len : l.length=n+1) (prior : ∀ i ≤ n, inside (orbit a i)) (out : ¬inside p) :
    ∃ k < 38, orbit a n = west k ∧
      ((freeAbove a k ∧ success (b,p) (150-4*k)) ∨
        ∃ m, nextBlock a k m ∧ lost (b,p) (4*(m-k)-3)) := by
  obtain ⟨j,hj,gate,turn⟩ := firstWest pair0 w bar r trip len prior out
  have where0 := (geometry r trip).1
  rw [len,orbit,gate,enter hj (gate ▸ turn)] at where0
  have good : along a (b,p) := ⟨_,trip⟩
  have initial := preserveWest w blank0
  have line := protectedRim w clear0
  have pairs := after w pair0
  refine ⟨j,hj,gate,?_⟩
  rcases firstChanged a j with clearPath|⟨m,first⟩
  · exact .inl ⟨clearPath,unblocked hj initial line pairs clearPath r good where0.symm⟩
  · exact .inr ⟨m,first,blocked initial line pairs r good where0.symm first⟩

#print axioms classification
#print axioms blocked
#print axioms unblocked
end FirstSegment
