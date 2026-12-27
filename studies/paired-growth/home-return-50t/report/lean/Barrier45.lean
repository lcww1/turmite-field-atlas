import Std

/- Does a larger detached orbit cost more to reach?
   Costs here are defined on a fixed turn graph. A route may choose either
   turn on each departure, independently of its previous visits. -/
namespace Barrier45

structure TurnGraph (V : Type) where
  follow : V → V
  other : V → V
  price : V → Nat
  positive : ∀ v, 0 < price v

variable {V : Type} {R A : TurnGraph V} {old enlarged : V → Prop}
  {v : V} {n extra : Nat}

/-- A finite route to any old pose, with its exact total cost. -/
inductive Route (g : TurnGraph V) (goal : V → Prop) : V → Nat → Prop where
  | stop {x} : goal x → Route g goal x 0
  | normal {x k} : Route g goal (g.follow x) k → Route g goal x k
  | alternate {x k} : Route g goal (g.other x) k → Route g goal x (g.price x + k)

/-- A free incoming edge cannot enter a closed permutation orbit from outside. -/
theorem paid (closed : ∀ x, old (R.follow x) → old x)
    (r : Route R old v n) (outside : ¬old v) : 0 < n := by
  induction r with
  | stop h => contradiction
  | normal _ ih => exact ih (fun h => outside (closed _ h))
  | @alternate x k _ _ => have := R.positive x; omega

/-- Conditions checked on an eligible pair. R is the restored copy and A
    the actual board. At an altered departure outside the enlarged orbit
    the new alternate turn enters it. -/
structure Pair (R A : TurnGraph V) (old enlarged : V → Prop) (extra : Nat) : Prop where
  subset : ∀ x, old x → enlarged x
  closed : ∀ x, old (R.follow x) → old x
  inside : ∀ x, enlarged x → Route A old x 0
  boundary : ∀ x, ¬ enlarged x →
    (A.follow x = R.follow x ∧ A.other x = R.other x ∧ A.price x = R.price x) ∨
    (enlarged (A.other x) ∧ A.price x ≤ 1 + extra)

/-- Starting at any pose, follow the old route until it reaches the larger
    orbit, or a changed exit. In the latter case the restored route still
    owes at least one paid move. Spend it on entry instead. -/
theorem transport (p : Pair R A old enlarged extra) (r : Route R old v n) :
    ∃ m, m ≤ n + extra ∧ Route A old v m := by
  induction r with
  | stop h => exact ⟨0,Nat.zero_le _,.stop h⟩
  | @normal x k rest ih =>
    by_cases inside : enlarged x
    · exact ⟨0,Nat.zero_le _,p.inside x inside⟩
    rcases p.boundary x inside with ⟨f,_,_⟩|⟨land,cost⟩
    · obtain ⟨m,hm,path⟩ := ih
      exact ⟨m,hm,.normal (f.symm ▸ path)⟩
    · have debt := paid p.closed (Route.normal rest : Route R old x k)
        (fun h => inside (p.subset x h))
      exact ⟨_,by omega,.alternate (p.inside _ land)⟩
  | @alternate x k rest ih =>
    by_cases inside : enlarged x
    · exact ⟨0,Nat.zero_le _,p.inside x inside⟩
    rcases p.boundary x inside with ⟨_,g,c⟩|⟨land,cost⟩
    · obtain ⟨m,hm,path⟩ := ih
      exact ⟨A.price x + m,by omega,.alternate (g.symm ▸ path)⟩
    · have := R.positive x
      exact ⟨A.price x + 0,by omega,.alternate (p.inside _ land)⟩

/-- With unit deviation prices there is no increase in the minimum cost
    of access to an original pose. -/
theorem noIncrease (p : Pair R A old enlarged 0)
    (r : Route R old v n) : ∃ m, m ≤ n ∧ Route A old v m := by
  simpa using transport p r

#print axioms transport
#print axioms noIncrease
end Barrier45
