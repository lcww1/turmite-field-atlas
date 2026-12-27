import Forward

/- Liam Welsh (lcww1). Frozen intervals that distinguish a cut from a detour.
   f is the map straight after the opening. g is the map after the first
   switch touching the strict prefix. Every Path hypothesis refers to f.
   There is no hypothesis about the later home circuit or its membership. -/
namespace Detour50
open Survival
variable {α : Type} {f g : α → α} {H Z b p a c : α} {L R D X : List α}

/-- If the rest of the untravelled route has no earlier changed exit,
the new successor of b bypasses Z and returns home. -/
theorem cut (lead : Path f H L b) (suffix : Path f (f p) D H)
    (same : SameOn f g (L ++ D)) (exchange : g b = f p)
    (miss : Z ∉ L ++ b :: D) : ¬ Reaches g H Z := by
  simp only [SameOn, List.mem_append] at same
  have q : Path g H (L ++ b :: D) H := by
    refine concat (keep lead (fun y h => same y (.inl h))) (.step ?_)
    rw [exchange]
    exact keep suffix (fun y h => same y (.inr h))
  exact misses q (by simp) miss

/-- Original suffix a, X, p, D, c. The earlier switch at a reverses the
other exit c. At the later switch at p the home route from b traverses
D,c,X,p before resuming its old continuation R. -/
theorem insert (lead : Path f H L b) (rest : Path f (f b) R Z)
    (out : Path f (f p) D c) (back : Path f (f a) X p)
    (same : SameOn f g (L ++ D ++ X ++ R)) (earlier : g c = f a)
    (join : g b = f p) (returnToRoute : g p = f b) :
    Path g H (L ++ b :: (D ++ c :: (X ++ p :: R))) Z ∧
    (L ++ b :: (D ++ c :: (X ++ p :: R))).length =
      (L ++ b :: R).length + (D.length + X.length + 2) := by
  simp only [SameOn,List.mem_append] at same
  constructor
  · refine concat (keep lead (fun y h => same y (.inl (.inl (.inl h))))) (.step ?_)
    rw [join]
    refine concat (keep out (fun y h => same y (.inl (.inl (.inr h))))) (.step ?_)
    rw [earlier]
    refine concat (keep back (fun y h => same y (.inl (.inr h)))) (.step ?_)
    rw [returnToRoute]
    exact keep rest (fun y h => same y (.inr h))
  · simp only [List.length_append,List.length_cons];omega

/-- With no previous changes on the initial prefix, the bypass is the
first loss, even if a later update brings the target back. -/
theorem first {F : Nat → α → α} {n : Nat}
    (lead : Path f H L b) (rest : Path f (f b) R Z)
    (earlier : ∀ i, i < n → SameOn f (F i) (L ++ b :: R))
    (suffix : Path f (f p) D H) (same : SameOn f (F n) (L ++ D))
    (exchange : F n b = f p) (miss : Z ∉ L ++ b :: D) :
    (∀ i, i < n → Reaches (F i) H Z) ∧ ¬ Reaches (F n) H Z := by
  exact ⟨fun i h => ⟨_, keep (concat lead (.step rest)) (earlier i h)⟩,
    cut lead suffix same exchange miss⟩

#print axioms insert
#print axioms first
end Detour50
