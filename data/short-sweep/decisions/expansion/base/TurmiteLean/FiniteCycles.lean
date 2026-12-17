import TurmiteLean.OrbitCorrespondence

namespace TurmiteLean

/-- A finite carrier cannot support an injective infinite sequence. -/
theorem finite_sequence_repeats {P : Type u} (finite : FinitePorts P) (f : Nat → P) :
    ∃ i j, i < j ∧ f i = f j := by
  classical
  obtain ⟨ports, covers⟩ := finite
  apply Classical.byContradiction
  intro h
  have hinj : ∀ i j, f i = f j → i = j := by
    intro i j he
    by_cases hij : i < j
    · exact False.elim (h ⟨i, j, hij, he⟩)
    by_cases hji : j < i
    · exact False.elim (h ⟨j, i, hji, he.symm⟩)
    omega
  have nd : ((List.range (ports.length + 1)).map f).Nodup :=
    List.Pairwise.map f (fun i j hne he => hne (hinj i j he)) List.nodup_range
  have bound := nd.length_le_of_subset (l₂ := ports) (by
    intro p _
    exact covers p)
  simp only [List.length_map, List.length_range] at bound
  omega

theorem exists_least_nat (pred : Nat → Prop) (hex : ∃ n, pred n) :
    ∃ n, pred n ∧ ∀ m, m < n → ¬ pred m := by
  classical
  have aux : ∀ n, pred n → ∃ k, pred k ∧ ∀ m, m < k → ¬ pred m := by
    intro n
    induction n using Nat.strongRecOn with
    | ind n ih =>
      intro hn
      by_cases h : ∃ m, m < n ∧ pred m
      · obtain ⟨m, hmn, hm⟩ := h
        exact ih m hmn hm
      · exact ⟨n, hn, fun m hmn hm => h ⟨m, hmn, hm⟩⟩
  obtain ⟨n, hn⟩ := hex
  exact aux n hn

namespace AlternatingGraph
variable {P : Type u} (G : AlternatingGraph P)

theorem exists_positive_period (finite : FinitePorts P) (p : P) :
    ∃ n, 0 < n ∧ G.power n p = p := by
  obtain ⟨i, j, hij, he⟩ := finite_sequence_repeats finite (fun n => G.power n p)
  obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le (Nat.le_of_lt hij)
  refine ⟨k, by omega, ?_⟩
  apply G.power_injective i
  simpa [hk, G.power_add] using he.symm

theorem exists_minimal_period (finite : FinitePorts P) (p : P) :
    ∃ l, (0 < l ∧ G.power l p = p) ∧
      ∀ m, m < l → ¬ (0 < m ∧ G.power m p = p) :=
  exists_least_nat (fun n => 0 < n ∧ G.power n p = p) (G.exists_positive_period finite p)

theorem power_mul_period {p : P} {l : Nat} (hp : G.power l p = p) (n : Nat) :
    G.power (l*n) p = p := by
  induction n with
  | zero => rfl
  | succ n ih => rw [Nat.mul_succ, G.power_add, hp, ih]

theorem power_mod_period {p : P} {l : Nat} (hp : G.power l p = p) (n : Nat) :
    G.power n p = G.power (n % l) p := by
  calc
    G.power n p = G.power (n % l + l*(n/l)) p := by rw [Nat.mod_add_div]
    _ = G.power (n % l) (G.power (l*(n/l)) p) := G.power_add _ _ _
    _ = G.power (n % l) p := by rw [G.power_mul_period hp]

