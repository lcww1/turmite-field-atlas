import Passage
namespace WestGate
open West Flow Paint Axis Bands Shield Rim Passage

def atRow (p : Pose) (y : Int) : Prop := p.1 = -55 ∧ p.2.1 = y
instance (p : Pose) (y : Int) : Decidable (atRow p y) := by unfold atRow;infer_instance
def paired (a : Board) : Prop :=
    ∀ y : Int, 2 ≤ y → y ≤ 74 → y%2=0 → a (-55) y = a (-55) (y-1)

variable {a b : Board} {p : Pose} {l : List Pose} {n : Nat}

/-- A visit at even y must continue at y−1. No other interior
    predecessor can send the walker to that second cell. -/
theorem pairStep (p : Pose) (c : Nat) (leg : legal p) (entered : inside p)
    (stays : inside (nextPose p c)) {y : Int} (even : y%2=0) :
    (atRow p y ↔ atRow (nextPose p c) (y-1)) ∧ (atRow p y → left c) := by
  rcases p with ⟨x,v,d⟩
  simp only [legal] at leg
  have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  rcases hd with rfl|rfl|rfl|rfl <;>
    by_cases side : 1 ≤ c ∧ c ≤ 4 <;>
    simp [atRow,inside,box,tile,nextPose,side,left] at entered stays ⊢ <;> omega

theorem countPair (in0 : ∀ i ≤ n, inside (orbit a i)) {y : Int} (even : y%2=0) :
    hits a (-55) y n = hits a (-55) (y-1) n +
      if atRow (orbit a n) (y-1) then 1 else 0 := by
  induction n with
  | zero => simp [hits,orbit,atRow,H]
  | succ n ih =>
    have prev := ih (fun i hi => in0 i (by omega))
    have eq : atRow (orbit a n) y ↔ atRow (orbit a (n+1)) (y-1) :=
      (pairStep (orbit a n) (val a (orbit a n)) (admissible _ _) (in0 _ (by omega))
        (in0 (n+1) (by omega)) even).1
    rw [hits,hits]
    unfold atRow at prev eq ⊢
    repeat' first | omega | split | split at prev

theorem pairPreserved (init : paired a) (r : Reach a H) (t : Trip a b H l)
    (inner : ∀ i < l.length, inside (orbit a i)) : paired b := by
  intro y lo hi even
  obtain ⟨home,_,ct⟩ := geometry r t
  have in0 : ∀ i ≤ l.length, inside (orbit a i) := by
    intro i le
    by_cases e : i=l.length
    · rw [e,home];simp [inside,box,tile,H]
    · exact inner _ (by omega)
  have counts := countPair in0 even
  rw [home] at counts
  simp [atRow,H] at counts
  have eq := ct (-55) y
  rw [counts,init _ lo hi even,← ct] at eq
  have go {d : Board} {z : Pose} {xs} (walk : Trip a d z xs) : Reach d z := by
    induction walk with
    | beginTrip => exact r
    | next _ _ prev => exact .step prev
  have digits := smallDigits (go t)
  rwa [Nat.mod_eq_of_lt (digits _ _), Nat.mod_eq_of_lt (digits _ _)] at eq

theorem after (w : Waiting a b) (init : paired a) : paired b := by
  induction w with
  | base => exact init
  | more _ h t ins _ ih => exact pairPreserved ih h t ins

