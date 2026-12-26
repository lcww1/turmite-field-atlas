import Axis
/- The 152-move placed approach at the west side is never an unaltered
   prefix of a physical trip. An entry turn must differ at departure from home. -/
namespace Entry
open West Flow Paint Axis

theorem reachablePrefix {a b : Board} {p : Pose} {l : List Pose}
    (r : Reach a H) (t : Trip a b p l) (i : Nat) (h : i ≤ l.length) :
    ∃ d, Reach d (orbit a i) := by
  induction t with
  | beginTrip =>
    have : i=0 := by simpa using h
    subst i
    exact ⟨_,r⟩
  | @next b p l t ne ih =>
    by_cases early : i ≤ l.length
    · exact ih early
    have eq : i=l.length+1 := by simp only [List.length_cons] at h;omega
    rw [eq,orbit,(geometry r t).1,← frozenStep r t ne]
    have physical : Reach b p := by
      clear ih ne eq h early
      induction t with
      | beginTrip => exact r
      | next _ _ prev => exact Reach.step prev
    exact ⟨_,Reach.step physical⟩

def occurs (a : Board) (n : Nat) (p : Pose) := ∃ i ≤ n, orbit a i = p
theorem before {a : Board} {n : Nat} {p q : Pose} (v : legal p)
    (step : F a p = q) (away : q ≠ H) (hit : occurs a n q) : occurs a n p := by
  obtain ⟨i,h,e⟩ := hit
  cases i with
  | zero => exact False.elim (away e.symm)
  | succ i =>
    exact ⟨i,by omega,inject a (admissible _ _) v (e.trans step.symm)⟩

def strip (a : Board) (k : Nat) :=
   ∀ y : Int, 0 ≤ y → y < 2*(k:Int) → ¬left (a (-56) y) ∧ left (a (-55) y)

theorem rewind {a : Board} {n k : Nat} (field : strip a k)
    (endpt : occurs a n (-56,2*(k:Int),0)) : occurs a n (-56,0,0) := by
  induction k with
  | zero => simpa using endpt
  | succ k ih =>
    let y := 2*(k:Int)
    have start := field y (by unfold y;omega) (by unfold y;omega)
    have next := field (y+1) (by unfold y;omega) (by unfold y;omega)
    simp only [left] at start next
    have h3 : occurs a n (-56,y+1,3) := by
      refine before (q:=(-56,2*((k+1:Nat):Int),0)) ?_ ?_ (by simp [H]) endpt
      · simp [legal,y] <;> omega
      · simp [F,val,nextPose,next.1,y] <;> omega
    have h2 : occurs a n (-55,y+1,0) := by
      refine before ?_ ?_ (by simp [H]) h3
      · simp [legal,y] <;> omega
      · simp [F,val,nextPose,next.2]
    have h1 : occurs a n (-55,y,1) := by
      refine before ?_ ?_ (by simp [H]) h2
      · simp [legal,y] <;> omega
      · simp [F,val,nextPose,start.2]
    have h0 : occurs a n (-56,y,0) := by
      refine before ?_ ?_ (by simp [H]) h1
      · simp [legal,y] <;> omega
      · simp [F,val,nextPose,start.1]
    exact ih (fun u l h => field u l (by omega)) h0

theorem mustChange {a b : Board} {l : List Pose} (r : Reach a H)
    (trip : Trip a b (-56,76,0) l) : ¬strip a 38 := by
  intro field
  obtain ⟨i,le,eq⟩ := rewind (n:=l.length) field ⟨_,Nat.le_refl _,(geometry r trip).1⟩
  obtain ⟨_,seen⟩ := reachablePrefix r trip i le
  have := northAt seen (x:= -56) eq
  omega

#print axioms mustChange
end Entry
