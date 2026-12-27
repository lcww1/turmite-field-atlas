import Std

/- Liam Welsh (lcww1). A finite exposure test for two walks that meet at a
   pose with different boards. The region only needs to cover the actual
   departures and frozen home orbits of one run up to the cut, inclusive. -/
namespace Alignment47

structure Walk (S P : Type) where
  site : P → S
  move : P → Bool → P

abbrev Board (S : Type) := S → Nat
def left (n : Nat) : Bool := decide (1 ≤ n % 10 ∧ n % 10 ≤ 4)
variable {S P : Type} [DecidableEq S]
variable (w : Walk S P)

def go (a : Board S) (p : P) := w.move p (left (a (w.site p)))
def write (a : Board S) (s : S) : Board S :=
  fun t => if t = s then a t + 1 else a t
def useOne (f : S → Nat) (s : S) : S → Nat :=
  fun t => if t = s then f t - 1 else f t
def safe (region : S → Prop) (a b : Board S) (fuel : S → Nat) : Prop :=
  ∀ s, region s → ∀ j, j ≤ fuel s → left (a s + j) = left (b s + j)

variable {region : S → Prop} {a b : Board S} {fuel : S → Nat}

theorem tick (h : safe region a b fuel) (s : S) (ok : 0 < fuel s) :
    safe region (write a s) (write b s) (useOne fuel s) := by
  intro t mem j small
  by_cases eq : t = s
  · subst t
    simp [useOne] at small
    simp [write, Nat.add_assoc]
    exact h s mem (1+j) (by omega)
  · simp [useOne, eq] at small
    simp [write, eq]
    exact h t mem j small

omit [DecidableEq S] in
theorem same (h : safe region a b fuel) (p : P) (m : region (w.site p)) :
    go w a p = go w b p := by
  have e := h _ m 0 (Nat.zero_le _)
  simp only [Nat.add_zero] at e
  simp only [go,e]

def atStep (a : Board S) (home : P) : Nat → P
  | 0 => home
  | k+1 => go w a (atStep a home k)

def covered (region : S → Prop) (home : P) (a : Board S) :=
  ∀ i : Nat, region (w.site (atStep w a home i))
def linked (home target : P) (a : Board S) :=
  ∃ i : Nat, atStep w a home i = target

omit [DecidableEq S] in
theorem sameOrbit (h : safe region a b fuel) {home : P} (bound : covered w region home a) :
    ∀ k, atStep w a home k = atStep w b home k := by
  intro k
  induction k with
  | zero => rfl
  | succ k ih =>
    simp only [atStep]
    rw [← ih]
    exact same w h _ (bound k)

omit [DecidableEq S] in
theorem sameLink (h : safe region a b fuel) {home : P} (z : P) (bound : covered w region home a) :
    linked w home z a ↔ linked w home z b := by
  unfold linked
  exact exists_congr fun i => by rw [sameOrbit w h bound i]

/-- Budgets and coverage only need to be certified on the reference walk. -/
def supported (region : S → Prop) (home : P) (a : Board S) (p : P) (f : S → Nat) : Nat → Prop
  | 0 => covered w region home a
  | n+1 => covered w region home a ∧ region (w.site p) ∧ 0 < f (w.site p) ∧
      supported region home (write a (w.site p)) (go w a p) (useOne f (w.site p)) n

/-- At a cut the board has just lost the target. A loss followed by a later
    recovery still counts as a loss. -/
def cutAfter (home target : P) (a : Board S) (p : P) : Nat → Prop
  | 0 => ¬ linked w home target a
  | n+1 => linked w home target a ∧
      cutAfter home target (write a (w.site p)) (go w a p) n

def poses (a : Board S) (p : P) : Nat → List P
  | 0 => [p]
  | n+1 => p :: poses (write a (w.site p)) (go w a p) n

theorem align {home p : P} (z : P) {n : Nat} (h : safe region a b fuel)
    (run : supported w region home a p fuel n) :
    poses w a p n = poses w b p n ∧
    (cutAfter w home z a p n ↔ cutAfter w home z b p n) := by
  induction n generalizing a b p fuel with
  | zero =>
    exact ⟨rfl,not_congr (sameLink w h z run)⟩
  | succ n ih =>
    rw [supported] at run
    obtain ⟨bound, mem, room, tail⟩ := run
    have step := same w h p mem
    obtain ⟨path, connected⟩ := ih (tick h _ room) tail
    simp only [poses,cutAfter,← step]
    exact ⟨congrArg (List.cons p) path, and_congr (sameLink w h z bound) connected⟩

#print axioms align
end Alignment47