/-- On a finite periodic orbit, common forward iterates are forward reachability. -/
theorem orbit_iff_period_representatives {p : P} {l : Nat}
    (positive : 0 < l) (period : G.power l p = p) (q : P) :
    G.Orbit p q ↔ ∃ i : Fin l, G.power i.val p = q := by
  constructor
  · intro h
    obtain ⟨m, n, h⟩ := h
    have hpq : G.power l q = q := by
      apply G.power_injective n
      calc
        G.power n (G.power l q) = G.power l (G.power n q) := by
          rw [← G.power_add, ← G.power_add, Nat.add_comm n l]
        _ = G.power l (G.power m p) := congrArg (G.power l) h.symm
        _ = G.power m (G.power l p) := by
          rw [← G.power_add, ← G.power_add, Nat.add_comm l m]
        _ = G.power n q := by rw [period, h]
    have he : G.power (l - n % l + m) p = q := by
      rw [G.power_add, h, G.power_mod_period hpq n, ← G.power_add]
      have hn := Nat.mod_lt n positive
      rw [Nat.sub_add_cancel (Nat.le_of_lt hn), hpq]
    refine ⟨⟨(l - n % l + m) % l, Nat.mod_lt _ positive⟩, ?_⟩
    rw [← G.power_mod_period period]
    exact he
  · rintro ⟨i, h⟩
    exact ⟨i.val, 0, h⟩

theorem orbit_iff_forward (finite : FinitePorts P) (p q : P) :
    G.Orbit p q ↔ ∃ n, G.power n p = q := by
  obtain ⟨l, hl, hp⟩ := G.exists_positive_period finite p
  constructor
  · intro h
    obtain ⟨i, hi⟩ := (G.orbit_iff_period_representatives hl hp q).mp h
    exact ⟨i.val, hi⟩
  · rintro ⟨n, hn⟩
    exact ⟨n, 0, hn⟩

theorem period_representatives_injective {p : P} {l : Nat}
    (minimal : ∀ m, m < l → ¬ (0 < m ∧ G.power m p = p))
    {i j : Fin l} (h : G.power i.val p = G.power j.val p) : i = j := by
  apply Fin.ext
  by_cases hij : i.val < j.val
  · obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le (Nat.le_of_lt hij)
    have hp : G.power k p = p := by
      apply G.power_injective i.val
      simpa [hk, G.power_add] using h.symm
    exact False.elim (minimal k (by omega) ⟨by omega, hp⟩)
  by_cases hji : j.val < i.val
  · obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le (Nat.le_of_lt hji)
    have hp : G.power k p = p := by
      apply G.power_injective j.val
      simpa [hk, G.power_add] using h
    exact False.elim (minimal k (by omega) ⟨by omega, hp⟩)
  omega

/-- Coordinates on an alternating cycle: u_i and S(u_i).
R sends u_i to S(u_{i+1}); the S-edge returns to u_{i+1}.
For length = 1 these are two vertices with two distinct parallel edges. -/
structure AlternatingCycle (p : P) where
  length : Nat
  positive : 0 < length
  vertex : Fin length → P
  base : vertex ⟨0, positive⟩ = p
  distinct : ∀ i j, vertex i = vertex j → i = j
  disjoint : ∀ i j, vertex i ≠ G.segment.mate (vertex j)
  next : ∀ i, G.Q (vertex i) = vertex ⟨(i.val+1) % length, Nat.mod_lt _ positive⟩
  repairing_edge : ∀ i, G.repairing.mate (vertex i) =
    G.segment.mate (vertex ⟨(i.val+1) % length, Nat.mod_lt _ positive⟩)
  covers : ∀ q, G.Connected p q ↔
    ∃ i, q = vertex i ∨ q = G.segment.mate (vertex i)

