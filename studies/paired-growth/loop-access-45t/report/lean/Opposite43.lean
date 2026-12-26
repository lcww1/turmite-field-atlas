import Fold43
/- The protected path from a second seam input cannot be reached by
   home. For a closed upper loop the alternative proof splices that loop
   into the original prefix. The lattice hypotheses are supplied. -/
namespace Route43
variable {V : Type} {top : V → Bool} {h : V}

-- The chain starts at a second entrance. Every tail before the tip
-- retains its old successor. No condition is made on the tip's turn.
inductive Protected (top : V → Bool) (h input : V) (f : V → V)
    (safe : V → Prop) : V → Prop where
  | start : top input = true → input ≠ h → Protected top h input f safe input
  | link (v : V) : Protected top h input f safe v → safe v → f v ≠ h →
      top (f v) = true → Protected top h input f safe (f v)

theorem otherBlocked {r g f : V → V} {safe : V → Prop} {a u : V}
    (geom : Geometry top h r g) (reflection : ∀ v, r (r v) = v)
    (untouched : ∀ v, safe v → g v = f v)
    (entry : ∀ v, top v = true → g v ≠ u)
    (chain : Protected top h u f safe a) : ¬Hits g a h := by
  have inj : ∀ v w, g v = g w → v = w := by
    intro v w e
    have eq : r v = r w := by rw [← geom.reflect v, ← geom.reflect w, e]
    exact (reflection v).symm.trans ((congrArg r eq).trans (reflection w))
  have prev {v : V} (ne : v ≠ h) (p : Seen (clip top h g) h v) :
      ∃ w, Seen (clip top h g) h w ∧ g w = v := by
    cases p with
    | start => exact False.elim (ne rfl)
    | next w hw =>
      refine ⟨w,hw,?_⟩
      unfold clip at *
      split
      · rfl
      next q => exact False.elim (ne (ite_eq_right q))
  have main : top a = true ∧ ¬Seen (clip top h g) h a := by
    induction chain with
    | start upper ne =>
      refine ⟨upper,?_⟩
      intro q
      obtain ⟨w,hw,e⟩ := prev ne q
      exact entry w (stays top h g geom.home hw) e
    | link v _ guard ne upper ih =>
      refine ⟨upper,?_⟩
      intro q
      obtain ⟨w,hw,e⟩ := prev ne q
      have eq := inj w v (e.trans (untouched v guard).symm)
      exact ih.2 (eq ▸ hw)
  intro hit
  exact main.2 (seenHits.mpr ((fold geom main.1).mp hit))

-- The old prefix or loop may be followed up to the first encounter
-- of its endpoint. Extra visits after that are irrelevant.
inductive Segment (f : V → V) (safe : V → Prop) (t : V) : V → Prop where
  | done : Segment f safe t t
  | step (u : V) : safe u → Segment f safe t (f u) → Segment f safe t u

theorem preserve {f g : V → V} {safe : V → Prop} {x t : V}
    (same : ∀ v, safe v → g v = f v) (p : Segment f safe t x) : Hits g t x := by
  induction p with
  | done => exact .done
  | step v hv _ ih => exact .step v (by rw [same v hv]; exact ih)

theorem otherReached {f g : V → V} {safe : V → Prop} {A a : V}
    (same : ∀ v, safe v → g v = f v)
    (lead : Segment f safe A h)
    (swapped : g A = f a)
    (loop : Segment f safe a (f a)) : Hits g a h := by
  apply appendHits (preserve same lead)
  exact .step A (by rw [swapped]; exact preserve same loop)

#print axioms otherBlocked
#print axioms otherReached
end Route43
