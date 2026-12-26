import Forward

/- General two-move loss. X is the old path from just after b up to p.
   Y is the path from just after y up to z after the intervening write.
   It is empty when y does not switch. q is the old opposite of p.
   In the application z and b are the two headings at the cutting site. -/
namespace Growth44
open Survival
variable {α : Type} {f g h : α → α} {H b p y z q : α} {L R D X Y : List α}

def before (b p y z : α) (L X R : List α) := L ++ b :: (X ++ p :: y :: z :: R)
def joined (b p q y z : α) (L X D Y R : List α) :=
  L ++ b :: (X ++ p :: (D ++ q :: y :: (Y ++ z :: R)))
def released (p q y z : α) (D X Y : List α) :=
  q :: y :: (Y ++ z :: (X ++ p :: D))

/-- f is the original map, g is the map after writing p and y,
    and h is the map immediately after the cut at z. -/
theorem surgery
    (lead : Path f H L b) (bridge : Path f (f b) X p)
    (tail : Path f (f z) R H) (det : Path f (f q) D q)
    (py : f p = y) (yz : f y = z)
    (fixed : SameOn f g (L ++ R ++ D ++ X ++ [b,z]))
    (entry : g p = f q) (back : g q = f p)
    (extra : Path g (g y) Y z)
    (stable : SameOn g h (L ++ R ++ D ++ X ++ Y ++ [p,q,y]))
    (skip : h b = g z) (rejoin : h z = g b) :
    Path f H (before b p y z L X R) H ∧
    Path f q (q :: D) q ∧
    Path g H (joined b p q y z L X D Y R) H ∧
    Path h H (L ++ b::R) H ∧
    Path h q (released p q y z D X Y) q := by
  have lg := keep (g := g) lead (fun a ha => fixed a (by simp [ha]))
  have rg := keep (g := g) tail (fun a ha => fixed a (by simp [ha]))
  have dg := keep (g := g) det (fun a ha => fixed a (by simp [ha]))
  have xg := keep (g := g) bridge (fun a ha => fixed a (by simp [ha]))
  have lh := keep (g := h) lg (fun a ha => stable a (by simp [ha]))
  have rh := keep (g := h) rg (fun a ha => stable a (by simp [ha]))
  have dh := keep (g := h) dg (fun a ha => stable a (by simp [ha]))
  have xh := keep (g := h) xg (fun a ha => stable a (by simp [ha]))
  have yh := keep (g := h) extra (fun a ha => stable a (by simp [ha]))
  have gb := fixed b (by simp)
  have gz := fixed z (by simp)
  unfold before joined released
  refine ⟨concat lead (.step (concat bridge ?_)), .step det, concat lg ?_, concat lh ?_, ?_⟩
  · apply Path.step
    rw [py]
    apply Path.step
    rw [yz]
    exact .step tail
  · apply Path.step
    rw [gb]
    apply concat xg
    apply Path.step
    rw [entry]
    apply concat dg
    apply Path.step
    rw [back,py]
    apply Path.step
    apply concat extra
    apply Path.step
    rw [gz]
    exact rg
  · apply Path.step
    rw [skip,gz]
    exact rh
  · apply Path.step
    rw [stable q (by simp),back,py]
    apply Path.step
    rw [stable y (by simp)]
    apply concat yh
    apply Path.step
    rw [rejoin,gb]
    apply concat xh
    apply Path.step
    rw [stable p (by simp),entry]
    exact dh

/-- The approach from b to p has length X.length + 1. The added length
    is that distance plus two and any circuit joined at y. -/
theorem growth (p q y z : α) (D X Y : List α) :
    (released p q y z D X Y).length =
      (q :: D).length + (X.length + 1) + 2 + Y.length := by
  simp [released]
  <;> omega

#print axioms surgery
#print axioms growth
end Growth44
