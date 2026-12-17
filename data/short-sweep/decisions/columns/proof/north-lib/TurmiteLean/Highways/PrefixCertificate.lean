import TurmiteLean.Highways.WordWalker

/-!
# Finite certificates for highways shared by every suffix

The inputs are a nonempty opening, a start time, a period and a signed displacement.
The reference walk counts all previous departures from each cell. For a repeating
block, the only cells needed in the future are the block's read sites and all their
forward translates. On these rays we compare the two departure-count fields one period
apart. Both fields have finite support, so the comparison is decidable.
-/

namespace TurmiteLean.Highways
namespace PrefixCertificate

structure Pattern where
  opening : Word
  start : Nat
  period : Nat
  drift : Cell

def Pattern.word (a : Pattern) (suffix : List Rotor) : Word :=
  ⟨a.opening.turns ++ suffix, fun h => a.opening.nonempty (List.append_eq_nil_iff.mp h).1⟩

def Pattern.trace (a : Pattern) (suffix : List Rotor) (t : Nat) : Reading :=
  (orbit (a.word suffix) t).observe

/-- Physical translation by k copies of d, in the original lattice coordinates. -/
def shift (d : Cell) (k : Nat) (c : Cell) : Cell :=
  (c.1 + (k:Int)*d.1, c.2 + (k:Int)*d.2)

def translate (d : Cell) (k : Nat) (v : Reading) : Reading :=
  { v with cell := shift d k v.cell }

@[simp] theorem shift_zero (d c : Cell) : shift d 0 c = c := by simp [shift]

@[simp] theorem translate_zero (d : Cell) (v : Reading) : translate d 0 v = v := by
  cases v; simp [translate]

private theorem shift_succ (d c : Cell) (k : Nat) :
    shift d (k+1) c = shift d k (shift d 1 c) := by
  apply Prod.ext <;> simp [shift, Int.add_mul] <;> omega

private theorem shift_outer (d c : Cell) (k : Nat) :
    shift d (k+1) c = shift d 1 (shift d k c) := by
  apply Prod.ext <;> simp [shift, Int.add_mul, Int.add_assoc]

private theorem shift_inj {d a b : Cell} {k : Nat} : shift d k a = shift d k b ↔ a = b := by
  simp [shift, Prod.ext_iff]

private theorem neighbour_shift (d c : Cell) (k : Nat) (h : Side) :
    neighbour (shift d k c) h = shift d k (neighbour c h) := by
  cases h <;> apply Prod.ext <;> simp [shift, neighbour] <;> omega

private def unshift (d c : Cell) : Cell := (c.1-d.1,c.2-d.2)

private theorem unshift_shift (d c : Cell) : unshift d (shift d 1 c) = c := by
  simp [unshift, shift]

/-- A finite reference state. Its history contains exactly one entry per departure. -/
structure Model where
  cell : Cell
  heading : Side
  history : List Cell
  /-- Largest number of departures from one cell in this finite history. -/
  peak : Nat

def Model.count (m : Model) (c : Cell) : Nat := m.history.count c
def Model.read (m : Model) : Nat := m.count m.cell
def Model.observe (m : Model) : Reading := ⟨m.cell, m.heading, m.read⟩

def Model.next (w : Word) (m : Model) : Model :=
  let old := m.read
  let h := Parity.turn (w.turns[old]?.getD .left) m.heading
  ⟨neighbour m.cell h, h, m.cell :: m.history, max m.peak (old+1)⟩

def sample (w : Word) : Nat → Model
  | 0 => ⟨(0,0), .north, [], 0⟩
  | t+1 => (sample w t).next w

/-- Recover the only possible nonnegative copy index from a nonzero drift component.
Checking the full coordinate equality also tests divisibility and the other coordinate. -/
private def onRay (d base c : Cell) : Prop :=
  let i := if d.1 = 0 then (c.2-base.2)/d.2 else (c.1-base.1)/d.1
  shift d i.toNat base = c

private instance (d b c : Cell) : Decidable (onRay d b c) := by unfold onRay; infer_instance

