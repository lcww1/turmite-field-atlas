import Itinerary36

/- Exact information from later observations. For any individually
   admissible digits, preserving the entire earlier frozen turn history
   does not require preserving colours which have the same turns. -/
namespace Projection37
open West Paint Itinerary36
abbrev Counts := Site → Nat
abbrev Allowed := Site → Nat → Prop
def Agrees (a b : Board) (n : Counts) :=
  ∀ s, agreesAt (digit a s) (digit b s) (n s) = true
def Permitted (D : Allowed) (a : Board) := ∀ s, D s (digit a s)
def Past (n : Counts) (a b : Board) :=
  ∀ s k, k ≤ n s → turns (later (digit a s) k) = turns (later (digit b s) k)
def Seen (n m : Counts) (a b : Board) :=
  ∀ s, 0 < m s → turns (later (digit a s) (n s)) = turns (later (digit b s) (n s))

variable {D : Allowed} {a b c : Board} {n m : Counts} {x y k t : Nat}

theorem before (e : agreesAt x y t) (h : k<t) :
    turns (later x k)=turns (later y k) := by
  induction k generalizing x y t with
  | zero =>
    cases t with
    | zero => omega
    | succ t => simp only [agreesAt,Bool.and_eq_true,beq_iff_eq] at e; exact e.1
  | succ k ih =>
    cases t with
    | zero => omega
    | succ t => simp only [agreesAt,Bool.and_eq_true] at e; exact ih e.2 (Nat.lt_of_succ_lt_succ h)

theorem self (x t : Nat) : agreesAt x x t := by
  induction t generalizing x with
  | zero => rfl
  | succ t ih => simp [agreesAt,ih]

def restore (a b : Board) (m : Counts) : Board :=
  fun x y => if 0<m (x,y) then a x y else b x y

theorem atSite (a b : Board) (m : Counts) (s : Site) :
    digit (restore a b m) s=if 0<m s then digit a s else digit b s := rfl

theorem viable (da : Permitted D a) (db : Permitted D b)
    (e : Agrees a b n) (m : Counts) :
    Permitted D (restore a b m) ∧
    Agrees a (restore a b m) (fun s => n s + m s) := by
  constructor
  · intro s
    rw [atSite]; split
    · exact da s
    · exact db s
  · intro s
    rw [atSite]
    split
    · exact self _ _
    · have z : m s=0 := by omega
      simpa [z] using e s

theorem recover (e : Agrees a b n) (v : Seen n m a b) :
    Past n b (restore a b m) := by
  intro s i hi
  rw [atSite]
  split
  · rename_i h
    rcases Nat.eq_or_lt_of_le hi with h' | h'
    · exact h'.symm ▸ (v s h).symm
    · exact (before (e s) h').symm
  · rfl

/-- Exact projection. One further read is both necessary and sufficient
    to recover the pending turn at a site. More reads can constrain its
    digit, but cannot remove a further earlier frozen turn history. -/
theorem projection (da : Permitted D a) (db : Permitted D b)
    (e : Agrees a b n) :
    (∃ c, Permitted D c ∧ Agrees a c (fun s => n s + m s) ∧ Past n b c)
      ↔ Seen n m a b := by
  constructor
  · rintro ⟨c,_,l,same⟩ s positive
    have ht : n s < n s + m s := by omega
    exact (before (l s) ht).trans (same s _ (Nat.le_refl _)).symm
  · intro ok
    have w := viable da db e m
    exact ⟨_,w.1,w.2,recover e ok⟩

theorem appendUses (s : Site) (xs ys : List Pose) :
    uses s (xs++ys) = uses s xs + uses s ys := by
  induction xs with
  | nil => simp [uses]
  | cons p xs ih =>
    simp only [List.cons_append,uses,ih]
    split <;> omega

/-- Applied to a physical extension from a prescribed pose. Past covers
    every frozen field through the endpoint immediately before ys. -/
theorem extension {xs ys : List Pose} {p q : Pose} {d : Board}
    (w : Walk a p (xs++ys) q d)
    (da : Permitted D a) (db : Permitted D b) (e : Matches a b xs) :
    (∃ c, Permitted D c ∧ (∃ f, Walk c p (xs++ys) q f) ∧ Past (fun s => uses s xs) b c)
    ↔ Seen (fun s => uses s xs) (fun s => uses s ys) a b := by
  rw [← projection da db (show Agrees a b (fun s => uses s xs) from e)]
  simp only [Itinerary36.exact w,Matches,Agrees,appendUses]

theorem sameFootprint (m' : Counts) (eq : ∀ s, 0<m s ↔ 0<m' s) :
    Seen n m a b ↔ Seen n m' a b := by
  simp only [Seen,eq]

theorem position (p : Pose) (e : turns x≠turns y) :
    site (nextPose p x) ≠ site (nextPose p y) := by
  rcases p with ⟨u,v,h⟩
  intro wrong
  let i := (h + if 1≤x ∧ x≤4 then 3 else 1)%4
  let j := (h + if 1≤y ∧ y≤4 then 3 else 1)%4
  have diff : i≠j := by
    unfold turns at e
    unfold i j
    split <;> split <;> simp_all <;> omega
  have sameHead : i=j := by
    have bi : i<4 := Nat.mod_lt _ (by decide)
    have bj : j<4 := Nat.mod_lt _ (by decide)
    simp only [site,nextPose] at wrong
    have ci : i=0 ∨ i=1 ∨ i=2 ∨ i=3 := by omega
    have cj : j=0 ∨ j=1 ∨ j=2 ∨ j=3 := by omega
    unfold i at ci
    unfold j at cj
    rcases ci with hi|hi|hi|hi <;> rcases cj with hj|hj|hj|hj <;>
      simp [hi,hj] at wrong <;> simp [i,j,hi,hj] <;> omega
  exact diff sameHead

#print axioms projection
#print axioms extension
#print axioms position
end Projection37