/-- Every component of a finite union of two matchings is an alternating cycle. -/
theorem component_alternating_cycle (finite : FinitePorts P) (p : P) :
    Nonempty (G.AlternatingCycle p) := by
  obtain ⟨l, ⟨hl, hp⟩, hmin⟩ := G.exists_minimal_period finite p
  let vertex : Fin l → P := fun i => G.power i.val p
  have hnext (i : Fin l) : G.Q (vertex i) = vertex ⟨(i.val+1)%l, Nat.mod_lt _ hl⟩ :=
    G.power_mod_period hp (i.val+1)
  refine ⟨⟨l, hl, vertex, rfl, ?_, ?_, hnext, ?_, ?_⟩⟩
  · exact fun _ _ h => G.period_representatives_injective hmin h
  · intro i j h
    have hij : G.Orbit (vertex j) (vertex i) :=
      G.orbit_trans (G.orbit_symm (G.orbit_power p j.val)) (G.orbit_power p i.val)
    rw [h] at hij
    exact G.not_orbit_segment (vertex j) hij
  · intro i
    have h := congrArg G.segment.mate (hnext i)
    simpa [Q, G.segment.involutive] using h
  · intro q
    rw [G.connected_iff_two_orbits]
    constructor
    · intro h
      rcases h with h | h
      · obtain ⟨i, hi⟩ := (G.orbit_iff_period_representatives hl hp q).mp h
        exact ⟨i, Or.inl hi.symm⟩
      · have hs := G.orbit_segment h
        rw [G.segment.involutive] at hs
        obtain ⟨i, hi⟩ := (G.orbit_iff_period_representatives hl hp (G.segment.mate q)).mp hs
        exact ⟨i, Or.inr (by simpa [G.segment.involutive] using congrArg G.segment.mate hi.symm)⟩
    · rintro ⟨i, h | h⟩
      · subst q
        exact Or.inl (G.orbit_power p i.val)
      · subst q
        exact Or.inr (G.orbit_segment (G.orbit_power p i.val))

namespace AlternatingCycle
variable {G : AlternatingGraph P} {p : P} (cycle : G.AlternatingCycle p)

/-- The 2ℓ vertex coordinates of a cycle, without collapsing parallel edges. -/
def coordinate (c : Fin cycle.length × Bool) : P :=
  if c.2 then G.segment.mate (cycle.vertex c.1) else cycle.vertex c.1

theorem coordinate_injective {a b : Fin cycle.length × Bool}
    (h : cycle.coordinate a = cycle.coordinate b) : a = b := by
  obtain ⟨i, bi⟩ := a
  obtain ⟨j, bj⟩ := b
  cases bi <;> cases bj
  · exact congrArg (fun k => (k, false)) (cycle.distinct i j h)
  · exact False.elim (cycle.disjoint i j h)
  · exact False.elim (cycle.disjoint j i h.symm)
  · exact congrArg (fun k => (k, true)) (cycle.distinct i j (G.segment.injective h))

theorem coordinate_connected (c : Fin cycle.length × Bool) :
    G.Connected p (cycle.coordinate c) := by
  apply (cycle.covers _).mpr
  refine ⟨c.1, ?_⟩
  cases h : c.2
  · exact Or.inl (by simp [coordinate, h])
  · exact Or.inr (by simp [coordinate, h])

theorem coordinate_surjective (q : {q : P // G.Connected p q}) :
    ∃ c, cycle.coordinate c = q.val := by
  obtain ⟨i, h | h⟩ := (cycle.covers q.val).mp q.property
  · exact ⟨(i, false), h.symm⟩
  · exact ⟨(i, true), h.symm⟩

/-- Each finite component has exactly ℓ × 2 vertices, with unique coordinates. -/
noncomputable def componentBijection :
    Bijection (Fin cycle.length × Bool) {q : P // G.Connected p q} where
  toFun c := ⟨cycle.coordinate c, cycle.coordinate_connected c⟩
  invFun q := Classical.choose (cycle.coordinate_surjective q)
  left_inv c := cycle.coordinate_injective (Classical.choose_spec
    (cycle.coordinate_surjective ⟨cycle.coordinate c, cycle.coordinate_connected c⟩))
  right_inv q := Subtype.ext (Classical.choose_spec (cycle.coordinate_surjective q))

end AlternatingCycle

end AlternatingGraph
end TurmiteLean