private theorem onRay_iff (d base c : Cell) (hd : d ≠ (0,0)) :
    onRay d base c ↔ ∃ k : Nat, shift d k base = c := by
  constructor
  · exact fun h => ⟨_, h⟩
  · rintro ⟨k,rfl⟩
    have cancel (a b : Int) : a+b-a=b := by omega
    by_cases hx : d.1 = 0
    · have hy : d.2 ≠ 0 := fun h => hd (Prod.ext hx h)
      simp [onRay, hx, shift, cancel, Int.mul_ediv_cancel _ hy]
    · simp [onRay, hx, shift, cancel, Int.mul_ediv_cancel _ hx]

private def footprint (a : Pattern) : List Cell :=
  ((sample a.opening (a.start+a.period)).history.take a.period).eraseDups

private theorem block_mem (w : Word) (s p j : Nat) (hj : j < p) :
    (sample w (s+j)).cell ∈ (sample w (s+p)).history.take p := by
  induction p with
  | zero => omega
  | succ p ih =>
    change _ ∈ (sample w (s+p)).cell :: (sample w (s+p)).history.take p
    by_cases h : j = p
    · exact List.mem_cons.mpr (Or.inl (by rw [h]))
    · exact List.mem_cons.mpr (Or.inr (ih (by omega)))

private def onRays (drift : Cell) (bases : List Cell) (c : Cell) : Prop :=
  ∃ b ∈ bases, onRay drift b c

private instance (drift : Cell) (bases : List Cell) (c : Cell) : Decidable (onRays drift bases c) := by
  unfold onRays; infer_instance

private abbrev future (a : Pattern) := onRays a.drift (footprint a)

private theorem block_inside (a : Pattern) (hd : a.drift ≠ (0,0)) {j : Nat} (hj : j < a.period) :
    future a (sample a.opening (a.start+j)).cell :=
  ⟨_, List.mem_eraseDups.mpr (block_mem _ _ _ _ hj), (onRay_iff _ _ _ hd).mpr ⟨0,shift_zero _ _⟩⟩

private theorem future_closed {a : Pattern} (hd : a.drift ≠ (0,0)) {c : Cell} (hc : future a c) :
    future a (shift a.drift 1 c) := by
  obtain ⟨b,hb,on⟩ := hc
  obtain ⟨k,rfl⟩ := (onRay_iff _ _ _ hd).mp on
  exact ⟨b,hb,(onRay_iff _ _ _ hd).mpr ⟨k+1,shift_outer _ _ _⟩⟩

private def support (drift : Cell) (before after : Model) : List Cell :=
  (before.history ++ after.history.map (unshift drift)).eraseDups

/-- Pass the two computed histories and the footprint into the finite scan once. -/
private def resetOnRays (drift : Cell) (before after : Model) (bases : List Cell) : Prop :=
  ∀ c ∈ support drift before after,
    after.count (shift drift 1 c) = before.count c ∨ ¬ onRays drift bases c

private instance (d : Cell) (before after : Model) (bases : List Cell) :
    Decidable (resetOnRays d before after bases) := by unfold resetOnRays; infer_instance

/-- Finite obligations on the literal blank reference run. The support comparison
tests ray membership only where counts disagree. -/
structure Checked (a : Pattern) : Prop where
  period_pos : 0 < a.period
  drift_ne_zero : a.drift ≠ (0,0)
  readBound : (sample a.opening (a.start+a.period)).peak ≤ a.opening.turns.length
  cell : (sample a.opening (a.start+a.period)).cell = shift a.drift 1 (sample a.opening a.start).cell
  heading : (sample a.opening (a.start+a.period)).heading = (sample a.opening a.start).heading
  reset : resetOnRays a.drift (sample a.opening a.start)
    (sample a.opening (a.start+a.period)) (footprint a)

instance (a : Pattern) : Decidable (Checked a) :=
  decidable_of_iff (_ ∧ _ ∧ _ ∧ _ ∧ _ ∧ _)
    ⟨fun ⟨hp,hd,hr,hc,hh,hs⟩ => ⟨hp,hd,hr,hc,hh,hs⟩,
     fun h => ⟨h.period_pos,h.drift_ne_zero,h.readBound,h.cell,h.heading,h.reset⟩⟩

