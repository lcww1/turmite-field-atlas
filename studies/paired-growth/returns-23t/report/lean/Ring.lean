import Std
namespace Ring
variable {α : Type} {a b : Nat} {route loop : Nat → α} {next : α → α}

/-- The exit is at offset zero. The first landing on the ring is at a+1.
    Up to b every intervening turn agrees with the original ring. -/
theorem follow (_before : a < b) (enter : route 1 = loop (a+1))
    (trip : ∀ i, 1 ≤ i → i ≤ b-a → route (i+1) = next (route i))
    (same : ∀ j, a < j → j < b → next (loop j) = loop (j+1))
    {i : Nat} (positive : 1 ≤ i) (upper : i ≤ b-a) :
    route i = loop (a+i) := by
  induction i with
  | zero => omega
  | succ i ih =>
    by_cases z : i = 0
    · subst i
      exact enter
    rw [trip i (by omega) (by omega), ih (by omega) (by omega)]
    exact same _ (by omega) (by omega)

/-- The first changed exit ends the segment. This needs no conditions on
    the other turns beyond b. -/
theorem firstReturn (inside : α → Prop) (before : a < b)
    (enter : route 1 = loop (a+1))
    (trip : ∀ i, 1 ≤ i → i ≤ b-a → route (i+1) = next (route i))
    (same : ∀ j, a < j → j < b → next (loop j) = loop (j+1))
    (external : ∀ j, a < j → j ≤ b → ¬ inside (loop j))
    (back : inside (next (loop b))) :
    (∀ i, 1 ≤ i → i ≤ b-a → ¬ inside (route i)) ∧ inside (route (b-a+1)) := by
  have go := @follow α a b route loop next before enter trip same
  constructor
  · intro i h k
    rw [go h k]
    exact external _ (by omega) (by omega)
  · rw [trip (b-a) (by omega) (by omega), go (by omega) (by omega),
        Nat.add_sub_of_le (by omega : a ≤ b)]
    exact back

/-- In the measured ordering, an intervening upper cut is before the
    midpoint. Otherwise the segment ends at the mirror of the start. -/
def CutOrder (a b : Nat) : Prop := b < 386 ∨ b = 771-a

/-- Only three of the 95 group starts lie before slot 11. If the lower
    leader (slot 761) is reached on the first segment then the forced
    turn off the reference path occurs at offset 1, 5 or 9. -/
theorem lowerCut (order : CutOrder a b) (starts : a = 1 ∨ a = 5 ∨ a = 9 ∨ 11 ≤ a)
    (lower : 761 ≤ b) :
    (a = 1 ∧ b-761 = 9) ∨ (a = 5 ∧ b-761 = 5) ∨ (a = 9 ∧ b-761 = 1) := by
  unfold CutOrder at order
  omega

/-- Slot 13 is the upper leader and slot 20 the marker. For a segment
    starting at one of the three nearest groups a cut at 6 or 14 can
    prevent the predicted marker arrival. -/
theorem shortList (start : a = 5 ∨ a = 9 ∨ a = 17) (before : a < b)
    (cases : b = 6 ∨ b = 14 ∨ b = 771-a) :
    (b < 20 ∧ (b-a = 1 ∨ b-a = 5 ∨ b-a = 9)) ∨
    (291 ≤ b ∧ (291-a = 286 ∨ 291-a = 282 ∨ 291-a = 274)) := by
  omega
#print axioms follow
#print axioms firstReturn
#print axioms lowerCut
#print axioms shortList
end Ring
