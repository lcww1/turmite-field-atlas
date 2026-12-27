import Forward

/- All deadlines are one-based after the opening write. N+1 means
   no hit in the next N writes. Prefixes exclude the target itself. -/
namespace Span44
open Survival
variable {α : Type}

def deadline (d : α → Nat) (bound : Nat) (xs : List α) :=
  xs.foldl (fun r x => min r (d x)) bound

/-- Emit the current minimum before consuming the departure at x. -/
def scan (d : α → Nat) (b : Nat) : List α → List Nat
  | [] => []
  | x :: xs => b :: scan d (min b (d x)) xs

theorem greater {k b : Nat} {d : α → Nat} {xs : List α} :
    k < deadline d b xs ↔ k < b ∧ ∀ z ∈ xs, k < d z := by
  induction xs generalizing b with
  | nil => simp [deadline]
  | cons x xs ih =>
    change (k < deadline d (min b (d x)) xs) ↔ _
    rw [ih]
    simp [Nat.lt_min, and_assoc]

theorem split (d : α → Nat) (b : Nat) (xs ys : List α) :
    deadline d b (xs ++ ys) = deadline d (deadline d b xs) ys := by
  simp [deadline]

theorem nested (d : α → Nat) (b : Nat) (xs ys : List α) :
    deadline d b (xs ++ ys) ≤ deadline d b xs := by
  rw [split]
  exact Nat.le_of_not_gt (fun h => Nat.lt_irrefl _ (greater.mp h).1)

/-- Read the forecast for the next pose after a common stem and any
    initial segment of the new loop. No minimum is re-computed. -/
theorem entry (d : α → Nat) (b : Nat) (stem xs : List α) (z : α) (ys : List α) :
    (scan d (deadline d b stem) (xs ++ z :: ys))[xs.length]? =
       some (deadline d b (stem ++ xs)) := by
  rw [split]
  generalize deadline d b stem = r
  induction xs generalizing r with
  | nil => simp [scan,deadline]
  | cons x xs ih =>
    simp [scan,ih,deadline]

variable {F : Nat → α → α} {D : Nat → α → Prop} {home z : α}
    {d : α → Nat} {N : Nat} {xs : List α}

/-- Local step information. A hit redirects the exit down a return
    path that omits the target. The time label gives the first hit. -/
structure Valid (F : Nat → α → α) (D : Nat → α → Prop) (d : α → Nat)
    (N : Nat) (home z : α) (xs : List α) : Prop where
  path : Path (F 0) home xs z
  absent : z ∉ xs
  stay : ∀ i < N, ∀ a ∈ xs, ¬ D i a → F (i+1) a = F i a
  cut : ∀ i < N, ∀ a ∈ xs, D i a → Redirect (F (i+1)) home z a
  first : ∀ a ∈ xs, ∀ k ≤ N, k < d a ↔ ∀ i < k, ¬ D i a

def Live (F : Nat → α → α) (home z : α) (k : Nat) :=
  ∀ j ≤ k, Reaches (F j) home z

theorem exactTime (v : Valid F D d N home z xs) {k : Nat} (hk : k ≤ N) :
    Live F home z k ↔ k < deadline d (N+1) xs := by
  unfold Live
  rw [forwardCriterion (n := k) (D := D) v.path v.absent
    (fun i hi => v.stay i (by omega)) (fun i hi => v.cut i (by omega)), greater]
  constructor
  · intro ok
    exact ⟨by omega, fun a ha => (v.first a ha k hk).mpr (fun i hi => ok i hi a ha)⟩
  · intro h i hi a ha
    exact (v.first a ha k hk).mp (h.2 a ha) i hi

theorem firstLoss (v : Valid F D d N home z xs) {m : Nat} (hm : m < N)
    (hit : deadline d (N+1) xs = m+1) :
    Live F home z m ∧ ¬ Reaches (F (m+1)) home z := by
  have h := (exactTime v (Nat.le_of_lt hm)).mpr (by omega)
  refine ⟨h,fun live => ?_⟩
  have l : Live F home z (m+1) := by
    intro j hj
    by_cases e : j = m+1
    · exact e.symm ▸ live
    · exact h j (by omega)
  have bad := (exactTime v hm).mp l
  omega

/-- If a later pose on the inserted loop has survived continuously, all
    earlier poses with the same local step guarantees have survived too. -/
theorem prefixSurvives {y : α} {ys : List α} {k : Nat} (hk : k ≤ N)
    (u : Valid F D d N home y xs)
    (v : Valid F D d N home z (xs ++ y :: ys)) :
    Live F home z k → Live F home y k := by
  rw [exactTime v hk,exactTime u hk]
  exact fun h => Nat.lt_of_lt_of_le h (nested _ _ _ _)

#print axioms entry
#print axioms firstLoss
#print axioms prefixSurvives
end Span44