/-- Construct the same certificate by checking the complete forward ray from each
block site. This lets other verified finite representations reuse the highway proof. -/
theorem checked_of_ray_reset (a : Pattern) (hp : 0 < a.period) (hd : a.drift ≠ (0,0))
    (bound : (sample a.opening (a.start+a.period)).peak ≤ a.opening.turns.length)
    (cell : (sample a.opening (a.start+a.period)).cell = shift a.drift 1 (sample a.opening a.start).cell)
    (heading : (sample a.opening (a.start+a.period)).heading = (sample a.opening a.start).heading)
    (reset : ∀ b ∈ (sample a.opening (a.start+a.period)).history.take a.period, ∀ k,
      (sample a.opening (a.start+a.period)).count (shift a.drift 1 (shift a.drift k b)) =
      (sample a.opening a.start).count (shift a.drift k b)) : Checked a := by
  refine ⟨hp, hd, bound, cell, heading, fun c _ => ?_⟩
  by_cases hc : future a c
  · obtain ⟨b,hb,on⟩ := hc
    obtain ⟨k,rfl⟩ := (onRay_iff _ _ _ hd).mp on
    exact Or.inl (reset b (List.mem_eraseDups.mp hb) k)
  · exact Or.inr hc

private theorem read_lt_peak (w : Word) {j n : Nat} (hj : j < n) :
    (sample w j).read < (sample w n).peak := by
  induction n with
  | zero => omega
  | succ n ih =>
    change _ < max (sample w n).peak ((sample w n).read+1)
    by_cases last : j = n
    · subst j
      exact Nat.lt_of_lt_of_le (Nat.lt_succ_self _) (Nat.le_max_right _ _)
    · exact Nat.lt_of_lt_of_le (ih (by omega)) (Nat.le_max_left _ _)

private theorem Checked.reads {a : Pattern} (ok : Checked a) (j : Fin (a.start+a.period)) :
    (sample a.opening j.val).read < a.opening.turns.length :=
  Nat.lt_of_lt_of_le (read_lt_peak _ j.isLt) ok.readBound

private theorem count_reset {a : Pattern} (ok : Checked a) {c : Cell} (hc : future a c) :
    (sample a.opening (a.start+a.period)).count (shift a.drift 1 c) =
      (sample a.opening a.start).count c := by
  by_cases h : c ∈ support a.drift (sample a.opening a.start) (sample a.opening (a.start+a.period))
  · exact (ok.reset c h).resolve_right (fun miss => miss hc)
  · have old : c ∉ (sample a.opening a.start).history :=
      fun m => h (List.mem_eraseDups.mpr (List.mem_append_left _ m))
    have new : shift a.drift 1 c ∉ (sample a.opening (a.start+a.period)).history :=
      fun m => h (List.mem_eraseDups.mpr (List.mem_append_right _
        (List.mem_map.mpr ⟨_,m,unshift_shift _ _⟩)))
    simp [Model.count, List.count_eq_zero_of_not_mem old, List.count_eq_zero_of_not_mem new]

/-- Agreement is required only on the cells retained for later reads. -/
private structure Matches (a : Pattern) (suffix : List Rotor) (region : Cell → Prop)
    (k : Nat) (s : State) (m : Model) : Prop where
  cell : s.cell = shift a.drift k m.cell
  heading : s.heading = m.heading
  symbols : ∀ c, region c → s.symbols (shift a.drift k c) = m.count c % (a.word suffix).turns.length

private theorem read_eq {a suffix region k s m} (same : Matches a suffix region k s m)
    (inside : region m.cell) (small : m.read < a.opening.turns.length) : s.read = m.read := by
  have bound : m.read < (a.word suffix).turns.length := by
    simp only [Pattern.word, List.length_append]; omega
  change s.symbols s.cell = m.count m.cell
  rw [same.cell, same.symbols _ inside]
  exact Nat.mod_eq_of_lt bound

