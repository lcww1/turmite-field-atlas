import TurmiteLean.AlternatingGraph

namespace TurmiteLean.AlternatingGraph
variable {P : Type u} (G : AlternatingGraph P)

/-- Composition convention: first the re-pairing R, then the segment S. -/
def Q (p : P) : P := G.segment.mate (G.repairing.mate p)
def Qinv (p : P) : P := G.repairing.mate (G.segment.mate p)

@[simp] theorem qinv_q (p : P) : G.Qinv (G.Q p) = p := by
  simp [Q, Qinv, G.segment.involutive, G.repairing.involutive]
@[simp] theorem q_qinv (p : P) : G.Q (G.Qinv p) = p := by
  simp [Q, Qinv, G.segment.involutive, G.repairing.involutive]

def productPermutation : Bijection P P := ⟨G.Q, G.Qinv, G.qinv_q, G.q_qinv⟩

theorem q_injective {p q : P} (h : G.Q p = G.Q q) : p = q := by
  have := congrArg G.Qinv h
  simpa using this

def power : Nat → P → P
  | 0, p => p
  | n + 1, p => G.Q (power n p)

@[simp] theorem power_zero (p : P) : G.power 0 p = p := rfl
@[simp] theorem power_succ (n : Nat) (p : P) : G.power (n+1) p = G.Q (G.power n p) := rfl

theorem power_succ_right (n : Nat) (p : P) : G.power (n+1) p = G.power n (G.Q p) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg G.Q ih

theorem power_add (m n : Nat) (p : P) :
    G.power (m+n) p = G.power m (G.power n p) := by
  induction m with
  | zero => simp
  | succ m ih => simpa [Nat.succ_add, power_succ] using congrArg G.Q ih

theorem power_injective (n : Nat) {p q : P} (h : G.power n p = G.power n q) : p = q := by
  induction n with
  | zero => exact h
  | succ n ih => exact ih (G.q_injective h)

/-- Common forward iterates; this avoids any choice of an orbit representative. -/
def Orbit (p q : P) : Prop := ∃ m n, G.power m p = G.power n q

theorem orbit_refl (p : P) : G.Orbit p p := ⟨0, 0, rfl⟩
theorem orbit_symm {p q : P} : G.Orbit p q → G.Orbit q p := by
  rintro ⟨m, n, h⟩
  exact ⟨n, m, h.symm⟩
theorem orbit_trans {p q r : P} : G.Orbit p q → G.Orbit q r → G.Orbit p r := by
  rintro ⟨m, n, h⟩ ⟨k, l, t⟩
  refine ⟨k+m, n+l, ?_⟩
  calc
    G.power (k+m) p = G.power k (G.power m p) := G.power_add _ _ _
    _ = G.power k (G.power n q) := congrArg (G.power k) h
    _ = G.power n (G.power k q) := by rw [← G.power_add, ← G.power_add, Nat.add_comm k n]
    _ = G.power n (G.power l r) := congrArg (G.power n) t
    _ = G.power (n+l) r := (G.power_add _ _ _).symm

theorem orbit_power (p : P) (n : Nat) : G.Orbit p (G.power n p) := ⟨n, 0, rfl⟩
theorem orbit_q (p : P) : G.Orbit p (G.Q p) := G.orbit_power p 1

theorem orbit_iff_forward_or_backward (p q : P) :
    G.Orbit p q ↔ (∃ n, G.power n p = q) ∨ (∃ n, G.power n q = p) := by
  constructor
  · rintro ⟨m, n, h⟩
    cases Nat.le_total n m with
    | inl hle =>
      obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hle
      exact Or.inl ⟨k, G.power_injective n (by simpa [G.power_add] using h)⟩
    | inr hle =>
      obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le hle
      exact Or.inr ⟨k, G.power_injective m (by simpa [G.power_add] using h.symm)⟩
  · intro h
    rcases h with ⟨n, h⟩ | ⟨n, h⟩
    · exact ⟨n, 0, h⟩
    · exact ⟨0, n, h.symm⟩

/-- Q S Q = S, the reflection identity underlying the orbit exchange. -/
theorem q_segment_q (p : P) : G.Q (G.segment.mate (G.Q p)) = G.segment.mate p := by
  simp [Q, G.segment.involutive, G.repairing.involutive]

