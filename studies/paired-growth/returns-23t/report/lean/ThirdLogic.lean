import Third
namespace Third
open West Flow Paint Axis PairBounds
variable {w e t : Bool} {i j k s f : Nat} {a : Sets} {b c : Board} {p : Pose} {l : List Pose}

def fits (w : Bool) (a : Sets) (b : Board) :=
  a.size=15 ∧ ∀ j, j<30 → (a.getD (j/2) 0).testBit (val b (decode w j)) = true
def contained (w : Bool) (s : Nat) (l : List Pose) :=
  ∀ j, s.testBit j=true → decode w j ∈ l
def Ready (w e : Bool) (k : Nat) (b : Board) (i : Nat) (l : List Pose) (t : Bool) :=
  ∃ f a s, fits w a b ∧ contained w s l ∧ safe w e f k i s t a = true
def validPair (k : Nat) (b : Board) :=
  (homeMask k).testBit (val b H)=true ∧ (eastMask k).testBit (val b E)=true
def Done (w e : Bool) (k : Nat) (b : Board) :=
  validPair k b → Ready w e k b (start w) [] false
def Ending (w e : Bool) (k : Nat) (b : Board) (t : Bool) :=
  (t=true ∨ 12≤k) → k+1<limit e → Done w e (k+1) b
def Outside (w : Bool) (p : Pose) :=
  p.1< -(off w:Int) ∨ 4-(off w:Int)<p.1 ∨ p.2.1<0 ∨ 3≤p.2.1

theorem coords (w : Bool) (h : i<30) : ¬ Outside w (decode w i) := by
  simp only [Outside,decode];omega
theorem cell (w : Bool) (i j : Nat) : same (decode w i) (decode w j) ↔ i/2=j/2 := by
  simp only [same,decode];omega
theorem hs (w : Bool) : decode w (start w)=H ∧ decode w (start w+2)=E ∧
    decode w (start w+12)=(1,1,0) := by cases w <;> decide
theorem alts (w : Bool) (i : Nat) (h : i<30) :
    legal (decode w i) ∧ legal (decode w (alt i)) ∧
    same (decode w i) (decode w (alt i)) ∧ decode w i ≠ decode w (alt i) := by
  have t : ∀ w ∈ [false,true], ∀ i ∈ List.range 30,
      legal (decode w i) ∧ legal (decode w (alt i)) ∧
      same (decode w i) (decode w (alt i)) ∧ decode w i ≠ decode w (alt i) := by
    unfold legal same;decide +kernel
  exact t w (by cases w <;> simp) i (List.mem_range.mpr h)

theorem adjust (h : fits w a b) (l : i<15) (v : Nat)
    (g : ∀ j, j<30 → i=j/2 → v.testBit (val b (decode w j))=true) :
    fits w (a.setIfInBounds i v) b := by
  refine ⟨by simp [h.1],?_⟩
  intro j hj
  rw [Array.getD_eq_getD_getElem?,Array.getElem?_setIfInBounds]
  by_cases eq : i=j/2
  · simpa only [ite_eq_left eq,ite_eq_left (show i<a.size by rw [h.1];exact l),
      Option.getD_some] using g j hj eq
  rw [ite_eq_right eq,← Array.getD_eq_getD_getElem?];exact h.2 j hj

theorem trimmed (h : fits w a b) (v : validPair k b) : fits w (trim w k a) b := by
  have g := hs w
  have u : off w≤3 := by cases w <;> decide
  unfold trim
  apply adjust _ (by omega)
  · intro j z eq
    rw [Nat.testBit_and,Bool.and_eq_true]
    have one := h.2 j z
    rw [←eq] at one
    refine ⟨one,?_⟩
    have m := (cell w j (start w+2)).mpr (by unfold start;omega)
    rw [atCell m,g.2.1];exact v.2
  · apply adjust h (by omega)
    intro j z eq
    rw [Nat.testBit_and,Bool.and_eq_true]
    have one := h.2 j z
    rw [←eq] at one
    refine ⟨one,?_⟩
    have m := (cell w j (start w)).mpr (by unfold start;omega)
    rw [atCell m,g.1];exact v.1

theorem full : ∀ c ∈ List.range 10, Nat.testBit 1023 c=true ∧
    ((splitMask true).testBit c=true ∨ (splitMask false).testBit c=true) := by decide +kernel

theorem seed (r : Reach b H) (v : (splitMask w).testBit (b 1 1)=true) :
    fits w (initial w) b := by
  have u : off w≤3 := by cases w <;> decide
  apply adjust _ (by omega)
  · intro j _ eq
    have m := (cell w j (start w+12)).mpr (by unfold start;omega)
    rw [atCell m,(hs w).2.2];exact v
  · refine ⟨rfl,?_⟩
    intro j h
    have d : val b (decode w j)<10 := smallDigits r _ _
    have bound : j/2<15 := by omega
    simpa [Array.getD_eq_getD_getElem?,bound] using (full _ (List.mem_range.mpr d)).1

theorem launch (h : fits w a b) (v : safe w e f k (start w) 0 false (trim w k a)=true) :
    Done w e k b := by
  intro ok
  exact ⟨f,_,0,trimmed h ok,by simp [contained],v⟩
theorem initialDone (r : Reach b H) (v : (splitMask w).testBit (b 1 1)=true)
    (ok : test w e=true) : Done w e 0 b := launch (seed r v) (f:=700) ok
end Third