private theorem step_matches {a suffix region k s m} (same : Matches a suffix region k s m)
    (inside : region m.cell) (small : m.read < a.opening.turns.length) :
    Matches a suffix region k (step (a.word suffix) s) (m.next a.opening) := by
  have read := read_eq same inside small
  have rotor : (a.word suffix).turns[m.read]? = a.opening.turns[m.read]? :=
    List.getElem?_append_left small
  refine ⟨?_, ?_, ?_⟩
  · simp only [step, Model.next, read, rotor, same.cell, same.heading, neighbour_shift]
  · simp only [step, Model.next, read, rotor, same.heading]
  · intro c hc
    by_cases h : c = m.cell
    · subst c; simp [step, same.cell, read, Model.next, Model.count, Model.read]
    · have neq : shift a.drift k c ≠ s.cell := by simpa [same.cell, shift_inj] using h
      simpa [step, neq, Model.next, Model.count, List.count_cons, Ne.symm h, h] using same.symbols c hc

private theorem replay {a suffix region k t b}
    (initial : Matches a suffix region k (orbit (a.word suffix) t) (sample a.opening b)) (n : Nat)
    (valid : ∀ j, j < n → region (sample a.opening (b+j)).cell ∧
      (sample a.opening (b+j)).read < a.opening.turns.length) :
    Matches a suffix region k (orbit (a.word suffix) (t+n)) (sample a.opening (b+n)) := by
  induction n with
  | zero => simpa using initial
  | succ n ih =>
    have h := valid n (by omega)
    exact step_matches (ih (fun j hj => valid j (by omega))) h.1 h.2

private theorem from_blank {a : Pattern} (ok : Checked a) (suffix : List Rotor) {j : Nat}
    (hj : j ≤ a.start+a.period) :
    Matches a suffix (fun _ => True) 0 (orbit (a.word suffix) j) (sample a.opening j) := by
  have zero : Matches a suffix (fun _ => True) 0 (orbit (a.word suffix) 0) (sample a.opening 0) :=
    ⟨(shift_zero _ _).symm, rfl, by intro c _; simp [blank, orbit, sample, Model.count]⟩
  simpa only [Nat.zero_add] using replay zero j (fun i hi =>
    ⟨True.intro, by simpa only [Nat.zero_add] using ok.reads ⟨i,by omega⟩⟩)

private theorem block_start {a : Pattern} (ok : Checked a) (suffix : List Rotor) (k : Nat) :
    Matches a suffix (future a) k (orbit (a.word suffix) (a.start+a.period*k))
      (sample a.opening a.start) := by
  induction k with
  | zero =>
    rw [Nat.mul_zero, Nat.add_zero]
    have base := from_blank ok suffix (Nat.le_add_right a.start a.period)
    exact ⟨base.cell, base.heading, fun c _ => base.symbols c True.intro⟩
  | succ k ih =>
    have after := replay ih a.period (fun i hi =>
      ⟨block_inside a ok.drift_ne_zero hi, ok.reads ⟨a.start+i,by omega⟩⟩)
    rw [Nat.mul_succ, ← Nat.add_assoc]
    refine ⟨after.cell.trans ?_, after.heading.trans ok.heading, ?_⟩
    · rw [shift_succ, ← ok.cell]
    · intro c hc
      rw [shift_succ, after.symbols _ (future_closed ok.drift_ne_zero hc), count_reset ok hc]

private theorem observe_matches {a suffix region k s m} (same : Matches a suffix region k s m)
    (inside : region m.cell) (small : m.read < a.opening.turns.length) :
    s.observe = translate a.drift k m.observe := by
  simp [State.observe, translate, Model.observe, same.cell, same.heading, read_eq same inside small]

theorem initial_trace {a : Pattern} (ok : Checked a) (suffix : List Rotor) {t : Nat}
    (ht : t < a.start+a.period) : a.trace suffix t = (sample a.opening t).observe := by
  simpa [Pattern.trace] using
    observe_matches (from_blank ok suffix (Nat.le_of_lt ht)) True.intro (ok.reads ⟨t,ht⟩)

private theorem block_phase {a : Pattern} (ok : Checked a) (suffix : List Rotor) (k j : Nat)
    (hj : j < a.period) :
    a.trace suffix (a.start+a.period*k+j) = translate a.drift k (sample a.opening (a.start+j)).observe := by
  have same := replay (block_start ok suffix k) j (fun i hi =>
    ⟨block_inside a ok.drift_ne_zero (by omega),ok.reads ⟨a.start+i,by omega⟩⟩)
  exact observe_matches same (block_inside a ok.drift_ne_zero hj) (ok.reads ⟨a.start+j,by omega⟩)

