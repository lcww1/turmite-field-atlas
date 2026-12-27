import Barrier45

/- For the actual board, separate routes using the paid entry at the
   opposite of the cut from all routes which avoid that one paid edge.
   No model of physical time, ties or turn consistency is required. -/
namespace Barrier45
variable {V : Type} {g : TurnGraph V} {goal : V → Prop} {gate v : V} {n : Nat}

/-- The specified alternative edge may not be used. The normal edge
    from the same pose remains available. -/
inductive Bypass (g : TurnGraph V) (goal : V → Prop) (gate : V) : V → Nat → Prop where
  | stop {x} : goal x → Bypass g goal gate x 0
  | normal {x k} : Bypass g goal gate (g.follow x) k → Bypass g goal gate x k
  | alternate {x k} : x ≠ gate → Bypass g goal gate (g.other x) k →
      Bypass g goal gate x (g.price x + k)

theorem Bypass.route (b : Bypass g goal gate v n) : Route g goal v n := by
  induction b with
  | stop h => exact .stop h
  | normal _ ih => exact .normal ih
  | alternate _ _ ih => exact .alternate ih

theorem splitAt (gate : V) (r : Route g goal v n) :
    Bypass g goal gate v n ∨
    ∃ k, Route g (fun x => x = gate) v k ∧ k + g.price gate ≤ n := by
  induction r with
  | stop h => exact .inl (.stop h)
  | normal _ ih =>
    rcases ih with b|⟨k,rk,hk⟩
    · exact .inl (.normal b)
    · exact .inr ⟨k,.normal rk,hk⟩
  | @alternate x k _ ih =>
    by_cases h : x = gate
    · subst x
      exact .inr ⟨0,.stop rfl,by omega⟩
    rcases ih with b|⟨i,ri,hi⟩
    · exact .inl (.alternate h b)
    · exact .inr ⟨g.price x + i,.alternate ri,by omega⟩

theorem viaGate (land : Route g goal (g.other gate) 0)
    (r : Route g (fun x => x = gate) v n) :
    Route g goal v (n + g.price gate) := by
  induction r with
  | @stop x h =>
    change x = gate at h
    subst x
    simpa using Route.alternate (x := gate) land
  | normal _ ih => exact .normal ih
  | alternate _ ih => rw [Nat.add_assoc]; exact .alternate ih

def Least (p : Nat → Prop) (n : Nat) : Prop := p n ∧ ∀ k, p k → n ≤ k

/-- Exact price, assuming both the bypass and a route to the gate exist. -/
theorem priceFormula {a b : Nat} (land : Route g goal (g.other gate) 0)
    (approach : Least (Route g (fun x => x = gate) v) a)
    (bypass : Least (Bypass g goal gate v) b) :
    Least (Route g goal v) (min b (a + g.price gate)) := by
  constructor
  · by_cases h : b ≤ a + g.price gate
    · rw [show min b (a + g.price gate) = b by omega]
      exact bypass.1.route
    · rw [show min b (a + g.price gate) = a + g.price gate by omega]
      exact viaGate land approach.1
  · intro n r
    rcases splitAt gate r with skip|⟨k,rk,hk⟩
    · have := bypass.2 n skip
      omega
    · have := approach.2 k rk
      omega

theorem higher {a b restored : Nat} :
    restored < min b (a + g.price gate) ↔
      restored < b ∧ restored < a + g.price gate := by omega

#print axioms priceFormula
#print axioms higher
end Barrier45