def west (k : Nat) : Pose := (-55,2*(k:Int),3)
theorem atWest (pair : paired a) (prior : ∀ i ≤ n, inside (orbit a i))
    (north : 0 ≤ (orbit a n).2.1) (edge : (orbit a n).1 = -55)
    (out : ¬inside (orbit a (n+1))) :
    ∃ k < 38, orbit a n = west k ∧ ¬left (val a (orbit a n)) := by
  have turn : ¬left (val a (orbit a n)) := by
    intro t
    apply out
    unfold inside
    rw [orbit,F,leftTile _ _ (admissible _ _) t]
    exact prior _ (by omega)
  have legalNow := admissible a n
  have within := prior n (by omega)
  let y := (orbit a n).2.1
  have cases : ((orbit a n).2.2=3 ∧ y%2=0 ∧ y≤74) ∨
      ((y+1)%2=0 ∧ 2≤y+1 ∧ y+1≤74) := by
    unfold y
    generalize orbit a n = z at *
    rcases z with ⟨x,v,d⟩
    simp only [legal] at legalNow
    have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
    rcases hd with rfl|rfl|rfl|rfl <;> simp [inside,box,tile] at * <;> omega
  rcases cases with ok | bad
  · refine ⟨y.toNat/2,by unfold y at *;omega,?_,turn⟩
    apply Prod.ext edge
    apply Prod.ext _ ok.1
    simp only [west]
    unfold y at *
    omega
  · have pos : 0 < n := by
      apply Nat.lt_of_not_ge
      intro small
      have z : n=0 := by omega
      simp [z,orbit,H] at edge
    let i := n-1
    have eq : n=i+1 := by unfold i;omega
    have at2 : atRow (orbit a n) (y+1-1) := ⟨edge,by unfold y;omega⟩
    rw [eq] at at2
    have step := pairStep (orbit a i) (val a (orbit a i)) (admissible _ _)
      (prior _ (by omega)) (prior (i+1) (by omega)) bad.1
    have start := step.1.mpr at2
    have active := step.2 start
    apply False.elim
    apply turn
    unfold val at active ⊢
    rw [start.1,start.2,pair _ bad.2.1 bad.2.2 bad.1] at active
    rw [edge]
    simpa [y] using active

/-- With a missing level, every first exit starts at one of the 38
    west gates. This also rules out the trailing southern headings. -/
theorem firstWest {initial : Board}
    (init : paired initial) (w : Waiting initial a) (bar : barred a)
    (r : Reach a H) (trip : Trip a b p l)
    (len : l.length=n+1) (prior : ∀ i ≤ n, inside (orbit a i)) (out : ¬inside p) :
    ∃ k < 38, orbit a n = west k ∧ ¬left (val a (orbit a n)) := by
  obtain ⟨loc,first,_⟩ := geometry r trip
  rw [len] at loc first
  have gone : ¬inside (orbit a (n+1)) := loc.symm ▸ out
  have north := upper (atHomeSymmetric r) first prior gone
  rcases westOrAll r trip len prior out with side|all
  · exact atWest (after w init) prior (north n (by omega)) side gone
  obtain ⟨k,lo,hi,miss⟩ := bar
  exact False.elim (miss (all k lo hi))

theorem enter {k : Nat} (bound : k < 38)
    (turn : ¬left (val a (west k))) : F a (west k) = slot (4*k+2) := by
  unfold F
  rw [keep _ (c:=5) (iff_of_false turn (by decide))]
  have h : 4*k+2 ≤ 570 := by omega
  have small : 4*k+2 < 152 := by omega
  have pair : (4*k+2)%4=2 := by omega
  have even : (4*k+2)%2=0 := by omega
  simp [west,nextPose,slot,h,upperSlot,small,pair,even] <;> omega

theorem arrival {k : Nat} (bound : k<38) (r : Reach a H) {s : State}
    (t : along a s) (loc : s.2=west k) (turn : ¬left (val a (west k)))
    (free : ∀ j, 4*k+2 ≤ j → j < 152 → F a (slot j) = slot (j+1)) :
    along a (walk s (151-4*k)) ∧ (walk s (151-4*k)).2 = (-56,76,0) := by
  obtain ⟨valid,eq⟩ := Passage.advance r t (by rw [loc];simp [west,H])
  rw [loc,enter bound turn] at eq
  have add (n : Nat) : walk (tick s) n = walk s (n+1) := by
    induction n with
    | zero => rfl
    | succ n ih => rw [walk,ih];rfl
  have q := follow (k:=150-4*k) r valid eq (by omega)
    (fun j lo hi => free j lo (by omega))
  rwa [add,show 150-4*k+1=151-4*k by omega,
       show 4*k+2+(150-4*k)=152 by omega,oddSlot] at q

#print axioms firstWest
#print axioms arrival
end WestGate
