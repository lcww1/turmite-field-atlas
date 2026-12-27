import Span44
import Opening

/- A local application to the physical RLLLLRRRRR walk. Apart from the
   initial route and the time labels, the inputs describe physical steps
   and disjointness. There is no assumption about future reachability. -/
namespace PhysicalSpan44
open West Flow Paint Axis SwitchCut Memory Span44

inductive Outside (z : Pose) : Board → Pose → Board → Prop where
  | step {s a : Board} {p : Pose} {l ys : List Pose}
      (r : Reach s H) (tr : Trip s a p l) (more : p ≠ H ∨ l = [])
      (tail : Tail (update a p) (F a p) ys) (miss : z ∉ ys) :
      Outside z a p (update a p)

def changes (a : Board) (p q : Pose) :=
  same q p ∧ (val a p = 0 ∨ val a p = 4)

theorem redirect {a b : Board} {p q z : Pose} (s : Outside z a p b)
    (hq : legal q) (sep : q ≠ p) (hit : changes a p q) :
    Survival.Redirect (F b) H z q := by
  cases s with
  | @step start a p l ys r tr more tail miss =>
    have hp := (directed (Move.physical r tr more tail)).2.1
    have eq : F (update a p) q = F a p := by
      apply swap hq hp hit.1 sep
      rw [atCell hit.1,change]
      rcases hit.2 with e|e <;> rw [e] <;> decide
    refine ⟨ys,?_,miss⟩
    rw [eq]
    exact remaining r (.next tr more) tail

theorem fixes {a b : Board} {p q z : Pose} (s : Outside z a p b)
    (hq : legal q) (no : ¬ changes a p q) : F b q = F a q := by
  cases s with
  | step r tr more tail miss =>
    have step0 := Move.physical r tr more tail
    apply Classical.byContradiction
    intro h
    have eq := localChange step0 h
    exact no ⟨eq,(altered step0 hq eq).mp h⟩

/-- Physical sufficient conditions for the simultaneous first-loss rule.
    N is the number of remaining writes. For each target, its starting
    prefix and the target are disjoint from the unread physical suffix. -/
theorem certify {B : Nat → Board} {P : Nat → Pose} {N : Nat} {z : Pose}
    {xs : List Pose} {d : Pose → Nat}
    (route : Survival.Path (F (B 0)) H xs z) (absent : z ∉ xs)
    (legal0 : ∀ q ∈ xs, legal q)
    (physical : ∀ i < N, Outside z (B i) (P i) (B (i+1)))
    (disjoint : ∀ i < N, P i ∉ xs)
    (first : ∀ q ∈ xs, ∀ k ≤ N, k < d q ↔ ∀ i < k, ¬ changes (B i) (P i) q) :
    Valid (fun i => F (B i)) (fun i => changes (B i) (P i)) d N H z xs := by
  refine ⟨route,absent,?_,?_,first⟩
  · intro i hi q hq no
    exact fixes (physical i hi) (legal0 q hq) no
  · intro i hi q hq hit
    exact redirect (physical i hi) (legal0 q hq) (fun e => disjoint i hi (e ▸ hq)) hit

#print axioms certify
end PhysicalSpan44
