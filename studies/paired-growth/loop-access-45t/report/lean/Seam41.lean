/- A frozen successor map and the one after two switches. A,B are
   consecutive on the old home cycle, a,b are their opposite headings.
   Segment lists contain the departure vertices and omit the final endpoint. -/
namespace Seam41
variable {V : Type} {f g : V → V} {A B a b H : V} {S X Y : List V}

def path (f : V → V) (v : V) : List V → V → Prop
  | [], w => v = w
  | z :: tail, w => z = v ∧ path f (f z) tail w

theorem appendPath {v u w : V} {p q : List V}
    (h : path f v p u) (k : path f u q w) : path f v (p ++ q) w := by
  induction p generalizing v with
  | nil => simp [path] at h; subst v; exact k
  | cons z p ih =>
    simp only [path] at h
    exact ⟨h.1, ih h.2⟩

def oldP (A B : V) (S : List V) := A :: B :: S
def oldQ (a b : V) (X Y : List V) := a :: (X ++ b :: Y)
def home (A b : V) (X S : List V) := A :: (X ++ b :: S)
def detached (B a : V) (Y : List V) := B :: (Y ++ [a])

theorem separate (d : (oldP A B S ++ oldQ a b X Y).Nodup) :
    (home A b X S ++ detached B a Y).Nodup := by
  simp only [oldP, oldQ, home, detached, List.cons_append, List.nodup_cons,
    List.nodup_append, List.mem_append, List.mem_cons, List.not_mem_nil,
    List.nodup_nil] at *
  grind

theorem conserve (v : V) :
    (v ∈ oldP A B S ++ oldQ a b X Y ↔ v ∈ home A b X S ++ detached B a Y) := by
  simp only [oldP, oldQ, home, detached, List.mem_append, List.mem_cons, List.not_mem_nil]
  grind

theorem sizes :
    (home A b X S).length + (Y.length + 1) =
        (oldP A B S).length - 1 + (oldQ a b X Y).length ∧
    (detached B a Y).length = 1 + (Y.length + 1) ∧
    ((home A b X S).length = (oldQ a b X Y).length ↔
      Y.length + 1 = (oldP A B S).length - 1) := by
  simp only [oldP, oldQ, home, detached, List.length_append, List.length_cons, List.length_nil]
  omega
/-- The old arcs are unchanged away from the four affected tails. The old
home pose occurs in S. The path equalities express the interior arcs even
when an interior list is empty. No arithmetic or geometric assumption on
the positions of the switches is needed. -/
theorem surgery
    (adj : f A = B) (h : H ∈ S)
    (sx : path f (f B) S A) (xx : path f (f a) X b) (yx : path f (f b) Y a)
    (s : path g (f B) S A) (x : path g (f a) X b) (y : path g (f b) Y a)
    (eA : g A = f a) (ea : g a = f A) (eB : g B = f b) (eb : g b = f B)
    (d : (oldP A B S ++ oldQ a b X Y).Nodup) :
    path f A (oldP A B S) A ∧ path f a (oldQ a b X Y) a ∧
    path g A (home A b X S) A ∧ path g B (detached B a Y) B ∧
    H ∈ home A b X S ∧ (home A b X S ++ detached B a Y).Nodup := by
  refine ⟨?_, ?_, ?_, ?_, ?_, separate d⟩
  · exact ⟨rfl, adj.symm, sx⟩
  · exact ⟨rfl, appendPath xx (show path f b (b :: Y) a from ⟨rfl, yx⟩)⟩
  · unfold home
    simp only [path, eA, true_and]
    exact appendPath x (show path g b (b :: S) A from ⟨rfl, eb.symm ▸ s⟩)
  · unfold detached
    simp only [path, eB, true_and]
    apply appendPath y
    simp [path, ea, adj]
  · simp [home, h]

/-- In a more general rearrangement the detached circuit can keep k
old home poses. The criterion uses conservation of the total size. -/
theorem balance (n m p q k y : Nat)
    (total : p + q = n + m) (piece : q = k + y) :
    (p = m ↔ k + y = n) ∧ (p = m ↔ q = n) ∧
    (p < m ↔ n < k + y) ∧ (p > m ↔ n > k + y) := by omega
end Seam41
