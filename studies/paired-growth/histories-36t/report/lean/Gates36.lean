import Contacts36
/- Sufficient conditions for a universal two-gate test when all the
   unmarked turns can vary. The certificate need only cover each
   background by two closed sets and two pairs of approach paths. -/
namespace Gates36
open Survival Contacts36
variable {X : Type} {f g : X → X} {a b u v x y : X}

structure Swap (f g : X → X) (u v : X) : Prop where
  left : g u=f v
  right : g v=f u
  away : ∀ z, z≠u → z≠v → g z=f z
theorem Swap.sym (s : Swap f g u v) : Swap f g v u :=
  ⟨s.right,s.left,fun z p q => s.away z q p⟩

theorem along (g : X → X) (u : X) : Reaches g u (g u) :=
  ⟨_,.step (.nil _)⟩

theorem cross (c : Cyclic f) (s : Swap f g u v) (sep : ¬ Reaches f v u) :
    Reaches g u v := by
  have aux {z : X} {l : List X} (p : Path f z l v)
      (fromV : Reaches f v z) : Reaches g z v := by
    induction p with
    | nil => exact here _ _
    | @step w r xs _ ih =>
      by_cases e : w=r
      · subst w;exact here _ _
      have no : w≠u := fun h => sep (h ▸ fromV)
      have agree := s.away w no e
      obtain ⟨_,q⟩ := ih s sep (link fromV (along f w))
      exact ⟨_,.step (by rwa [agree])⟩
  obtain ⟨_,path⟩ := c v
  obtain ⟨_,path'⟩ := aux path (along f v)
  exact ⟨_,.step (by rwa [s.left])⟩

theorem transport (c : Cyclic f) (s : Swap f g u v) (sep : ¬ Reaches f u v)
    (old : Reaches f x y) : Reaches g x y := by
  have step (z : X) : Reaches g z (f z) := by
    by_cases a : z=u
    · subst z;rw [← s.right]
      exact link (cross c s (fun h => sep (reverse c h))) (along g v)
    by_cases b : z=v
    · subst z;rw [← s.left]
      exact link (cross c s.sym sep) (along g u)
    rw [← s.away z a b];exact along _ _
  obtain ⟨_,path⟩ := old
  induction path with
  | nil => exact here _ _
  | step _ ih => exact link (step _) ih

theorem merge (c : Cyclic f) (s : Swap f g u v) (sep : ¬ Reaches f a b)
    (A : Reaches f u a) (B : Reaches f v b) : Reaches g a b := by
  have apart : ¬Reaches f u v :=
    fun e => sep (link (reverse c A) (link e B))
  exact link (transport c s apart (reverse c A))
    (link (cross c s (fun e => apart (reverse c e))) (transport c s apart B))

def Cut (f : X → X) (x y : X) (S : X → Prop) :=
   S x ∧ ¬ S y ∧ ∀ z, S z → S (f z)

theorem exclude {S : X → Prop} (k : Cut f x y S) : ¬ Reaches f x y :=
  fun r => k.2.1 (stays k.2.2 r k.1)

/-- The hypotheses are pointwise in the arbitrary background. The two
    single changes act on distinct circuits in that same background.
    No independence of the other sites is required for this implication. -/
theorem xorRule {both up down : X → X} {S T : X → Prop}
    (c : Cyclic f) (off : Cut f a b S) (on : Cut both b a T) (cBoth : Cyclic both)
    (s : Swap f up u v) (r : Swap f down x y)
    (uA : Reaches f u a) (vB : Reaches f v b)
    (xA : Reaches f x a) (bY : Reaches f b y)
    (h k : Bool) :
    Reaches (if h then (if k then both else up) else (if k then down else f)) a b
       ↔ h≠k := by
  cases h <;> cases k
  · simp [exclude off]
  · simp [merge c r (exclude off) xA (reverse c bY)]
  · simp [merge c s (exclude off) uA vB]
  · have no : ¬ Reaches both a b := fun e => exclude on (reverse cBoth e)
    simp [no]

/-- Check a uniform cut by checking both possible outgoing arcs at
    every flexible site and the actual arc elsewhere. -/
theorem robust {S : X → Prop} {alt : X → X} {flex : X → Prop}
    (base : Cut f x y S)
    (enclosed : ∀ z, S z → flex z → S (alt z))
    (allowed : ∀ z, g z=f z ∨ (flex z ∧ g z=alt z)) : Cut g x y S := by
  refine ⟨base.1,base.2.1,?_⟩
  intro z h
  rcases allowed z with e | ⟨ok,e⟩
  · rw [e];exact base.2.2 _ h
  · rw [e];exact enclosed _ h ok

#print axioms merge
#print axioms xorRule
#print axioms robust
end Gates36
