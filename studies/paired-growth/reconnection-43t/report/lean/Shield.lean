import Bands
/- Protect the top and east strips across any number of complete physical home trips. -/
namespace Shield
open West Flow Paint Axis Bands
variable {a b : Board} {n : Nat} {p : Pose} {l : List Pose}

/-- A single band suffices. It can be a different band on each trip. -/
def barred (a : Board) : Prop := ∃ k : Int, 1 ≤ k ∧ k ≤ 26 ∧ ¬ active a k

/-- This includes the two top corners. -/
def frontier (x y : Int) : Prop := x ≥ 76 ∨ y ≥ 75
def clear (a : Board) : Prop :=
  ∀ x y, 0 ≤ y → frontier x y →
    a x y = (if -55 ≤ x ∧ x ≤ 76 ∧ y ≤ 75 then 1 else 0)

theorem highEdge (h : legal p) (ins : inside p)
    (edge : frontier p.1 p.2.1) : 26 ≤ level p := by
  rcases p with ⟨x,y,d⟩
  simp only [legal] at h
  have hd : d=0 ∨ d=1 ∨ d=2 ∨ d=3 := by omega
  rcases hd with rfl|rfl|rfl|rfl <;>
    simp [frontier,inside,box,level,tile,height] at edge ins ⊢ <;>
    (repeat' first | omega | split)

theorem staysNorth (s : symm a) (h : 0 ≤ (orbit a n).2.1)
    (first : ∀ j, 0 < j → j ≤ n → orbit a j ≠ H) :
    ∀ i ≤ n, 0 ≤ (orbit a i).2.1 := by
  induction n with
  | zero =>
    intro i hi
    have eq : i=0 := by omega
    simpa only [eq] using h
  | succ n ih =>
    have prev : 0 ≤ (orbit a n).2.1 := by
      apply Int.le_of_not_gt
      intro down
      obtain ⟨k,lt,le,fix⟩ := crossed down
      have up := ascent (admissible a n) (val a (orbit a n)) down h
      have last := secondFixed (k:=k) (n:=n+1) s
        (fun j j0 jn => first j j0 (by omega)) lt (by omega) fix up
      exact first _ (by omega) (by omega) last
    intro i hi
    by_cases eq : i=n+1
    · exact eq.symm ▸ h
    · exact ih prev (fun j j0 jn => first j j0 (by omega)) i (by omega)

theorem avoid (r : Reach a H) (t : Trip a b H l)
    (covered : ∀ i < l.length, inside (orbit a i)) (blocked : barred a)
    (i : Nat) (bound : i < l.length) (y : 0 ≤ (orbit a i).2.1) :
    ¬ frontier (orbit a i).1 (orbit a i).2.1 := by
  intro edge
  obtain ⟨k,pos,lim,none⟩ := blocked
  have high := highEdge (admissible a i) (covered _ bound) edge
  have prev := staysNorth (atHomeSymmetric r) y
    (fun j j0 jn => (geometry r t).2.1 j j0 (by omega))
  exact none (required (fun j le => covered j (by omega)) prev (by omega) (by omega))

theorem sameRim (r : Reach a H) (t : Trip a b H l)
    (covered : ∀ i < l.length, inside (orbit a i)) (blocked : barred a)
    (initial : clear a) : clear b := by
  intro x y top edge
  have untouched (n : Nat) (h : n ≤ l.length) : hits a x y n = 0 := by
    induction n with
    | zero => rfl
    | succ n ih =>
      have miss : ¬(x=(orbit a n).1 ∧ y=(orbit a n).2.1) := by
        intro m
        apply avoid r t covered blocked n h
        · rw [← m.2];exact top
        · rw [← m.1,← m.2];exact edge
      rw [hits,ite_eq_right miss,ih (by omega)]
  have digits := (geometry r t).2.2 x y
  rw [untouched _ (Nat.le_refl _),Nat.add_zero] at digits
  have reach : Reach b H := by
    have go {d : Board} {z : Pose} {xs} (walk : Trip a d z xs) : Reach d z := by
      induction walk with
      | beginTrip => exact r
      | next _ _ prev => exact .step prev
    exact go t
  rw [Nat.mod_eq_of_lt (smallDigits reach x y), Nat.mod_eq_of_lt (smallDigits r x y)] at digits
  exact digits.trans (initial x y top edge)

inductive Waiting (start : Board) : Board → Prop where
  | base : Waiting start start
  | more {a b : Board} {l : List Pose} : Waiting start a → Reach a H →
      Trip a b H l → (∀ i < l.length, inside (orbit a i)) → barred a → Waiting start b

theorem protectedRim (r : Waiting a b) (init : clear a) : clear b := by
  induction r with
  | base => exact init
  | more _ reach trip insideAll closed prev => exact sameRim reach trip insideAll closed prev

#print axioms protectedRim
end Shield
