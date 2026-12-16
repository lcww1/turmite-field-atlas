import Finite
import BlockClock

/-!
The exact count concerns distinct sites, including the head at time t.
The interval estimates are independent of any elastic geometry.
-/
namespace StripMotion.Triangle
open StripGeometry

def clock (k : Nat) := 500195 + 19104*k + 240*(k*k)
def departed (k : Nat) := 66721 + 2991*k + 36*(k*k)

theorem nextTime (k : Nat) : clock (k+1)=clock k+(19344+480*k) := by
  unfold clock
  simp only [Nat.mul_add,Nat.add_mul,Nat.mul_one,Nat.one_mul]
  omega

theorem nextCount (k : Nat) : departed (k+1)=departed k+(3027+72*k) := by
  unfold departed
  simp only [Nat.mul_add,Nat.add_mul,Nat.mul_one,Nat.one_mul]
  omega

def marked (k : Nat) : Pose := ⟨(238+6*k,-239-6*k),(1,0)⟩

def shiftOK (s t : State Nat) : Prop :=
  s.head = marked 0 ∧ t.head = marked 1 ∧ charge s = 1

structure Certificate (s t : State Nat) : Prop where
  frames : shiftOK s t
  approach : run w blankWalk (clock 0)=s
  first : fresh w blankWalk (clock 0)=departed 0
  bond : Anchor s t
  through : Piece std .low s t (fun n=>19344+480*n) (fun n=>3027+72*n) .low

variable {s t : State Nat}

theorem initial (c : Certificate s t) : Aligned std 0 .low s (run w blankWalk (clock 0)) := by
  rw [c.approach]
  refine ⟨?_,⟨?_,c.bond.initial⟩⟩
  · simp [Pose.shift,add,Part.delta]
  · intro z hz p hp
    have eq : p=z := by
      cases hp <;> apply Prod.ext <;> simp only <;> omega
    rw [eq]

theorem entrance (c : Certificate s t) (n : Nat) :
    Aligned std n .low s (run w blankWalk (clock n)) ∧
    fresh w blankWalk (clock n) = departed n := by
  induction n with
  | zero => exact ⟨initial c,c.first⟩
  | succ k ih =>
    obtain ⟨mid,g⟩ := c.through k _ ih.1
    rw [nextTime,nextCount,run_add,fresh_append,ih.2,g]
    refine ⟨⟨?_,compose c.bond.kept c.bond.next mid.2⟩,rfl⟩
    have pos:=mid.1
    rw [c.frames.2.1] at pos
    rw [pos,c.frames.1]
    simp only [marked,Pose.shift,Part.delta,add]
    congr 1
    apply Prod.ext <;> simp only <;> omega

theorem headAt (c : Certificate s t) (n : Nat) :
    (run literal.physical blankWalk (clock n)).head=marked n := by
  have e:=literal.run_project blankWalk (clock n)
  rw [project_blankWalk] at e
  rw [←e]
  change (run w blankWalk (clock n)).head=marked n
  rw [(entrance c n).1.1,c.frames.1]
  simp only [marked,Pose.shift,Part.delta,add]
  congr 1

theorem freshHead (c : Certificate s t) (n : Nat) :
    charge (run w blankWalk (clock n))=1 := by
  have h:= (entrance c n).1
  have act : usable s.head.loc := by rw [c.frames.1];decide
  have low : Part.low.has std s.head.loc := by rw [c.frames.1];decide
  have q := (h.2.1 _ act _ (placed low 0 (Nat.zero_le (Part.low.last n))))
  unfold charge
  rw [h.1]
  simp only [Pose.shift,q]
  exact c.frames.2.2

theorem areaAt (c : Certificate s t) (k : Nat) :
    Area literal (clock k)=departed k + 1 := by
  change fresh w blankWalk (clock k+1)=_
  rw [fresh_next,(entrance c k).2,freshHead c]

