import Volume
import BlockClock

/-!
The six-phase exterior and an unknown interior. This file proves a conditional
reduction, not a theorem that the 19-letter ant obeys the hypothesis forever.
It uses the previously published physical walk and exact deterministic step.
-/
namespace Gate
open StripGeometry StripMotion

def word : Word := ⟨19, by decide, fun i => i == 2 || i == 4 || i == 5 || i == 9⟩
def rule := word.physical
/-- Blank, with the coordinates turned by 180 degrees. -/
def initial : State Nat := ⟨⟨(0,0),(0,-1)⟩, fun _ => 0⟩
def actual (t : Nat) := run rule initial t
def X (n : Nat) : Int := 140 + n
def first (n : Nat) : Pose := ⟨(X n,41-X n),(1,0)⟩
def high (n : Nat) : Pose := ⟨(X n-6,X n-92),(0,-1)⟩
def low (n : Nat) : Pose := ⟨(X n-10,16-X n),(0,-1)⟩
def offset : Nat → Nat
  | 0 => 97 | 1 => 221 | 2 => 101 | 3 => 205 | 4 => 85 | _ => 165
def lead (n : Nat) := 8*(140+n)+offset (n%6)
def region (n : Nat) (z : Cell) : Prop :=
  z.1 ≤ X n - 4 ∧ 17-X n ≤ z.2 ∧ z.2 ≤ X n - 92
def free (n : Nat) (z : Cell) : Prop := ¬region n z
/-- The upper part must avoid the preceding column's interior.
The bottom only reads cells outside the new interior. -/
def top (n : Nat) (z : Cell) : Prop :=
  z.1 ≤ X n ∧ (X n - 4 < z.1 ∨ X n - 92 ≤ z.2)
def base (n : Nat) (z : Cell) : Prop := z.1 ≤ X n ∧ free n z
def firstFree (n : Nat) : Cell → Prop := fun z => n=0 ∨ free (n-1) z
def agree (P : Cell → Prop) (s t : State Nat) : Prop :=
  s.head=t.head ∧ ∀ z, P z → s.tape z=t.tape z

theorem free_before (n : Nat) (z : Cell) (hz : free n z) :
    firstFree n z := by
  unfold firstFree free region X at *
  omega

theorem top_before (n : Nat) (z : Cell) (hz : top n z) :
    firstFree n z := by
  unfold firstFree free region top X at *
  omega

theorem compare {P : Cell → Prop} {s u : State Nat} {N : Nat}
    (h : agree P s u) (v : Within rule P s N) :
    agree P (run rule s N) (run rule u N) := by
  have hh : Same P (0,0) s u := by
    constructor
    · simp [Pose.shift,add,h.1]
    · intro z hz
      simpa [add] using (h.2 z hz).symm
  have q := hh.move v
  constructor
  · simpa [Pose.shift,add] using q.1.symm
  · intro z hz
    simpa [add] using (q.2 z hz).symm

theorem compareWithin {P A : Cell → Prop} {s u : State Nat} {N : Nat}
    (h : agree P s u) (v : Within rule A s N)
    (sub : ∀ z, A z → P z) : Within rule A u N := by
  intro i hi
  have g : Within rule P s i := fun j hj => sub _ (v j (by omega))
  rw [←(compare h g).1]
  exact v i hi

def inlet (n : Nat) (s : State Nat) := run rule s (lead n)
def skip (n : Nat) (s : State Nat) : State Nat := ⟨low n,(inlet n s).tape⟩

/-- Claims about the trajectory with the intervening walks deleted. The
finite reduction validating this schedule is external to Lean. -/
structure Exterior where
  track : Nat → State Nat
  entered : track 0 = actual 1789227
  pose : ∀ n, (track n).head = first n
  climb : ∀ n, Within rule (top n) (track n) (lead n)
  inletPos : ∀ n, (inlet n (track n)).head = high n
  exitPart : ∀ n, Within rule (base n) (skip n (track n)) 181
  lands : ∀ n, run rule (skip n (track n)) 181 = track (n+1)

def Ready (e : Exterior) (n t : Nat) : Prop :=
  agree (firstFree n) (e.track n) (actual t)

/-- Only actual approaches from blank with the required exterior are used.
This hypothesis, specifically exit at the lower gate, is open. -/
def Escape (e : Exterior) : Prop :=
  ∀ n t, Ready e n t →
    ∃ k : Nat, Within rule (region n) (inlet n (actual t)) k ∧
      (run rule (inlet n (actual t)) k).head = low n