/-- Soundness of the finite certificate for every suffix, block and phase. -/
theorem blank_highway {a : Pattern} (ok : Checked a) (suffix : List Rotor) (k j : Nat) (hj : j < a.period) :
    a.trace suffix (a.start+a.period*k+j) = translate a.drift k (a.trace [] (a.start+j)) := by
  rw [initial_trace ok [] (Nat.add_lt_add_left hj _)]
  exact block_phase ok suffix k j hj

private theorem decompose {a : Pattern} (ok : Checked a) {t : Nat} (h : a.start ≤ t) :
    ∃ k j : Nat, j < a.period ∧ t = a.start+a.period*k+j := by
  refine ⟨(t-a.start)/a.period, (t-a.start)%a.period, Nat.mod_lt _ ok.period_pos, ?_⟩
  have := Nat.mod_add_div (t-a.start) a.period
  omega

theorem same_trace_from_blank {a : Pattern} (ok : Checked a) (b c : List Rotor) (t : Nat) :
    a.trace b t = a.trace c t := by
  by_cases h : t < a.start
  · rw [initial_trace ok b (by omega), initial_trace ok c (by omega)]
  · obtain ⟨k,j,hj,rfl⟩ := decompose ok (by omega : a.start ≤ t)
    rw [block_phase ok b k j hj, block_phase ok c k j hj]

theorem only_opening_read {a : Pattern} (ok : Checked a) (suffix : List Rotor) (t : Nat) :
    (a.trace suffix t).symbol < a.opening.turns.length := by
  by_cases h : t < a.start
  · rw [initial_trace ok suffix (by omega)]
    exact ok.reads ⟨t,by omega⟩
  · obtain ⟨k,j,hj,rfl⟩ := decompose ok (by omega : a.start ≤ t)
    rw [block_phase ok suffix k j hj]
    exact ok.reads ⟨a.start+j,by omega⟩

theorem one_period {a : Pattern} (ok : Checked a) (suffix : List Rotor) {t : Nat}
    (h : a.start ≤ t) : a.trace suffix (t+a.period) = translate a.drift 1 (a.trace suffix t) := by
  obtain ⟨k,j,hj,rfl⟩ := decompose ok h
  rw [show a.start+a.period*k+j+a.period = a.start+a.period*(k+1)+j by rw [Nat.mul_succ]; omega,
    block_phase ok suffix (k+1) j hj, block_phase ok suffix k j hj]
  unfold translate
  rw [shift_outer]

/-- Horizontal displacement of the next physical move. It depends only on the
heading and old symbol, so translation preserves it. -/
def xMove (w : Word) (v : Reading) : Int :=
  (neighbour (0,0) (Parity.turn (w.turns[v.symbol]?.getD .left) v.heading)).1

private theorem physical_xMove (w : Word) (s : State) :
    (step w s).cell.1 - s.cell.1 = xMove w s.observe := by
  let dir := Parity.turn (w.turns[s.read]?.getD .left) s.heading
  change (neighbour s.cell dir).1 - s.cell.1 = (neighbour (0,0) dir).1
  cases dir <;> simp [neighbour] <;> omega

def phaseMove (a : Pattern) (j : Nat) : Int :=
  xMove a.opening (sample a.opening (a.start+j)).observe

/-- Every nontrivial cyclic rotation changes at least one horizontal move in the block. -/
def PrimitiveX (a : Pattern) : Prop :=
  ∀ r : Fin a.period, r.val ≠ 0 → ∃ j : Fin a.period,
    phaseMove a j.val ≠ phaseMove a ((j.val+r.val)%a.period)

instance (a : Pattern) : Decidable (PrimitiveX a) := by unfold PrimitiveX; infer_instance

