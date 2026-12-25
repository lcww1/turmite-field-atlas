import Rim
/- Actual physical motion from a point in a trip. No assumption that
   the walker will ever reach that point is hidden in the step function. -/
namespace Passage
open West Flow Paint Axis Bands Shield Rim

abbrev State := Board × Pose

def tick (s : State) : State := (update s.1 s.2, F s.1 s.2)
def walk (s : State) : Nat → State
  | 0 => s
  | i+1 => tick (walk s i)

def along (a : Board) (s : State) :=
  ∃ l, Trip a s.1 s.2 l
variable {a b : Board} {s : State} {i j k : Nat}

theorem advance (r : Reach a H) (t : along a s) (ne : s.2 ≠ H) :
    along a (tick s) ∧ (tick s).2 = F a s.2 := by
  obtain ⟨l,trip⟩ := t
  exact ⟨⟨_,.next trip (.inl ne)⟩, frozenStep r trip (.inl ne)⟩

theorem notHome (i : Nat) (h : i < 1140) : slot i ≠ H := by
  intro eq
  have ext := (checkSlot i h).2.1
  rw [eq] at ext
  exact ext (by simp [inside,box,tile,H])

theorem follow (r : Reach a H) (t : along a s) (loc : s.2=slot i)
    (hi : i+k < 1140)
    (same : ∀ u, i ≤ u → u < i+k → F a (slot u) = slot (u+1)) :
    along a (walk s k) ∧ (walk s k).2 = slot (i+k) := by
  induction k with
  | zero => exact ⟨t,loc⟩
  | succ k ih =>
    obtain ⟨valid,position⟩ := ih (by omega) (fun u h low => same u h (by omega))
    obtain ⟨next,eq⟩ := advance r valid (by rw [position];exact notHome _ (by omega))
    rw [walk]
    exact ⟨next,eq.trans (by rw [position,same _ (by omega) (by omega),Nat.add_assoc])⟩

theorem readAt (r : Reach a H) (start : clear a)
    (p : Pose) (condition : frontier p.1 (absY p.2.1)) :
    val a p = if inRect p then 1 else 0 := by
  rcases p with ⟨x,y,h⟩
  simp only [val,inRect]
  have valid : 0 ≤ absY y := by unfold absY;split <;> omega
  have eq := start x (absY y) valid condition
  have m : a x (absY y) = a x y := by
    unfold absY
    split
    · rfl
    · exact atHomeSymmetric r _ _
  rw [m] at eq
  rw [eq]
  unfold absY
  split <;> split <;> split <;> omega

theorem clearStep (r : Reach a H) (start : clear a)
    (lo : 152 ≤ j) (hi : j < 722) : F a (slot j) = slot (j+1) := by
  have v := checkSlot j (by omega)
  have pos := (v.2.2.2.2.2.2.2 lo hi).2.2
  unfold F
  rw [readAt r start _ pos]
  exact v.2.2.1

/-- On the unmodified writing walk the first 570 departures from the odd
    landing stay within the indicated box. Move 570 lands one row below. -/
theorem crossing (r : Reach a H) (start : clear a)
    (t : along a s) (loc : s.2=(-56,76,0)) :
    (∀ m < 570, (walk s m).2 = slot (152+m) ∧
      -56 ≤ (walk s m).2.1 ∧ (walk s m).2.1 ≤ 77 ∧
      -76 ≤ (walk s m).2.2.1 ∧ (walk s m).2.2.1 ≤ 76) ∧
    (walk s 570).2 = (77,-77,2) := by
  have atSlot := loc.trans oddSlot.symm
  have get (m : Nat) (h : m ≤ 570) : (walk s m).2 = slot (152+m) :=
    (follow r t atSlot (by omega) (fun _ lo hi => clearStep r start lo (by omega))).2
  constructor
  · intro m bound
    rw [get m (by omega)]
    have v := (checkSlot (152+m) (by omega)).2.2.2.2
    have y := v.2.2.2 (by omega) (by omega)
    exact ⟨rfl,v.1,v.2.1,y.1,y.2.1⟩
  · exact (get _ (by omega)).trans evenSlot

theorem afterWait {initial : Board} (r : Reach a H) (init : clear initial)
    (w : Waiting initial a) (t : along a s) (loc : s.2=(-56,76,0)) :
    (walk s 570).2 = (77,-77,2) :=
  (crossing r (protectedRim w init) t loc).2

/-- A changed right turn on a gate is the first return to the interior.
    The actual departing pose still agrees at j, and the next one differs. -/
theorem interruption (r : Reach a H) (t : along a s) (loc : s.2=slot i)
    (hi : i+k+1 < 1140)
    (same : ∀ u, i ≤ u → u < i+k → F a (slot u) = slot (u+1))
    (gate : gateSite (slot (i+k))) (changed : ¬ left (val a (slot (i+k)))) :
    (∀ m ≤ k, (walk s m).2 = slot (i+m) ∧ ¬inside (walk s m).2) ∧
    inside (walk s (k+1)).2 ∧ (walk s (k+1)).2 ≠ slot (i+k+1) := by
  constructor
  · intro m h
    have eq := (follow (k:=m) r t loc (by omega)
      (fun u l lt => same u l (by omega))).2
    rw [eq]
    exact ⟨rfl,(checkSlot _ (by omega)).2.1⟩
  obtain ⟨good,atSlot⟩ := follow r t loc (by omega) same
  have step := (advance r good (by rw [atSlot];exact notHome _ (by omega))).2
  have hit : inside (walk s (k+1)).2 := by
    rw [walk,step,atSlot,F]
    have e := keep (slot (i+k)) (c:=5) (d:=val a (slot (i+k))) (by
      have : ¬left 5 := by decide
      exact iff_of_false changed this)
    have v := (checkSlot (i+k) (by omega)).2.2.2.1 gate
    first | rwa [e] | rwa [← e]
  exact ⟨hit,fun eq => (checkSlot _ hi).2.1 (eq ▸ hit)⟩
#print axioms afterWait
#print axioms crossing
#print axioms interruption
end Passage
