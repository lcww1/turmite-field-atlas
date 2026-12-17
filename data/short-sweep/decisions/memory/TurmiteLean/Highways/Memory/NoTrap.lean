import TurmiteLean.Highways.Memory.Common

/-!
# A mixed word cannot remain in a finite set

Repeated visits to any one site must sample every letter. At the last
occupied diagonal x + y, arrivals can only be northbound or eastbound.
The checkerboard parity of the heading distinguishes those two choices
and stays fixed on returns to the site. One of the two letters forces
an outward step, a contradiction.
-/

namespace TurmiteLean.Highways.Memory

def height (z : Cell) : Int := z.1 + z.2

private def vertical : Side → Int
  | .north | .south => 1
  | .east | .west => 0

private theorem checker (z : Cell) (h : Side) (r : Rotor) :
    (height (neighbour z (Parity.turn r h)) + vertical (Parity.turn r h)) % 2 =
    (height z + vertical h) % 2 := by
  cases h <;> cases r <;> simp only [Parity.turn, Parity.turnLeft, Parity.turnRight,
    vertical, neighbour, height] <;> omega

private theorem phase (w : Word) (s : State) (n : Nat) :
    (height (pos w s n) + vertical (dir w s n)) % 2 =
    (height s.cell + vertical s.heading) % 2 := by
  induction n with
  | zero => rfl
  | succ n ih => rw [next_pos, next_dir, checker]; exact ih

private theorem forced (u z : Cell) (h : Side) (r : Rotor)
    (he : z = neighbour u h) (hu : height u ≤ height z)
    (hn : height (neighbour z (Parity.turn r h)) ≤ height z) :
    vertical h = (match r with | .left => 1 | .right => 0) := by
  subst z
  cases h <;> cases r <;> first | rfl | (simp only [Parity.turn, Parity.turnLeft,
    Parity.turnRight, neighbour, height] at hu hn; omega)

def Recurrent (w : Word) (s : State) (z : Cell) : Prop :=
  ∀ a, ∃ t, a ≤ t ∧ pos w s t = z

variable {w : Word} {s : State} {z : Cell}

private theorem first_contact (hz : Recurrent w s z) (a : Nat) :
    ∃ t, a ≤ t ∧ pos w s t = z ∧ old w s t = ink w s a z := by
  obtain ⟨t,⟨ha,he⟩,hmin⟩ := exists_least_nat _ (hz a)
  refine ⟨t,ha,he,?_⟩
  change ink w s t (pos w s t) = _
  rw [he]
  exact untouched ha fun k hak hkt hk => hmin k hkt ⟨hak,hk⟩

private theorem visits (hz : Recurrent w s z) (hv : Valid w s) (a k : Nat) :
    ∃ t, a ≤ t ∧ pos w s t = z ∧ old w s t = (ink w s a z + k) % w.turns.length := by
  induction k with
  | zero =>
    rw [Nat.add_zero, Nat.mod_eq_of_lt (show ink w s a z < _ from valid_walk hv a z)]
    exact first_contact hz a
  | succ k ih =>
    obtain ⟨b,hb,eb,ib⟩ := ih
    obtain ⟨t,ht,et,it⟩ := first_contact hz (b+1)
    refine ⟨t, by omega, et, ?_⟩
    rw [it, next_ink, ite_eq_left eb.symm, ib, Nat.mod_add_mod, Nat.add_assoc]

theorem recurrent_read (hz : Recurrent w s z) (hv : Valid w s) (a : Nat)
    (r : Rotor) (hr : r ∈ w.turns) :
    ∃ t, a ≤ t ∧ pos w s t = z ∧ letter w (old w s t) = r := by
  obtain ⟨j,hj,ej⟩ := List.getElem_of_mem hr
  obtain ⟨t,ht,et,it⟩ := visits hz hv a (w.turns.length - ink w s a z + j)
  have hd : ink w s a z < w.turns.length := valid_walk hv a z
  have he : ink w s a z + (w.turns.length - ink w s a z + j) = j + w.turns.length := by omega
  refine ⟨t,ht,et,?_⟩
  rw [it, he, Nat.add_mod_right, Nat.mod_eq_of_lt hj]
  unfold letter
  rw [List.getElem?_eq_getElem hj,ej]; rfl

