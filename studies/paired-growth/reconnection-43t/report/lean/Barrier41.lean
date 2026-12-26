import Arc41

/- A lattice cut is any collection of edges with even degree at each
   vertex. Translate a finite drawing into the positive quadrant, leaving
   the zeroth column clear. A site (x,y) denotes vertex (x+1,y+1). -/
namespace Barrier41
inductive Edge where
  | vert (x y : Nat)
  | horiz (x y : Nat)
open Edge
abbrev Site := Nat × Nat
def N (s : Site) := vert (s.1+1) (s.2+1)
def S (s : Site) := vert (s.1+1) s.2
def W (s : Site) := horiz s.1 (s.2+1)
def E (s : Site) := horiz (s.1+1) (s.2+1)
def bit (a b : Bool) := a != b

structure Cut where
  used : Edge → Bool
  left : ∀ y, used (horiz 0 (y+1)) = false
  even : ∀ s, bit (used (N s)) (used (S s)) = bit (used (E s)) (used (W s))

variable (c : Cut)
def face : Nat → Nat → Bool
  | 0, _ => false
  | x+1, y => bit (face x y) (c.used (vert (x+1) y))

private theorem parity (r s u v w e : Bool)
    (hr : bit r s = w) (he : bit u v = bit e w) :
    bit (bit r v) (bit s u) = e := by
  revert hr he
  cases r <;> cases s <;> cases u <;> cases v <;> cases w <;> cases e <;> decide

theorem across (x y : Nat) :
    bit (face c x y) (face c x (y+1)) = c.used (horiz x (y+1)) := by
  induction x with
  | zero => rw [c.left]; rfl
  | succ x ih =>
    exact parity _ _ _ _ _ _ ih (c.even (x,y))

def colour : Edge → Bool
  | vert x y => face c x y
  | horiz x y => face c x y

theorem vertical (s : Site) :
    colour c (E s) = bit (colour c (W s)) (c.used (N s)) := by
  rfl

theorem horizFree (x y : Nat) (h : c.used (horiz x (y+1)) = false) :
    face c x y = face c x (y+1) := by
  have t := across c x y
  rw [h] at t
  simpa [bit] using t

def corner (a b : Edge) : Prop :=
  ∃ s, (a = N s ∨ a = S s) ∧ (b = W s ∨ b = E s)

theorem turn {a b : Edge} (i : c.used a = false) (j : c.used b = false)
    (h : corner a b) : colour c a = colour c b := by
  obtain ⟨s, ha, hb⟩ := h
  rcases ha with rfl|rfl <;> rcases hb with rfl|rfl
  · change colour c (E s) = _
    rw [vertical, i]
    simp [bit]
  · rfl
  · change bit (face c s.1 s.2) (c.used (S s)) = face c s.1 (s.2+1)
    rw [i,horizFree c _ _ j]
    simp [bit]
  · exact horizFree c _ _ j

inductive Reach (c : Cut) (a : Edge) : Edge → Prop where
  | start (free : c.used a = false) : Reach c a a
  | step {b d} (prev : Reach c a b) (free : c.used d = false)
      (bend : corner b d ∨ corner d b) : Reach c a d

theorem along {a b : Edge} (p : Reach c a b) :
    c.used b = false ∧ colour c a = colour c b := by
  induction p with
  | start h => exact ⟨h,rfl⟩
  | step _ h k ih =>
    refine ⟨h,ih.2.trans ?_⟩
    rcases k with k|k
    · exact turn c ih.1 h k
    · exact (turn c h ih.1 k).symm

def visits (a : Edge) (s : Site) :=
  (Reach c a (N s) ∨ Reach c a (S s)) ∧
  (Reach c a (W s) ∨ Reach c a (E s))

theorem oppositeSides (s : Site) (h : c.used (N s) = true) :
    colour c (W s) ≠ colour c (E s) := by
  rw [vertical, h]
  cases colour c (W s) <;> decide

theorem side {a : Edge} {s : Site} (p : visits c a s) :
    colour c a = if c.used (N s) then colour c (S s) else colour c (W s) := by
  cases h : c.used (N s) with
  | true =>
    rcases p.1 with k|k
    · have t := (along c k).1
      rw [h] at t
      contradiction
    · exact (along c k).2
  | false =>
    rcases p.2 with k|k
    · exact (along c k).2
    · have t := (along c k).2
      rw [vertical, h] at t
      simpa [bit] using t

theorem disjoint {a b : Edge} {s : Site} (h : colour c a ≠ colour c b)
    (p : visits c a s) (q : visits c b s) : False :=
  h ((side c p).trans (side c q).symm)

open Seam41
/-- The middle pair is held back. All other changes occur on the home
    path. The two paths use opposite sides of the closed complementary
    arc, so preparation leaves the ordered arc b to a unchanged. -/
theorem protectedArc {V : Type} {f g : V → V} {a b : V} {Y : List V}
    (site : V → Site) (west east : Edge)
    (sep : colour c west ≠ colour c east)
    (changed : ∀ z ∈ Y, g z ≠ f z → visits c west (site z))
    (interior : ∀ z ∈ Y, visits c east (site z))
    (held : g b = f b) (old : path f (f b) Y a) : path g (g b) Y a := by
  apply Arc41.beforePair old
  refine List.forall_mem_cons.mpr ⟨held, ?_⟩
  intro z hz
  apply Classical.byContradiction
  intro h
  exact disjoint c sep (changed z hz h) (interior z hz)
end Barrier41