theorem ready0 (e : Exterior) : Ready e 0 1789227 := by
  unfold Ready agree
  rw [e.entered]
  exact ⟨rfl,fun _ _=>rfl⟩

theorem transport (e : Exterior) {n t : Nat} (ready : Ready e n t) :
    agree (firstFree n) (inlet n (e.track n)) (inlet n (actual t)) :=
  compare ready ((e.climb n).weaken (top_before n))

theorem one (e : Exterior) (escape : Escape e) {n t : Nat} (ready : Ready e n t) :
    ∃ t', t+(n+1) ≤ t' ∧ Ready e (n+1) t' ∧
      ∀ s, t ≤ s → s < t' → (actual s).head.loc.1 ≤ X n := by
  have hc := transport e ready
  obtain ⟨k,stay,found⟩ := escape n t ready
  let a := run rule (inlet n (actual t)) k
  have arrived : agree (free n) (skip n (e.track n)) a := by
    refine ⟨found.symm,?_⟩
    intro z hz
    exact (hc.2 z (free_before n z hz)).trans (stay.unchanged hz).symm
  have post := compare arrived ((e.exitPart n).weaken (fun _ h=>h.2))
  rw [e.lands n] at post
  refine ⟨t + (lead n+k+181), by unfold lead; omega, ?_, ?_⟩
  · unfold Ready
    rw [show actual (t+(lead n+k+181)) = run rule a 181 by
      unfold a inlet actual
      rw [run_add,run_add,run_add]]
    refine ⟨post.1,fun z hz => post.2 z ?_⟩
    simpa [firstFree] using hz
  · have pre := compareWithin ready (e.climb n) (top_before n)
    have tail := compareWithin arrived (e.exitPart n) (fun _ h=>h.2)
    let F := fun z : Cell => z.1 ≤ X n
    have p1 : Within rule F (actual t) (lead n) := pre.weaken (fun _ h=>h.1)
    have p2 : Within rule F (inlet n (actual t)) k := stay.weaken (by
      intro z hz; unfold F; have := hz.1; omega)
    have p3 : Within rule F a 181 := tail.weaken (fun _ h=>h.1)
    have p : Within rule F (actual t) (lead n+k+181) := by
      apply (p1.concat p2).concat
      rw [run_add]
      exact p3
    intro s h1 h2
    rw [show s=t+(s-t) by omega]
    unfold actual
    rw [run_add]
    exact p _ (by omega)

theorem later (e : Exterior) (escape : Escape e) (n : Nat) :
    ∃ t, n ≤ t ∧ Ready e n t := by
  induction n with
  | zero => exact ⟨1789227, by decide, ready0 e⟩
  | succ n ih =>
    obtain ⟨t,_,r⟩ := ih
    obtain ⟨u,hu,g,_⟩ := one e escape r
    exact ⟨u, by omega, g⟩

theorem marked {e : Exterior} {n t : Nat} (h : Ready e n t) :
    (actual t).head.loc.1 = X n := by
  rw [←h.1, e.pose]; rfl

/-- In the half-turned frame the x coordinate alone cannot eventually repeat
at a fixed lag. Comparing the first and last lag in a single long interval
would force both nonpositive and positive displacement. -/
theorem noDrift (e : Exterior) (escape : Escape e) (p N : Nat) (hp : 0 < p) (D : Int) :
    ¬ VisitReduction.Eventually (fun t => (actual t).head.loc.1) p N D := by
  intro periodic
  obtain ⟨t,ht,r⟩ := later e escape (p+N)
  obtain ⟨u,hu,g,bound⟩ := one e escape r
  have a := periodic t (by omega)
  have b := periodic (u-p) (by omega)
  rw [Nat.sub_add_cancel (by omega : p≤u)] at b
  have c := bound (t+p) (by omega) (by omega)
  have d := bound (u-p) (by omega) (by omega)
  have f := marked r
  have l := marked g
  dsimp only at a b
  rw [f] at a
  rw [l] at b
  unfold X at a b c d
  omega

theorem noHighway (e : Exterior) (escape : Escape e) (p N : Nat)
    (hp : 0 < p) (drift : Cell) :
    ¬ ∀ t, N ≤ t → (actual (t+p)).head.loc = add (actual t).head.loc drift := by
  intro h
  apply noDrift e escape p N hp drift.1
  exact fun t ht => congrArg Prod.fst (h t ht)

#print axioms one
#print axioms noHighway
end Gate