private theorem recurrent_escapes (hz : Recurrent w s z) (hv : Valid w s) (hw : Mixed w)
    (N : Nat) (hb : ∀ t, N ≤ t → height (pos w s t) ≤ height z) : False := by
  have cr : ∀ r ∈ w.turns, (height z + (match r with | .left => 1 | .right => 0)) % 2 =
      (height s.cell + vertical s.heading) % 2 := by
    intro r hr
    obtain ⟨t,ht,et,it⟩ := recurrent_read hz hv (N+1) r hr
    obtain _ | t := t
    · omega
    have hp := next_pos w s t
    rw [et] at hp
    have hn := hb (t+1+1) (by omega)
    rw [next_pos w s (t+1),next_dir,it,et] at hn
    have de := forced _ _ _ _ hp (hb t (by omega)) hn
    have cl := phase w s (t+1)
    rw [et,de] at cl
    cases r <;> exact cl
  have l : (height z + 1) % 2 = _ := cr .left hw.1
  have r : (height z + 0) % 2 = _ := cr .right hw.2
  omega

private theorem cleanup (w : Word) (s : State) (cs : List Cell) :
    ∃ N, ∀ t, N ≤ t → pos w s t ∈ cs → Recurrent w s (pos w s t) := by
  induction cs with
  | nil => exact ⟨0, fun _ _ h => False.elim (List.not_mem_nil h)⟩
  | cons c cs ih =>
    obtain ⟨n,hn⟩ := ih
    by_cases h : Recurrent w s c
    · refine ⟨n, fun t ht hmem => ?_⟩
      rcases List.mem_cons.mp hmem with he|he
      · rw [he]; exact h
      · exact hn t ht he
    · unfold Recurrent at h
      obtain ⟨a,ha⟩ := Classical.not_forall.mp h
      refine ⟨max n a, fun t ht hmem => ?_⟩
      rcases List.mem_cons.mp hmem with he|he
      · exact False.elim (ha ⟨t,by omega,he⟩)
      · exact hn t (by omega) he

private theorem finite_bound (cs : List Cell) :
    ∃ M : Int, ∀ c ∈ cs, height c ≤ M := by
  induction cs with
  | nil => exact ⟨0, fun _ h => False.elim (List.not_mem_nil h)⟩
  | cons c cs ih =>
    obtain ⟨m,hm⟩ := ih
    refine ⟨max m (height c), fun z hz => ?_⟩
    rcases List.mem_cons.mp hz with rfl|h
    · omega
    · have := hm z h; omega

/-- No finite trap. The starting tape need not have finite support. -/
theorem escapes (hw : Mixed w) (hv : Valid w s) (a : Nat) (cs : List Cell) :
    ∃ t, a ≤ t ∧ pos w s t ∉ cs := by
  apply Classical.byContradiction
  intro h
  have mem : ∀ t, a ≤ t → pos w s t ∈ cs := by
    intro t ht
    exact Classical.byContradiction fun hn => h ⟨t,ht,hn⟩
  obtain ⟨n,hn⟩ := cleanup w s cs
  obtain ⟨m,hm⟩ := finite_bound cs
  let N := max a n
  let dist (t : Nat) := (m - height (pos w s t)).toNat
  obtain ⟨k,⟨t,ht,hk⟩,hmin⟩ := exists_least_nat (fun i => ∃ t, N ≤ t ∧ dist t = i)
    ⟨dist N,N,Nat.le_refl _,rfl⟩
  apply recurrent_escapes (hn t (by unfold N at ht;omega) (mem t (by unfold N at ht;omega))) hv hw N
  intro u hu
  have he : k ≤ dist u := Nat.le_of_not_lt fun hlt => hmin (dist u) hlt ⟨u,hu,rfl⟩
  have htu := hm _ (mem t (by unfold N at ht;omega))
  have huu := hm _ (mem u (by unfold N at hu;omega))
  unfold dist at he hk
  omega

theorem nonzero_shift (hw : Mixed w) (hv : Valid w s) {N p : Nat} {v : Cell}
    (hp : 0 < p) (ht : Translates w s N p v) : v ≠ (0,0) := by
  rintro rfl
  have hom : ∀ t, N ≤ t → pos w s (t+p) = pos w s t := by
    intro t h
    rw [ht t h];simp [shift]
  let cs := (List.range (N+p)).map (pos w s)
  have all_in : ∀ t, N ≤ t → pos w s t ∈ cs := by
    intro t
    induction t using Nat.strongRecOn with
    | ind t ih =>
      intro h
      by_cases le : t < N+p
      · exact List.mem_map.mpr ⟨t,List.mem_range.mpr le,rfl⟩
      · have eq := hom (t-p) (by omega)
        rw [Nat.sub_add_cancel (by omega)] at eq
        rw [eq]
        exact ih (t-p) (by omega) (by omega)
  obtain ⟨t,ha,hb⟩ := escapes hw hv N cs
  exact hb (all_in t ha)

end TurmiteLean.Highways.Memory
