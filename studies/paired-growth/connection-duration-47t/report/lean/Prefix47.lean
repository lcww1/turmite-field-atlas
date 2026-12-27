import Forward

/- Liam Welsh (lcww1). Update a finite path at a swap of two exits.
   The lists are departure poses. The oracle supplies paths under the OLD
   map and verifies that unmarked departures keep their successors. -/
namespace Prefix47
open Survival

variable {α : Type} {f g : α → α} {H Z : α}

inductive Update (H Z : α) (f g : α → α) :
    List α → Option (List α) → Prop
  | off {P} (ok : SameOn f g P) : Update H Z f g P (some P)
  | shorter {L b X q R} (lead : Path f H L b) (middle : Path f (f b) X q)
      (endPath : Path f (f q) R Z) (stable : SameOn f g (L ++ R))
      (swap : g b = f q) :
      Update H Z f g (L ++ b :: (X ++ q :: R)) (some (L ++ b :: R))
  | insert {L b R q D} (lead : Path f H L b) (endPath : Path f (f b) R Z)
      (loop : Path f (f q) D q) (stable : SameOn f g (L ++ D ++ R))
      (swap : g b = f q) (back : g q = f b) :
      Update H Z f g (L ++ b :: R) (some (L ++ b :: (D ++ q :: R)))
  | cut {L b R q D} (lead : Path f H L b) (endPath : Path f (f b) R Z)
      (bypass : Path f (f q) D H) (stable : SameOn f g (L ++ D))
      (swap : g b = f q) (miss : Z ∉ L ++ b :: D) :
      Update H Z f g (L ++ b :: R) none

theorem sound {P : List α} {res : Option (List α)} (pre : Path f H P Z)
    (u : Update H Z f g P res) :
    match res with
    | some A => Path g H A Z
    | none => ¬ Reaches g H Z := by
  cases u with
  | off ok => exact keep pre ok
  | shorter lead _ tail stable swap =>
    simp only [SameOn,List.mem_append] at stable
    refine concat (keep lead (fun a ha => stable a (.inl ha))) (Path.step ?_)
    rw [swap]
    exact keep tail (fun a ha => stable a (.inr ha))
  | insert lead tail loop stable swap back =>
    simp only [SameOn,List.mem_append] at stable
    refine concat (keep lead (fun a ha => stable a (.inl (.inl ha)))) (Path.step ?_)
    rw [swap]
    refine concat (keep loop (fun a ha => stable a (.inl (.inr ha)))) (Path.step ?_)
    rw [back]
    exact keep tail (fun a ha => stable a (.inr ha))
  | cut lead _ bypass stable swap miss =>
    simp only [SameOn,List.mem_append] at stable
    refine misses (concat (keep lead (fun a ha => stable a (.inl ha))) (Path.step ?_)) ?_ miss
    · rw [swap]
      exact keep bypass (fun a ha => stable a (.inr ha))
    · simp

/-- Successive pairs of maps cover individual writes, including those that
    never touch the path. The final write has the only negative certificate. -/
inductive Run (H Z : α) (F : Nat → α → α) : Nat → List α → Nat → Prop
  | last {i P} (u : Update H Z (F i) (F (i+1)) P none) : Run H Z F i P (i+1)
  | more {i P Q n} (u : Update H Z (F i) (F (i+1)) P (some Q))
      (tail : Run H Z F (i+1) Q n) : Run H Z F i P n

theorem firstLoss {P : List α} {F : Nat → α → α} {i n : Nat} (run : Run H Z F i P n)
    (init : Path (F i) H P Z) :
    (∀ k, i ≤ k → k < n → Reaches (F k) H Z) ∧ ¬ Reaches (F n) H Z := by
  induction run with
  | @last i P u =>
    refine ⟨?_,sound init u⟩
    intro k lo hi
    have eq : k = i := by omega
    subst k
    exact ⟨_,init⟩
  | @more i P Q n u _ ih =>
    obtain ⟨later,final⟩ := ih (sound init u)
    refine ⟨?_,final⟩
    intro k lo hi
    by_cases eq : k = i
    · subst k
      exact ⟨_,init⟩
    · exact later k (by omega) hi

#print axioms firstLoss
end Prefix47