private theorem orbit_xMove {a : Pattern} (ok : Checked a) (suffix : List Rotor) (n : Nat) :
    (a.trace suffix (a.start+n+1)).cell.1 - (a.trace suffix (a.start+n)).cell.1 =
      phaseMove a (n % a.period) := by
  have hj := Nat.mod_lt n ok.period_pos
  have obs := block_phase ok suffix (n/a.period) (n%a.period) hj
  rw [show a.start+a.period*(n/a.period)+n%a.period = a.start+n by
    have := Nat.mod_add_div n a.period; omega] at obs
  have small := ok.reads ⟨a.start+n%a.period, Nat.add_lt_add_left hj _⟩
  calc
    _ = xMove (a.word suffix) (a.trace suffix (a.start+n)) :=
      physical_xMove _ _
    _ = _ := by
      rw [obs]
      unfold xMove phaseMove
      simp only [translate, Model.observe, Pattern.word, List.getElem?_append_left small, xMove]

/-- A primitive cyclic sequence of horizontal moves forces every eventual period
of the x-coordinate with fixed displacement to be a multiple of the witness period. -/
theorem period_dvd {a : Pattern} (ok : Checked a) (prim : PrimitiveX a)
    (suffix : List Rotor) (s p : Nat) (dx : Int)
    (periodic : ∀ t, s ≤ t → (a.trace suffix (t+p)).cell.1 = (a.trace suffix t).cell.1 + dx) :
    a.period ∣ p := by
  apply Nat.dvd_of_mod_eq_zero
  by_cases zero : p % a.period = 0
  · exact zero
  obtain ⟨j, differs⟩ := prim ⟨p%a.period, Nat.mod_lt _ ok.period_pos⟩ zero
  let u := a.period*s + j.val
  have hu : s ≤ a.start+u := by
    have := Nat.le_mul_of_pos_left s ok.period_pos
    dsimp [u]; omega
  have first : u % a.period = j.val := by simp [u, Nat.mod_eq_of_lt j.isLt]
  have second : (u+p) % a.period = (j.val+p%a.period)%a.period := by rw [Nat.add_mod, first]
  have before := orbit_xMove ok suffix u
  have after := orbit_xMove ok suffix (u+p)
  rw [first] at before
  rw [second, ← Nat.add_assoc, show a.start+u+p+1 = (a.start+u+1)+p by omega,
    periodic (a.start+u+1) (by omega), periodic (a.start+u) hu] at after
  change phaseMove a j.val ≠ phaseMove a ((j.val+p%a.period)%a.period) at differs
  apply False.elim; apply differs
  rw [← before, ← after]
  omega

/-- A finite test of the earliest translated tail for a chosen observable. -/
def StartsAt (a : Pattern) (view : Reading → α) (first : Nat) : Prop :=
  let reading := fun t => (sample a.opening t).observe
  first ≤ a.start ∧
    (0 < first → view (reading (first-1+a.period)) ≠ view (translate a.drift 1 (reading (first-1)))) ∧
    ∀ j : Fin (a.start-first), view (reading (first+j.val+a.period)) =
      view (translate a.drift 1 (reading (first+j.val)))

instance (a : Pattern) (view : Reading → α) (first : Nat) [DecidableEq α] :
    Decidable (StartsAt a view first) := by unfold StartsAt; infer_instance

theorem exact_onset {a : Pattern} (ok : Checked a) (view : Reading → α) {first : Nat}
    (witness : StartsAt a view first) (suffix : List Rotor) (s : Nat) :
    (∀ t, s ≤ t → view (a.trace suffix (t+a.period)) = view (translate a.drift 1 (a.trace suffix t))) ↔
      first ≤ s := by
  have hp := ok.period_pos
  have hs := witness.1
  constructor
  · intro periodic
    by_cases late : first ≤ s
    · exact late
    have last := periodic (first-1) (by omega)
    rw [initial_trace ok suffix (show first-1+a.period < a.start+a.period by omega),
      initial_trace ok suffix (show first-1 < a.start+a.period by omega)] at last
    exact False.elim (witness.2.1 (by omega) last)
  · intro start_le t ht
    by_cases full : a.start ≤ t
    · exact congrArg view (one_period ok suffix full)
    let j : Fin (a.start-first) := ⟨t-first, by omega⟩
    have early := witness.2.2 j
    have eqTime : first+j.val=t := by dsimp [j]; omega
    rw [eqTime] at early
    rw [initial_trace ok suffix (show t+a.period < a.start+a.period by omega),
      initial_trace ok suffix (show t < a.start+a.period by omega)]
    exact early

end PrefixCertificate
end TurmiteLean.Highways
