import Std

/- Liam Welsh, RLLLLRRRRR. Suppress writes only on a selected set of
   cells. A tagged visit stream then determines the first turn-changing
   write for every initial choice of digits with those same turns.
   No assumption of recurrence or of independent visits. -/
namespace Contact46
abbrev Digit := Fin 10
def left (d : Digit) : Bool := decide (1 ≤ d.val ∧ d.val ≤ 4)
def inc (d : Digit) : Digit := ⟨(d.val+1)%10,by omega⟩
def quota (d : Digit) : Nat :=
  if d.val = 0 then 1 else if d.val ≤ 4 then 5-d.val else 11-d.val
theorem quiet : ∀ d, 1 < quota d →
    left (inc d) = left d ∧ 1 + quota (inc d) = quota d := by decide
theorem switch : ∀ d, quota d = 1 → left (inc d) ≠ left d := by decide

variable {S P : Type} [DecidableEq S]
abbrev Board (S : Type) := S → Digit
structure Walk (S P : Type) where
  site : P → S
  move : P → Bool → P
variable (w : Walk S P)
def next (a : Board S) (p : P) := w.move p (left (a (w.site p)))
def put (hold : S → Bool) (a : Board S) (s : S) : Board S :=
  fun i => if i = s ∧ hold s = false then inc (a i) else a i
def ordinary (_ : S) := false

/-- The chronological departure sites, final field and pose.
    'hold' suppresses writes. 'protect' forbids early switches. -/
inductive Run (hold protect : S → Bool) :
    Board S → P → List S → Board S → P → Prop where
  | stop {a p} : Run hold protect a p [] a p
  | step {a p xs b q} :
      (protect (w.site p) = true → left (inc (a (w.site p))) = left (a (w.site p))) →
      Run hold protect (put hold a (w.site p)) (next w a p) xs b q →
      Run hold protect a p (w.site p :: xs) b q

def Match (m : S → Bool) (f a : Board S) : Prop :=
  ∀ i, (m i = true → left (f i) = left (a i)) ∧ (m i = false → f i = a i)
variable {w} {m : S → Bool} {a f g : Board S} {p q : P} {xs : List S}

omit [DecidableEq S] in
theorem sameMove (e : Match m f a) (p : P) : next w f p = next w a p := by
  unfold next
  cases h : m (w.site p) with
  | false => rw [(e _).2 h]
  | true => rw [(e _).1 h]

theorem tick (e : Match m f a) (s : S) (h : m s = true → 1 < quota (a s)) :
    Match m (put m f s) (put ordinary a s) ∧
    ∀ i, m i = true → (if i = s then 1 else 0) +
      quota (put ordinary a s i) = quota (a i) := by
  constructor
  · intro i
    by_cases hi : i = s
    · subst i
      constructor
      · intro t
        simpa [put,t,ordinary,(quiet _ (h t)).1] using (e s).1 t
      · intro t
        simp [put,t,ordinary,(e s).2 t]
    · simpa [put,hi] using e i
  · intro i t
    by_cases hi : i = s
    · subst i
      simpa [put,ordinary] using (quiet _ (h t)).2
    · simp [hi,put]

/-- Strictly below all budgets, the walk with ordinary writes has
    exactly the same site list and terminal pose as the suppressed walk.
    It has had no protected turn change, and the budget is exact. -/
theorem shadow (e : Match m f a) (r : Run w m ordinary f p xs g q)
    (under : ∀ i, m i = true → xs.count i < quota (a i)) :
    ∃ b, Run w ordinary m a p xs b q ∧ Match m g b ∧
      ∀ i, m i = true → xs.count i + quota (b i) = quota (a i) := by
  induction r generalizing a with
  | stop => exact ⟨a,.stop,e,by simp⟩
  | @step f p xs g q _ _ ih =>
    have h : m (w.site p) = true → 1 < quota (a (w.site p)) := by
      intro t
      have k := under _ t
      simp at k
      omega
    obtain ⟨align,budget⟩ := tick e (w.site p) h
    have count (i : S) : (w.site p :: xs).count i =
        xs.count i + (if i = w.site p then 1 else 0) := by
      by_cases h0 : i = w.site p <;> simp [h0,Ne.symm]
    have rest : ∀ i, m i = true → xs.count i < quota (put ordinary a (w.site p) i) := by
      intro i t
      have k := under i t
      rw [count] at k
      have := budget i t
      omega
    obtain ⟨b,run,fin,z⟩ := ih align rest
    rw [sameMove e p] at run
    refine ⟨b,.step (fun t => (quiet _ (h t)).1) run,fin,?_⟩
    intro i t
    rw [count]
    have g1 := budget i t
    have g2 := z i t
    omega

/-- If the next departure exhausts a budget, it still makes the same
    physical move, then leaves the opposite prescribed turn behind. -/
theorem firstSwitch (e : Match m f a) (r : Run w m ordinary f p xs g q)
    (under : ∀ i, m i = true → xs.count i < quota (a i))
    (marked : m (w.site q) = true)
    (last : xs.count (w.site q) + 1 = quota (a (w.site q))) :
    ∃ b, Run w ordinary m a p xs b q ∧ next w g q = next w b q ∧
      left (inc (b (w.site q))) ≠ left (b (w.site q)) := by
  obtain ⟨b,path,agree,k⟩ := shadow e r under
  have := k _ marked
  exact ⟨b,path,sameMove agree q,switch _ (by omega)⟩

#print axioms shadow
#print axioms firstSwitch
end Contact46
