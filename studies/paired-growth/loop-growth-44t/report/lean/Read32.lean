import Last32

/- First change from a single snapshot. The heads on a completing
   return form a simple path. At any cell shared with the certificate
   there can be only one such departure, since the other legal heading
   is already on the certificate. -/
namespace Read32
open West Flow Paint Survival Cycles32 Stable32 Physical32 Last32

variable {B : Nat → Board} {head : Nat → Pose} {n i : Nat}
         {xs : List Pose} {t : Pose}

def contact (b : Board) (xs : List Pose) (p : Pose) : Prop :=
  ∃ z ∈ xs, legal z ∧ same z p ∧ (val b z = 0 ∨ val b z = 4)

theorem physicalRead {a b : Board} {p : Pose} (m : Later t a p b) :
    legal p ∧ b = update a p := by
  cases m with
  | step r tr _ _ _ => exact ⟨(colours (Earlier.realAt r tr)).1,rfl⟩

theorem test
    (moves : ∀ j < n, Later t (B j) (head j) (B (j+1)))
    (once : ∀ j < n, ∀ k < j, head j ≠ head k)
    (off : ∀ j < n, head j ∉ xs) (hi : i < n) :
    (∃ z ∈ xs, edits B head i z) ↔ contact (B 0) xs (head i) := by
  have read : ∀ z ∈ xs, legal z → same z (head i) →
      val (B i) (head i) = val (B 0) z := by
    intro z mem law eq
    have diff : ∀ j < n, z ≠ head j := by
      intro j hj same0
      exact off j hj (same0 ▸ mem)
    have keepVal : ∀ k ≤ i, val (B k) z = val (B 0) z := by
      intro k
      induction k with
      | zero => exact fun _ => rfl
      | succ k ih =>
        intro hk
        have ki : k < i := hk
        have kn := Nat.lt_trans ki hi
        obtain ⟨ok,w⟩ := physicalRead (moves k kn)
        have out : ¬same z (head k) := by
          intro atK
          exact once i hi k ki (triple law (physicalRead (moves i hi)).1 ok
            eq atK (diff i hi) (diff k kn))
        rw [w,away _ out,ih (Nat.le_of_lt ki)]
    exact (atCell eq).symm.trans (keepVal i (Nat.le_refl i))
  constructor
  · rintro ⟨z,m,l,e,r⟩
    exact ⟨z,m,l,e,by rwa [← read z m l e]⟩
  · rintro ⟨z,m,l,e,r⟩
    exact ⟨z,m,l,e,by rwa [read z m l e]⟩

/-- For each prefix ending before or at home, an exact test using only
    the initial board and the remaining frozen itinerary. The first
    matching index is exactly the first change of membership. -/
theorem firstChange (ne : t ≠ H)
    (start : Reach (B 0) (head 0))
    (moves : ∀ i < n, Later t (B i) (head i) (B (i+1)))
    (absent : ∀ i < n, t ≠ head i)
    (cert : Certificate (G (B 0)) H t xs)
    (short : H ∉ xs.tail)
    (once : ∀ j < n, ∀ k < j, head j ≠ head k)
    (off : ∀ j < n, head j ∉ xs)
    (k : Nat) (hk : k ≤ n) :
    (∀ j ≤ k, Reaches (G (B j)) H t ↔ Reaches (G (B 0)) H t) ↔
      (∀ i < k, ¬contact (B 0) xs (head i)) := by
  rw [(lastChange (n:=k) ne start (fun i h => moves i (Nat.lt_of_lt_of_le h hk))
    (fun i h => absent i (Nat.lt_of_lt_of_le h hk)) cert short).1]
  constructor
  · intro hold i hi hit
    obtain ⟨z,m,e⟩ := (test moves once off (Nat.lt_of_lt_of_le hi hk)).mpr hit
    exact hold i hi z m e
  · intro hold i hi z m e
    exact hold i hi ((test moves once off (Nat.lt_of_lt_of_le hi hk)).mp ⟨z,m,e⟩)

#print axioms firstChange
end Read32
