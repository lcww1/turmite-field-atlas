import Motion

/-!
An exterior cell can be replaced by a smaller cell whenever each finite
prefix of its proposed reads occurs as a prefix there. This one-way
condition is implied by equality of the ordered lists. Clocks need not
match. No assumption about how fast the proposed path leaves the origin.
-/
namespace VisitReduction
open StripGeometry StripMotion

abbrev Path := Nat → Pose
abbrev Reads := Nat → Nat

/-- Reads before clock n, most recent first. Only departures count. -/
def history (p : Path) (r : Reads) (z : Cell) : Nat → List Nat
  | 0 => []
  | n+1 => if (p n).loc=z then r n :: history p r z n else history p r z n

/-- Each emitted symbol is the ordinal of the visit modulo the palette. -/
inductive Valid (m : Nat) : List Nat → Prop
  | nil : Valid m []
  | next {xs : List Nat} : Valid m xs → Valid m ((xs.length % m) :: xs)

theorem Valid.first {m a : Nat} {xs : List Nat} (v : Valid m (a::xs)) :
    a = xs.length % m := by
  cases v
  rfl

def radius (z : Cell) : Nat := max z.1.natAbs z.2.natAbs
def total (z : Cell) : Nat := z.1.natAbs + z.2.natAbs

/-- The second clause covers a move along a corner at fixed radius. -/
def Smaller (y z : Cell) : Prop :=
  radius y < radius z ∨ (radius y = radius z ∧ total y < total z)

def Transfers (p : Path) (r : Reads) (z y : Cell) : Prop :=
  ∀ n, ∃ k, history p r z n = history p r y k

variable {p : Path} {r : Reads} {m T last : Nat}

theorem inside (z : Cell)
    (finite : ∀ t, t < last → (p t).loc = z →
      r t = (history p r z t).length % m)
    (bound : ∀ t, last ≤ t → (p t).loc ≠ z) :
    ∀ n, Valid m (history p r z n) := by
  intro n
  induction n with
  | zero => exact .nil
  | succ n ih =>
    rw [history]
    split
    · rename_i h
      have k : n < last := Nat.lt_of_not_ge (fun le => bound n le h)
      rw [finite n k h]
      exact .next ih
    · exact ih

theorem reduce
    (base : ∀ z, radius z ≤ T → ∀ n, Valid m (history p r z n))
    (slide : ∀ z, T < radius z → ∃ y, Smaller y z ∧ Transfers p r z y) :
    ∀ z n, Valid m (history p r z n) := by
  suffices aux : ∀ a b z, radius z = a → total z = b → ∀ n, Valid m (history p r z n) by
    exact fun z => aux _ _ z rfl rfl
  intro a
  induction a using Nat.strongRecOn with
  | ind a outer =>
    intro b
    induction b using Nat.strongRecOn with
    | ind b inner =>
      intro z e g n
      by_cases hz : radius z ≤ T
      · exact base z hz n
      obtain ⟨y,k,f⟩ := slide z (by omega)
      obtain ⟨s,eq⟩ := f n
      rw [eq]
      rcases k with k | ⟨k,j⟩
      · exact outer (radius y) (by omega) (total y) y rfl rfl s
      · exact inner (total y) (by omega) y (by omega) rfl s

structure Palette where
  size : Nat
  pos : 0 < size
  right : Nat → Bool

def Palette.rule (w : Palette) : Rule Nat := fun a d =>
  ((a+1)%w.size, if w.right a then (d.2, -d.1) else (-d.2,d.1))

def onBlank (p : Path) : State Nat := ⟨p 0,fun _ => 0⟩

def predicted (p : Path) (r : Reads) (w : Palette) (n : Nat) : State Nat :=
  ⟨p n, fun z => (history p r z n).length % w.size⟩

def Follows (p : Path) (r : Reads) (w : Palette) : Prop :=
  ∀ n, let d := (w.rule (r n) (p n).dir).2
       p (n+1) = ⟨add (p n).loc d,d⟩

theorem physical_agreement (w : Palette) (turns : Follows p r w)
    (valid : ∀ z n, Valid w.size (history p r z n)) (n : Nat) :
    run w.rule (onBlank p) n = predicted p r w n := by
  induction n with
  | zero => simp [run, onBlank, predicted, history]
  | succ n ih =>
    rw [run_add, ih]
    have read := valid (p n).loc (n+1)
    simp only [history, ite_true] at read
    have correct := read.first
    change step w.rule (predicted p r w n) = predicted p r w (n+1)
    simp only [step, predicted, ← correct, turns n]
    congr 1
    funext z
    simp only [write, history]
    by_cases e : z = (p n).loc
    · subst z
      simp [Palette.rule,correct,Nat.mod_add_mod]
    · simp [e,Ne.symm e]