theorem power_segment_power (n : Nat) (p : P) :
    G.power n (G.segment.mate (G.power n p)) = G.segment.mate p := by
  induction n generalizing p with
  | zero => rfl
  | succ n ih =>
    rw [G.power_succ_right n p, G.power_succ]
    rw [ih, G.q_segment_q]

theorem segment_power_orbit (n : Nat) (p : P) :
    G.Orbit (G.segment.mate p) (G.segment.mate (G.power n p)) :=
  ⟨0, n, (G.power_segment_power n p).symm⟩

theorem orbit_segment {p q : P} (h : G.Orbit p q) :
    G.Orbit (G.segment.mate p) (G.segment.mate q) := by
  obtain ⟨m, n, h⟩ := h
  have a := G.segment_power_orbit m p
  have b := G.segment_power_orbit n q
  rw [h] at a
  exact G.orbit_trans a (G.orbit_symm b)

/-- No power reaches the reflected vertex: induction removes two steps.
The base cases would respectively fix S or R. -/
theorem power_ne_segment (n : Nat) : ∀ p : P, G.power n p ≠ G.segment.mate p := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    intro p h
    cases n with
    | zero => exact G.segment.fixedPointFree p h.symm
    | succ k =>
      cases k with
      | zero => exact G.repairing.fixedPointFree p (G.segment.injective h)
      | succ k =>
        have h' : G.power k (G.Q p) = G.segment.mate (G.Q p) := by
          apply G.q_injective
          rw [← G.power_succ, ← G.power_succ_right, G.q_segment_q]
          exact h
        exact ih k (by omega) (G.Q p) h'

theorem not_orbit_segment (p : P) : ¬ G.Orbit p (G.segment.mate p) := by
  intro h
  rcases (G.orbit_iff_forward_or_backward _ _).mp h with ⟨n, h⟩ | ⟨n, h⟩
  · exact G.power_ne_segment n p h
  · exact G.power_ne_segment n (G.segment.mate p) (by simpa [G.segment.involutive] using h)

theorem repairing_same_exchanged_orbit (p : P) :
    G.Orbit (G.segment.mate p) (G.repairing.mate p) := by
  simpa [Q, G.segment.involutive] using G.orbit_segment (G.orbit_q p)