theorem unbounded (c : Certificate s t) (k : Nat) :
    ∃ time, (k:Int)<(pathOf literal time).1 := by
  refine ⟨clock k,?_⟩
  unfold pathOf
  rw [headAt c]
  simp only [marked]
  omega

theorem highwayImpossible (c : Certificate s t) (period start : Nat)
    (pos : 0<period) (drift : Cell) :
    ¬∀ i, start≤i → pathOf literal (i+period)=add (pathOf literal i) drift := by
  have loc (k : Nat) : (pathOf literal (clock k)).1 = 238 + k*6 := by
    unfold pathOf
    rw [headAt c]
    simp only [marked];omega
  cases period with
  | zero => omega
  | succ p =>
    intro h
    apply VisitReduction.no_period (x:=fun i => (pathOf literal i).1)
      (by decide : 0<19344) (by decide : 0<480) (by decide : (6:Int)≠0)
      nextTime loc p start drift.1
    intro i hi
    exact congrArg Prod.fst (h i hi)

/-- The limit 3/20 expressed by cross-multiplication with integer
tolerances. Natural subtraction gives the two one-sided deviations. -/
def ThreeTwentieths (v : Word) : Prop :=
  ∀ m : Nat, ∃ T : Nat, 0<T ∧ ∀ i, T≤i →
    m*(20*Area v i - 3*i) ≤ i ∧ m*(3*i - 20*Area v i) ≤ i

theorem clock_index {t : Nat} (ge : clock 0 ≤ t) :
    ∃ k, clock k ≤ t ∧ t < clock (k+1) := by
  induction t with
  | zero => exact False.elim (by unfold clock at ge;omega)
  | succ j ih =>
    by_cases h : j+1=clock 0
    · exact ⟨0,by omega,by rw [nextTime];omega⟩
    obtain ⟨k,lo,hi⟩:=ih (by omega)
    by_cases f : j+1=clock (k+1)
    · refine ⟨k+1,by omega,?_⟩
      rw [nextTime (k+1)];omega
    · exact ⟨k,by omega,by omega⟩

theorem monotone {k n : Nat} (le : k≤n) : clock k≤clock n := by
  induction n with
  | zero => simp [show k=0 by omega]
  | succ n ih =>
    by_cases e : k=n+1
    · simp [e]
    · have := ih (by omega)
      rw [nextTime]
      omega

theorem error (c : Certificate s t) {i k : Nat} (lower : clock k≤i) (upper : i<clock (k+1)) :
    20*Area literal i-3*i ≤ 230000+4000*k ∧ 3*i-20*Area literal i ≤ 230000+4000*k := by
  have earlier := area_mono literal lower
  have later := area_mono literal (Nat.le_of_lt upper)
  rw [areaAt c] at earlier
  rw [areaAt c,nextCount] at later
  rw [nextTime] at upper
  unfold clock at lower upper
  unfold departed at earlier later
  omega

theorem limit (c : Certificate s t) : ThreeTwentieths literal := by
  intro m
  let d := 1000*m
  refine ⟨clock d,by unfold clock;omega,?_⟩
  intro i hi
  obtain ⟨k,lower,upper⟩:=clock_index (Nat.le_trans (monotone (Nat.zero_le _)) hi)
  have large : d≤k := by
    by_cases h : d≤k
    · exact h
    have := monotone (show k+1≤d by omega)
    omega
  have bound : m*(230000+4000*k) ≤ i := by
    rw [show 230000+4000*k=1000*(230+4*k) by omega,←Nat.mul_assoc,Nat.mul_comm m 1000]
    apply Nat.le_trans (Nat.mul_le_mul_right (230+4*k) large)
    simp only [Nat.mul_add,Nat.mul_comm k 230,←Nat.mul_assoc,Nat.mul_comm k 4]
    unfold clock at lower
    grind
  have h:=error c lower upper
  exact ⟨Nat.le_trans (Nat.mul_le_mul_left m h.1) bound,
    Nat.le_trans (Nat.mul_le_mul_left m h.2) bound⟩

end StripMotion.Triangle