/-- Conditional certificate theorem for the blank physical run, including
the tape at every clock. Geometry and enumeration supply the premises. -/
theorem blank_from_rectangle (w : Palette) (turns : Follows p r w)
    (finite : ∀ z, radius z ≤ T → ∀ t, t < last → (p t).loc = z →
      r t = (history p r z t).length % w.size)
    (bound : ∀ z, radius z ≤ T → ∀ t, last ≤ t → (p t).loc ≠ z)
    (slide : ∀ z, T < radius z → ∃ y, Smaller y z ∧ Transfers p r z y) :
    ∀ n, run w.rule (onBlank p) n = predicted p r w n :=
  physical_agreement w turns (reduce (fun z e => inside z (finite z e) (bound z e)) slide)

#print axioms blank_from_rectangle

/-- The rank strictly decreases when the normal distance drops and the
transverse distance stays within the old square. A tie on the transverse
coordinate is harmless if the old point was already a corner. -/
theorem side_descent {x y u v : Int}
    (normal : u.natAbs < x.natAbs) (side : y.natAbs ≤ x.natAbs)
    (other : v.natAbs ≤ x.natAbs)
    (tie : v.natAbs = x.natAbs → y.natAbs = x.natAbs) :
    Smaller (u,v) (x,y) ∧ Smaller (v,u) (y,x) := by
  simp only [Smaller, radius, total]
  omega

theorem Valid.tail {a : Nat} {xs : List Nat} (v : Valid m (a::xs)) :
    Valid m xs := by
  cases v with
  | next h => exact h

theorem valid_prefix {z : Cell} {n k : Nat}
    (v : Valid m (history p r z n)) (h : k ≤ n) :
    Valid m (history p r z k) := by
  induction n with
  | zero =>
      obtain rfl : k=0 := by omega
      exact v
  | succ n ih =>
      by_cases e : k=n+1
      · exact e.symm ▸ v
      apply ih _ (by omega)
      rw [history] at v
      split at v
      · exact v.tail
      · exact v

def ClosedAt (p : Path) (z : Cell) (N : Nat) : Prop :=
  ∀ t, N ≤ t → (p t).loc ≠ z

theorem stable {z : Cell} {n k : Nat}
    (bound : ClosedAt p z k) (h : k ≤ n) :
    history p r z n = history p r z k := by
  induction n with
  | zero =>
      obtain rfl : k=0 := by omega
      rfl
  | succ n ih =>
      by_cases e : k=n+1
      · rw [e]
      have miss := bound n (by omega)
      simp only [history, miss, ite_false]
      exact ih (by omega)

/-- Complete finite visit lists suffice. Only the larger cell needs a
clock bounding all its departures. The smaller cell may have later visits. -/
theorem transfer_of_finished {z y : Cell} {k j : Nat}
    (complete : ClosedAt p z k)
    (same : history p r z k = history p r y j) :
    Transfers p r z y := by
  have shorter : ∀ i, ∀ l, history p r z i = history p r y l →
      ∀ n, n ≤ i → ∃ v, history p r z n = history p r y v := by
    intro i
    induction i with
    | zero =>
        intro l eq n le
        obtain rfl : n=0 := by omega
        exact ⟨l,eq⟩
    | succ i ih =>
        intro l eq n le
        by_cases k : n=i+1
        · exact ⟨l,k.symm ▸ eq⟩
        rw [history] at eq
        split at eq
        · have cut : ∃ v, history p r z i = history p r y v := by
            clear ih
            induction l with
            | zero => simp [history] at eq
            | succ l rec =>
              rw [history] at eq
              split at eq
              · exact ⟨l,(List.cons.inj eq).2⟩
              · exact rec eq
          obtain ⟨v,pair⟩ := cut
          exact ih v pair n (by omega)
        · exact ih l eq n (by omega)
  intro n
  by_cases lt : n ≤ k
  · exact shorter k j same n lt
  · exact ⟨j,(stable complete (by omega)).trans same⟩

/-- This version takes one equality of *complete* ledgers per
exterior comparison. A finite last block supplies the interior bound. -/
theorem from_complete_ledgers (w : Palette) (turns : Follows p r w)
    (finite : ∀ z, radius z ≤ T → ∀ t, t < last → (p t).loc = z →
      r t = (history p r z t).length % w.size)
    (bound : ∀ z, radius z ≤ T → ClosedAt p z last)
    (outside : ∀ z, T < radius z → ∃ y k j, Smaller y z ∧
      ClosedAt p z k ∧ history p r z k = history p r y j) :
    ∀ n, run w.rule (onBlank p) n = predicted p r w n := by
  apply blank_from_rectangle w turns finite bound
  intro z large
  obtain ⟨y,k,j,sm,closed,eq⟩ := outside z large
  exact ⟨y,sm,transfer_of_finished closed eq⟩

#print axioms side_descent
#print axioms from_complete_ledgers
end VisitReduction