/-- An explicit action equivalence on vertices of the two orbit classes. -/
def exchangedOrbitBijection (p : P) :
    Bijection {q : P // G.Orbit p q} {q : P // G.Orbit (G.segment.mate p) q} where
  toFun q := ⟨G.segment.mate q.val, G.orbit_segment q.property⟩
  invFun q := ⟨G.segment.mate q.val, by
    simpa [G.segment.involutive] using G.orbit_segment q.property⟩
  left_inv q := by apply Subtype.ext; exact G.segment.involutive q.val
  right_inv q := by apply Subtype.ext; exact G.segment.involutive q.val

theorem connected_power (p : P) (n : Nat) : G.Connected p (G.power n p) := by
  induction n with
  | zero => exact .refl p
  | succ n ih => exact ih.repairing.segment

theorem orbit_connected {p q : P} (h : G.Orbit p q) : G.Connected p q := by
  obtain ⟨m, n, h⟩ := h
  have a := G.connected_power p m
  rw [h] at a
  exact G.connected_trans a (G.connected_symm (G.connected_power q n))

/-- Every finite word in S and R has one of the two orbit normal forms. -/
theorem connected_iff_two_orbits (p q : P) :
    G.Connected p q ↔ G.Orbit p q ∨ G.Orbit (G.segment.mate p) q := by
  constructor
  · intro h
    induction h with
    | refl => exact Or.inl (G.orbit_refl p)
    | @segment q _ ih =>
      rcases ih with h | h
      · exact Or.inr (G.orbit_segment h)
      · exact Or.inl (by simpa [G.segment.involutive] using G.orbit_segment h)
    | @repairing q _ ih =>
      have hq := G.orbit_q q
      have he : G.segment.mate (G.Q q) = G.repairing.mate q := by
        simp [Q, G.segment.involutive]
      rcases ih with h | h
      · exact Or.inr (he ▸ G.orbit_segment (G.orbit_trans h hq))
      · have hs := G.orbit_segment (G.orbit_trans h hq)
        exact Or.inl (by simpa [G.segment.involutive, he] using hs)
  · intro h
    rcases h with h | h
    · exact G.orbit_connected h
    · exact G.connected_trans ((Connected.refl (G := G) p).segment) (G.orbit_connected h)

def orbitSetoid : Setoid P where
  r := G.Orbit
  iseqv := ⟨G.orbit_refl, G.orbit_symm, G.orbit_trans⟩
def OrbitClass := Quotient G.orbitSetoid
def orbitClass (p : P) : G.OrbitClass := Quotient.mk _ p

theorem orbitClass_eq_iff (p q : P) : G.orbitClass p = G.orbitClass q ↔ G.Orbit p q :=
  ⟨fun h => Quotient.exact h, fun h => Quotient.sound (s := G.orbitSetoid) h⟩

def exchangeOrbit : G.OrbitClass → G.OrbitClass :=
  Quotient.lift (fun p => G.orbitClass (G.segment.mate p))
    (fun _ _ h => Quotient.sound (s := G.orbitSetoid) (G.orbit_segment h))

@[simp] theorem exchangeOrbit_class (p : P) :
    G.exchangeOrbit (G.orbitClass p) = G.orbitClass (G.segment.mate p) := rfl

theorem exchangeOrbit_involutive (o : G.OrbitClass) : G.exchangeOrbit (G.exchangeOrbit o) = o := by
  induction o using Quotient.inductionOn with
  | h p =>
    change G.orbitClass (G.segment.mate (G.segment.mate p)) = G.orbitClass p
    rw [G.segment.involutive]

theorem exchangeOrbit_fixedPointFree (o : G.OrbitClass) : G.exchangeOrbit o ≠ o := by
  induction o using Quotient.inductionOn with
  | h p =>
    intro h
    exact G.not_orbit_segment p ((G.orbitClass_eq_iff _ _).mp h.symm)

def orbitComponent : G.OrbitClass → G.Component :=
  Quotient.lift G.component (fun _ _ h => Quotient.sound (s := G.componentSetoid) (G.orbit_connected h))

/-- Exact enumeration of the orbit classes in a component, with distinctness. -/
theorem component_exactly_two_orbits (p : P) :
    G.orbitClass p ≠ G.orbitClass (G.segment.mate p) ∧
    ∀ o : G.OrbitClass, G.orbitComponent o = G.component p ↔
      o = G.orbitClass p ∨ o = G.orbitClass (G.segment.mate p) := by
  constructor
  · intro h
    exact G.not_orbit_segment p ((G.orbitClass_eq_iff _ _).mp h)
  · intro o
    induction o using Quotient.inductionOn with
    | h q =>
      change G.component q = G.component p ↔ _
      rw [G.component_eq_iff]
      constructor
      · intro h
        rcases (G.connected_iff_two_orbits p q).mp (G.connected_symm h) with h | h
        · exact Or.inl ((G.orbitClass_eq_iff _ _).mpr (G.orbit_symm h))
        · exact Or.inr ((G.orbitClass_eq_iff _ _).mpr (G.orbit_symm h))
      · intro h
        rcases h with h | h
        · exact G.orbit_connected ((G.orbitClass_eq_iff _ _).mp h)
        · exact G.connected_symm ((G.connected_iff_two_orbits p q).mpr
            (Or.inr (G.orbit_symm ((G.orbitClass_eq_iff _ _).mp h))))

/-- Every component has a two-element fiber under the orbit-to-component map. -/
noncomputable def componentOrbitFiberBijection (p : P) :
    Bijection Bool {o : G.OrbitClass // G.orbitComponent o = G.component p} := by
  classical
  have neq := (G.component_exactly_two_orbits p).1
  refine {
    toFun := fun b => ⟨if b then G.orbitClass (G.segment.mate p) else G.orbitClass p, ?_⟩
    invFun := fun o => if o.val = G.orbitClass p then false else true
    left_inv := ?_
    right_inv := ?_ }
  · cases b
    · rfl
    · exact ((G.component_exactly_two_orbits p).2 _).mpr (Or.inr rfl)
  · intro b
    cases b <;> simp [Ne.symm neq]
  · intro o
    apply Subtype.ext
    rcases (G.component_exactly_two_orbits p).2 o.val |>.mp o.property with h | h
    · simp [h]
    · simp [h, Ne.symm neq]

/-- S acts as a perfect matching on the set of Q-orbits itself. -/
def orbitMatching : PerfectMatching G.OrbitClass :=
  ⟨G.exchangeOrbit, G.exchangeOrbit_involutive, G.exchangeOrbit_fixedPointFree⟩

/-- Literal unordered pairs {O,S(O)}, represented as undirected matching edges. -/
def OrbitPair := G.orbitMatching.Edge
def orbitPair (o : G.OrbitClass) : G.OrbitPair := G.orbitMatching.edge o
def PairContains (pair : G.OrbitPair) (o : G.OrbitClass) : Prop := G.orbitPair o = pair

theorem orbitPair_members (o t : G.OrbitClass) :
    G.PairContains (G.orbitPair o) t ↔ t = o ∨ t = G.exchangeOrbit o := by
  change G.orbitMatching.edge t = G.orbitMatching.edge o ↔ _
  rw [G.orbitMatching.edge_eq_iff]
  change (t = o ∨ G.exchangeOrbit t = o) ↔ _
  constructor
  · intro h
    rcases h with h | h
    · exact Or.inl h
    · exact Or.inr (by simpa [G.exchangeOrbit_involutive] using congrArg G.exchangeOrbit h)
  · intro h
    rcases h with h | h
    · exact Or.inl h
    · exact Or.inr (by rw [h, G.exchangeOrbit_involutive])

theorem orbitPair_exactly_two (pair : G.OrbitPair) :
    ∃ o, o ≠ G.exchangeOrbit o ∧
      ∀ t, G.PairContains pair t ↔ t = o ∨ t = G.exchangeOrbit o := by
  induction pair using Quotient.inductionOn with
  | h o =>
    exact ⟨o, fun h => G.exchangeOrbit_fixedPointFree o h.symm, G.orbitPair_members o⟩

theorem exchangeOrbit_component (o : G.OrbitClass) :
    G.orbitComponent (G.exchangeOrbit o) = G.orbitComponent o := by
  induction o using Quotient.inductionOn with
  | h p =>
    apply (G.component_eq_iff _ _).mpr
    exact G.connected_symm ((Connected.refl (G := G) p).segment)

def pairComponent : G.OrbitPair → G.Component :=
  Quotient.lift G.orbitComponent (by
    intro o t h
    rcases h with h | h
    · exact congrArg G.orbitComponent h
    · exact (G.exchangeOrbit_component o).symm.trans (congrArg G.orbitComponent h))

def componentPair : G.Component → G.OrbitPair :=
  Quotient.lift (fun p => G.orbitPair (G.orbitClass p)) (by
    intro p q h
    rcases (G.connected_iff_two_orbits p q).mp h with h | h
    · exact congrArg G.orbitPair ((G.orbitClass_eq_iff _ _).mpr h)
    · apply (G.orbitMatching.edge_eq_iff _ _).mpr
      exact Or.inr ((G.orbitClass_eq_iff _ _).mpr h))

/-- Principal correspondence: components ↔ unordered S-exchanged pairs of Q-orbits. -/
def componentOrbitPairBijection : Bijection G.Component G.OrbitPair where
  toFun := G.componentPair
  invFun := G.pairComponent
  left_inv c := by
    induction c using Quotient.inductionOn with
    | h p => rfl
  right_inv pair := by
    induction pair using Quotient.inductionOn with
    | h o =>
      induction o using Quotient.inductionOn with
      | h p => rfl

theorem shared_edge_two_singletons (p : P) (h : G.segment.mate p = G.repairing.mate p) :
    G.Q p = p ∧ G.Q (G.segment.mate p) = G.segment.mate p ∧
    (∀ q, G.Connected p q ↔ q = p ∨ q = G.segment.mate p) ∧
    (∀ q, G.Orbit p q ↔ q = p) := by
  have hp : G.Q p = p := by simp [Q, ← h, G.segment.involutive]
  have hs : G.Q (G.segment.mate p) = G.segment.mate p := by
    simp [Q, h, G.repairing.involutive]
  have powfix : ∀ a : P, G.Q a = a → ∀ n, G.power n a = a := by
    intro a ha n
    induction n with
    | zero => rfl
    | succ n ih => simp [ih, ha]
  have orbfix : ∀ a : P, G.Q a = a → ∀ q, G.Orbit a q ↔ q = a := by
    intro a ha q
    constructor
    · rintro ⟨m, n, ht⟩
      apply G.power_injective n
      rw [powfix a ha n, ← ht, powfix a ha m]
    · intro ht
      subst q
      exact G.orbit_refl a
  refine ⟨hp, hs, ?_, orbfix p hp⟩
  intro q
  rw [G.connected_iff_two_orbits, orbfix p hp q, orbfix (G.segment.mate p) hs q]

end TurmiteLean.AlternatingGraph
