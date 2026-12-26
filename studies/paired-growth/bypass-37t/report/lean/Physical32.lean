import Cycles32
import Opening

/- Physical bridge. A write with a new successor on the retained arc
   uses the other incoming heading. It is redirected along the rest of
   this very trip. The query is required to be absent from the return. -/
namespace Physical32
open West Flow Paint Survival Cycles32 SwitchCut Stable32
variable {a b s : Board} {t u p : Pose} {l xs ys : List Pose}

theorem liftPath (path : Path (F a) p xs u) (ok : legal p) :
    Path (G a) p xs u := by
  induction path with
  | nil => exact .nil _
  | step _ ih =>
    apply Path.step
    rw [onLegal _ ok]
    exact ih (valid a _ ok)

/-- One physical move on a trip for which the remaining route avoids t. -/
inductive Later (t : Pose) : Board → Pose → Board → Prop where
  | step {s a : Board} {p : Pose} {l ys : List Pose}
      (r : Reach s H) (tr : Trip s a p l) (mid : p ≠ H)
      (tail : Tail (update a p) (F a p) ys) (absent : t ∉ ys) :
      Later t a p (update a p)

def Affected (b : Board) (p u : Pose) := legal u ∧ same u p ∧ (val b p=0 ∨ val b p=4)

theorem effect (m : Later t a p b) : G b u ≠ G a u ↔ Affected a p u := by
  cases m with
  | step r tr mid tail _ =>
    by_cases ok : legal u
    · rw [onLegal _ ok,onLegal _ ok]
      have move := Memory.Move.physical r tr (.inl mid) tail
      constructor
      · intro changed
        have loc := Memory.localChange move changed
        exact ⟨ok,loc,(Memory.altered move ok loc).mp changed⟩
      · rintro ⟨_,loc,flip⟩
        exact (Memory.altered move ok loc).mpr flip
    · simp [G,Affected,ok]

theorem intoTail (m : Later t a p b) (notHead : u ≠ p) (hit : Affected a p u) :
    Redirect (G b) H t u := by
  cases m with
  | @step s a p l ys r tr mid tail absent =>
    have ok := (colours (Earlier.realAt r tr)).1
    obtain ⟨hu,atCell0,turn⟩ := hit
    have swap0 : G (update a p) u = F a p := by
      rw [onLegal _ hu]
      apply swap hu ok atCell0 notHead
      rw [atCell atCell0,change]
      rcases turn with z|z <;> rw [z] <;> decide
    refine ⟨ys,?_,absent⟩
    rw [swap0]
    exact liftPath (remaining r (.next tr (.inl mid)) tail) (valid a p ok)

variable {B : Nat → Board} {head : Nat → Pose} {n : Nat}
def edits (B : Nat → Board) (head : Nat → Pose) (i : Nat) :=
  Affected (B i) (head i)

/-- Every actual prefix is an allowed completion if all subsequent
   exchanges are omitted. Conversely an untouched certificate works
   against every cyclic map supported on the remaining switch sites. -/
theorem physical (start : Reach (B 0) (head 0))
    (moves : ∀ i < n, Later t (B i) (head i) (B (i+1)))
    (cert : Certificate (G (B 0)) H t xs)
    (apart : ∀ i < n, SameOn (G (B 0)) (G (B i)) xs → head i ∉ xs) :
    ((∀ k ≤ n, Reaches (G (B k)) H t ↔ Reaches (G (B 0)) H t) ↔
     (∀ i < n, ∀ z ∈ xs, ¬edits B head i z)) ∧
    ((∀ i < n, ∀ z ∈ xs, ¬edits B head i z) ↔
     (∀ g, Permitted (edits B head) n (G (B 0)) g →
       (Reaches g H t ↔ Reaches (G (B 0)) H t))) := by
  apply sharp (F:=fun i => G (B i)) cert
  · intro k hk
    cases k with
    | zero => exact cyclic start
    | succ i =>
      have one : ∀ {a p b}, Later t a p b → Cyclic (G b) := by
        intro a p b m
        cases m with
        | step r tr _ _ _ => exact cyclic (.step (Earlier.realAt r tr))
      exact one (moves i hk)
  · intro i hi z miss
    exact Classical.byContradiction (fun ne => miss ((effect (moves i hi)).mp ne))
  · intro i hi safe z mem hit
    apply intoTail (moves i hi) _ hit
    intro eq
    exact apart i hi safe (eq ▸ mem)
#print axioms physical
end Physical32
