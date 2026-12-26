import Detour26

/- Liam Welsh. A changed turn can skip another changed turn. Check only
   the part of the old prefix that is actually used by the new route. -/
namespace Shortcut27
open West Flow Paint Memory Detour26
variable {a b : Board} {z : Pose} {n t : Nat}

/-- Reaching old index n by taking t steps. Each checked replacement
    runs forward in the old order and has no old pose in its interior. -/
inductive Prefix (a b : Board) (z : Pose) : Nat → Nat → Prop
  | start : Prefix a b z 0 0
  | same {j t : Nat} (prior : Prefix a b z j t)
      (turn : left (val b (follow a z j)) ↔ left (val a (follow a z j))) :
      Prefix a b z (j+1) (t+1)
  | bridge {j t k m : Nat} (prior : Prefix a b z j t) (progress : j < k)
      (positive : 0 < m)
      (skip : ∀ i, 0 < i → i < m → ∀ h, follow b (follow a z j) i ≠ follow a z h)
      (endpoint : follow b (follow a z j) m = follow a z k) :
      Prefix a b z k (t+m)

theorem keepPose (r : Prefix a b z n t) : follow b z t = follow a z n := by
  induction r with
  | start => rfl
  | same _ turn ih =>
    rw [follow,follow,ih]
    exact Paint.keep _ turn
  | bridge _ _ _ _ endpoint ih =>
    rw [Detour26.append,ih,endpoint]

/-- Choosing any old minimum gives a certificate against retreat.
    This conclusion does not require inspecting the rest of the new route. -/
theorem noRetreat (r : Prefix a b z n t) :
    ∃ k, radius (follow b z k) ≤ radius (follow a z n) := by
  exact ⟨t, by rw [keepPose r]; exact Int.le_refl _⟩

#print axioms keepPose
#print axioms noRetreat
end Shortcut27
