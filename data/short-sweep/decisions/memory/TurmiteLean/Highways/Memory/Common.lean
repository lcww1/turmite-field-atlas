import TurmiteLean.Highways.WordWalker

/-!
# Literal walks and old reads

The `Highways.step` function is used unchanged. Time labels the departure,
including the read at the site being left. Straight travel is never allowed.
-/

namespace TurmiteLean.Highways.Memory

def walk (w : Word) (s : State) : Nat → State
  | 0 => s
  | t+1 => step w (walk w s t)

abbrev pos (w : Word) (s : State) (t : Nat) : Cell := (walk w s t).cell
abbrev dir (w : Word) (s : State) (t : Nat) : Side := (walk w s t).heading
abbrev ink (w : Word) (s : State) (t : Nat) (z : Cell) : Nat := (walk w s t).symbols z
abbrev old (w : Word) (s : State) (t : Nat) : Nat := (walk w s t).read

def letter (w : Word) (a : Nat) : Rotor := w.turns[a]?.getD .left

/-- Every starting symbol is a legitimate colour. -/
def Valid (w : Word) (s : State) : Prop := ∀ c, s.symbols c < w.turns.length

/-- The initial tape is blank off a finite list. The initial pose is arbitrary. -/
def Painted (s : State) : Prop := ∃ cs : List Cell, ∀ c, c ∉ cs → s.symbols c = 0

/-- Both letters occur, with a fixed literal phase. -/
def Mixed (w : Word) : Prop := Rotor.left ∈ w.turns ∧ Rotor.right ∈ w.turns

def shift (v c : Cell) : Cell := (c.1 + v.1, c.2 + v.2)

/-- Positional translation. Heading and colour periodicity are not assumed. -/
def Translates (w : Word) (s : State) (N p : Nat) (v : Cell) : Prop :=
  ∀ t, N ≤ t → pos w s (t+p) = shift v (pos w s t)

def Highway (w : Word) (s : State) : Prop :=
  ∃ N p v, 0 < p ∧ v ≠ (0,0) ∧ Translates w s N p v

/-- A nonzero read at a site absent from the preceding D departures.
If t < D the whole past is searched. This includes first visits to painted sites. -/
def LongRead (w : Word) (s : State) (D t : Nat) : Prop :=
  old w s t ≠ 0 ∧ ∀ j, j < t → t ≤ j+D → pos w s j ≠ pos w s t

def ShortAfter (w : Word) (s : State) (D N : Nat) : Prop :=
  ∀ t, N ≤ t → ¬ LongRead w s D t

def BoundedMemory (w : Word) (s : State) : Prop := ∃ D N, ShortAfter w s D N

variable {w : Word} {s : State}

theorem paint_blank : Painted blank := ⟨[], fun _ _ => rfl⟩

theorem valid_blank (w : Word) : Valid w blank :=
  fun _ => List.length_pos_iff.mpr w.nonempty

theorem walk_blank (w : Word) (t : Nat) : walk w blank t = orbit w t := by
  induction t with
  | zero => rfl
  | succ t ih => rw [walk, orbit, ih]

theorem next_dir (w : Word) (s : State) (t : Nat) :
    dir w s (t+1) = Parity.turn (letter w (old w s t)) (dir w s t) := rfl

theorem next_pos (w : Word) (s : State) (t : Nat) :
    pos w s (t+1) = neighbour (pos w s t) (dir w s (t+1)) := rfl

theorem next_ink (w : Word) (s : State) (t : Nat) (z : Cell) :
    ink w s (t+1) z = if z = pos w s t then (old w s t + 1) % w.turns.length
      else ink w s t z := rfl

theorem valid_walk (hs : Valid w s) (t : Nat) : Valid w (walk w s t) := by
  induction t with
  | zero => exact hs
  | succ t ih =>
    intro c
    change ink w s (t+1) c < _
    rw [next_ink]
    split
    · exact Nat.mod_lt _ (List.length_pos_iff.mpr w.nonempty)
    · exact ih c

theorem read_valid (hs : Valid w s) (t : Nat) : old w s t < w.turns.length :=
  valid_walk hs t (pos w s t)

theorem painted_walk (w : Word) (hs : Painted s) (t : Nat) : Painted (walk w s t) := by
  induction t with
  | zero => exact hs
  | succ t ih =>
    obtain ⟨cs,hcs⟩ := ih
    refine ⟨pos w s t :: cs, fun c h => ?_⟩
    simp only [List.mem_cons, not_or] at h
    change ink w s (t+1) c = _
    rw [next_ink, ite_eq_right h.1]
    exact hcs c h.2

theorem untouched {a b : Nat} {z : Cell} (hab : a ≤ b)
    (h : ∀ t, a ≤ t → t < b → pos w s t ≠ z) : ink w s b z = ink w s a z := by
  induction b with
  | zero => have he : a = 0 := by omega
            subst a; rfl
  | succ b ih =>
    by_cases ha : a = b+1
    · rw [ha]
    rw [next_ink, ite_eq_right (Ne.symm (h b (by omega) (by omega)))]
    exact ih (by omega) fun t ht hu => h t ht (by omega)

theorem shift_injective (v : Cell) {z z' : Cell} (h : shift v z = shift v z') : z = z' := by
  simp only [shift, Prod.mk.injEq] at h
  apply Prod.ext <;> omega

theorem shift_neighbour (v z : Cell) (d : Side) :
    neighbour (shift v z) d = shift v (neighbour z d) := by
  cases d <;> apply Prod.ext <;> simp [shift,neighbour] <;> omega

end TurmiteLean.Highways.Memory
